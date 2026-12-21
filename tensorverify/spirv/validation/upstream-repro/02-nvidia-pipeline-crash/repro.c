/* Minimal reproducer: vkCreateComputePipelines must return a VkResult error
 * when a SPIR-V module requires an extension the device does not support.
 * Observed on NVIDIA (driver 595.448.448): SIGSEGV for fa_dot2_f16.spv
 * (VK_VALVE_shader_mixed_float_dot_product absent) and SIGFPE for
 * fa_cm2_f16.spv (VK_NV_tensor_addressing absent). Intel/ANV returns a clean
 * VkResult for both. See README.md.
 *
 * Build:  cc -O2 -o repro repro.c -lvulkan
 * Usage:  ./repro fa_dot2_f16.spv [device_index]
 *         VK_ICD_FILENAMES=... selects the driver.
 *
 * Layout/push/spec mirror ggml-vulkan's flash-attn pipeline setup exactly
 * (7 storage-buffer bindings,128-byte push constant,16 spec constants) so
 * the only variable is the SPIR-V module and the driver.
 */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdint.h>
#include <vulkan/vulkan.h>

static void die(const char *m, VkResult r) {
    fprintf(stderr, "FATAL: %s: VkResult=%d\n", m, r); exit(2);
}

int main(int argc, char **argv) {
    if (argc < 2) { fprintf(stderr, "usage: %s <module.spv> [dev_index]\n", argv[0]); return 2; }
    int dev_idx = argc > 2 ? atoi(argv[2]) : 0;

    /* ---- instance ---- */
    VkApplicationInfo ai = {VK_STRUCTURE_TYPE_APPLICATION_INFO, NULL, "repro", 0, "repro", 0,
                            VK_API_VERSION_1_2};
    VkInstanceCreateInfo ici = {.sType = VK_STRUCTURE_TYPE_INSTANCE_CREATE_INFO,
                                .pApplicationInfo = &ai};
    VkInstance inst; VkResult r = vkCreateInstance(&ici, NULL, &inst);
    if (r != VK_SUCCESS) die("vkCreateInstance", r);

    uint32_t npd = 0; vkEnumeratePhysicalDevices(inst, &npd, NULL);
    if (!npd) { fprintf(stderr, "no physical devices\n"); return 2; }
    VkPhysicalDevice *pds = calloc(npd, sizeof *pds);
    vkEnumeratePhysicalDevices(inst, &npd, pds);
    if ((uint32_t)dev_idx >= npd) { fprintf(stderr, "device index %d out of range (%u)\n", dev_idx, npd); return 2; }
    VkPhysicalDevice pd = pds[dev_idx];
    VkPhysicalDeviceProperties props; vkGetPhysicalDeviceProperties(pd, &props);
    printf("device[%d]: %s (vendor=0x%04x driver=0x%x)\n", dev_idx,
           props.deviceName, props.vendorID, props.driverVersion);

    /* ---- features (mirror fa_spv_harness: query then enable what exists) ---- */
    VkPhysicalDeviceVulkan12Features f12 = {VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_VULKAN_1_2_FEATURES};
    VkPhysicalDeviceVulkan11Features f11 = {VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_VULKAN_1_1_FEATURES};
    VkPhysicalDeviceShaderIntegerDotProductFeatures fid =
        {VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_SHADER_INTEGER_DOT_PRODUCT_FEATURES};
    VkPhysicalDeviceFeatures2 q2 = {VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_FEATURES_2};
    q2.pNext = &f12; f12.pNext = &f11; f11.pNext = &fid;
    vkGetPhysicalDeviceFeatures2(pd, &q2);

    VkPhysicalDeviceVulkan12Features e12 = {VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_VULKAN_1_2_FEATURES};
    VkPhysicalDeviceVulkan11Features e11 = {VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_VULKAN_1_1_FEATURES};
    VkPhysicalDeviceShaderIntegerDotProductFeatures eid =
        {VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_SHADER_INTEGER_DOT_PRODUCT_FEATURES};
    e12.shaderFloat16 = f12.shaderFloat16;
    e12.shaderSubgroupExtendedTypes = f12.shaderSubgroupExtendedTypes;
    e11.storageBuffer16BitAccess = f11.storageBuffer16BitAccess;
    eid.shaderIntegerDotProduct = fid.shaderIntegerDotProduct;

    float prio = 1.0f;
    uint32_t qfam = UINT32_MAX;
    uint32_t nq = 0; vkGetPhysicalDeviceQueueFamilyProperties(pd, &nq, NULL);
    VkQueueFamilyProperties *qfp = calloc(nq, sizeof *qfp);
    vkGetPhysicalDeviceQueueFamilyProperties(pd, &nq, qfp);
    for (uint32_t i = 0; i < nq; i++)
        if (qfp[i].queueFlags & VK_QUEUE_COMPUTE_BIT) { qfam = i; break; }
    if (qfam == UINT32_MAX) { fprintf(stderr, "no compute queue\n"); return 2; }
    VkDeviceQueueCreateInfo qci = {VK_STRUCTURE_TYPE_DEVICE_QUEUE_CREATE_INFO,
        NULL, 0, qfam, 1, &prio};
    VkPhysicalDeviceFeatures2 ef2 = {VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_FEATURES_2};
    ef2.pNext = &e12; e12.pNext = &e11; e11.pNext = &eid;
    VkDeviceCreateInfo dci = {.sType = VK_STRUCTURE_TYPE_DEVICE_CREATE_INFO,
                              .queueCreateInfoCount = 1, .pQueueCreateInfos = &qci,
                              .pNext = &ef2};
    VkDevice dev; r = vkCreateDevice(pd, &dci, NULL, &dev);
    if (r != VK_SUCCESS) die("vkCreateDevice", r);

    /* ---- descriptor set layout:7 storage buffers (ggml's {Q,K,V,M,S,O,MO}) ---- */
    VkDescriptorSetLayoutBinding b[7];
    for (uint32_t i = 0; i < 7; i++)
        b[i] = (VkDescriptorSetLayoutBinding){i, VK_DESCRIPTOR_TYPE_STORAGE_BUFFER, 1,
                                              VK_SHADER_STAGE_COMPUTE_BIT, NULL};
    VkDescriptorSetLayoutCreateInfo dsli = {VK_STRUCTURE_TYPE_DESCRIPTOR_SET_LAYOUT_CREATE_INFO,
        NULL, 0, 7, b};
    VkDescriptorSetLayout dsl; r = vkCreateDescriptorSetLayout(dev, &dsli, NULL, &dsl);
    if (r != VK_SUCCESS) die("vkCreateDescriptorSetLayout", r);

    VkPushConstantRange pcr = {VK_SHADER_STAGE_COMPUTE_BIT, 0, 128};
    VkPipelineLayoutCreateInfo plci = {.sType = VK_STRUCTURE_TYPE_PIPELINE_LAYOUT_CREATE_INFO,
        .setLayoutCount = 1, .pSetLayouts = &dsl,
        .pushConstantRangeCount = 1, .pPushConstantRanges = &pcr};
    VkPipelineLayout pl; r = vkCreatePipelineLayout(dev, &plci, NULL, &pl);
    if (r != VK_SUCCESS) die("vkCreatePipelineLayout", r);

    /* ---- load module ---- */
    FILE *f = fopen(argv[1], "rb");
    if (!f) { perror(argv[1]); return 2; }
    fseek(f, 0, SEEK_END); long fsz = ftell(f); fseek(f, 0, SEEK_SET);
    uint32_t *code = malloc((size_t)fsz);
    if (fread(code, 1, (size_t)fsz, f) != (size_t)fsz) { perror("fread"); return 2; }
    fclose(f);
    printf("module: %s (%ld bytes) — calling vkCreateComputePipelines...\n", argv[1], fsz);
    fflush(stdout);

    VkShaderModuleCreateInfo smci = {VK_STRUCTURE_TYPE_SHADER_MODULE_CREATE_INFO,
        NULL, 0, (size_t)fsz, code};
    VkShaderModule sm; r = vkCreateShaderModule(dev, &smci, NULL, &sm);
    if (r != VK_SUCCESS) die("vkCreateShaderModule", r);

    /* spec constants as ggml sets them for HSK=HSV=64, N=1024, KV=128 */
    uint32_t spec[16] = {128, 4, 32, 64, 64, 0, 8, 1, 32, 1, 0, 0, 1, 1, 2, 2};
    VkSpecializationMapEntry map[16];
    for (uint32_t i = 0; i < 16; i++) { map[i].constantID = i; map[i].offset = i*4; map[i].size = 4; }
    VkSpecializationInfo spi = {16, map, sizeof spec, spec};
    VkPipelineShaderStageCreateInfo ssci = {
        .sType = VK_STRUCTURE_TYPE_PIPELINE_SHADER_STAGE_CREATE_INFO,
        .stage = VK_SHADER_STAGE_COMPUTE_BIT,
        .module = sm, .pName = "main", .pSpecializationInfo = &spi};
    VkComputePipelineCreateInfo cpci = {
        .sType = VK_STRUCTURE_TYPE_COMPUTE_PIPELINE_CREATE_INFO,
        .stage = ssci, .layout = pl};
    VkPipeline pipeline;
    r = vkCreateComputePipelines(dev, VK_NULL_HANDLE, 1, &cpci, NULL, &pipeline);

    /* EXPECTED (correct behaviour): r != VK_SUCCESS — the module needs an
     * extension this device lacks, so pipeline creation must fail cleanly.
     * OBSERVED on NVIDIA 595.448.448: the process dies inside this call
     * (SIGSEGV for VALVE mixed-dot, SIGFPE for NV tensor addressing). */
    printf("vkCreateComputePipelines -> %s\n",
           r == VK_SUCCESS ? "VK_SUCCESS (unexpected: module needs an unsupported extension!)"
                           : (r == VK_ERROR_FEATURE_NOT_PRESENT ? "VK_ERROR_FEATURE_NOT_PRESENT"
                          : r == VK_ERROR_EXTENSION_NOT_PRESENT   ? "VK_ERROR_EXTENSION_NOT_PRESENT"
                          : r == VK_ERROR_INVALID_SHADER_NV       ? "VK_ERROR_INVALID_SHADER_NV"
                                                                 : "VkResult error (clean)"));
    return r == VK_SUCCESS ? 1 : 0;   /*0 = clean error (good driver),1 = wrongly succeeded */
}
