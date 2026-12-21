/* Reproducer: vkAllocateDescriptorSets must fail with
 * VK_ERROR_OUT_OF_POOL_MEMORY when the pool does not have enough resources
 * for the requested set. Observed on NVIDIA (driver595.448.448): the
 * allocation SUCCEEDS from a pool with descriptorCount=1 for a set that needs
 *7 storage-buffer descriptors. Intel/ANV correctly returns
 * VK_ERROR_OUT_OF_POOL_MEMORY. See README.md.
 *
 * Build:  cc -O2 -o repro repro.c -lvulkan
 * Usage:  ./repro [device_index]     (VK_ICD_FILENAMES selects the driver)
 *
 * Exit codes:0 = correct (OUT_OF_POOL_MEMORY),1 = BUG (allocation succeeded),
 *            2 = setup failure.
 */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <vulkan/vulkan.h>

int main(int argc, char **argv) {
    int dev_idx = argc > 1 ? atoi(argv[1]) : 0;

    VkApplicationInfo ai = {VK_STRUCTURE_TYPE_APPLICATION_INFO, NULL, "repro", 0, "repro", 0,
                            VK_API_VERSION_1_2};
    VkInstanceCreateInfo ici = {.sType = VK_STRUCTURE_TYPE_INSTANCE_CREATE_INFO,
                                .pApplicationInfo = &ai};
    VkInstance inst;
    if (vkCreateInstance(&ici, NULL, &inst) != VK_SUCCESS) { fprintf(stderr, "no instance\n"); return 2; }

    uint32_t npd = 0; vkEnumeratePhysicalDevices(inst, &npd, NULL);
    VkPhysicalDevice *pds = calloc(npd ? npd : 1, sizeof *pds);
    vkEnumeratePhysicalDevices(inst, &npd, pds);
    if (!npd || dev_idx < 0 || (uint32_t)dev_idx >= npd) { fprintf(stderr, "bad device\n"); return 2; }
    VkPhysicalDevice pd = pds[dev_idx];
    VkPhysicalDeviceProperties props; vkGetPhysicalDeviceProperties(pd, &props);
    printf("device[%d]: %s (vendor=0x%04x)\n", dev_idx, props.deviceName, props.vendorID);

    uint32_t qfam = UINT32_MAX, nq = 0;
    vkGetPhysicalDeviceQueueFamilyProperties(pd, &nq, NULL);
    VkQueueFamilyProperties *qfp = calloc(nq ? nq : 1, sizeof *qfp);
    vkGetPhysicalDeviceQueueFamilyProperties(pd, &nq, qfp);
    for (uint32_t i = 0; i < nq; i++)
        if (qfp[i].queueFlags & VK_QUEUE_COMPUTE_BIT) { qfam = i; break; }
    float prio = 1.0f;
    VkDeviceQueueCreateInfo qci = {.sType = VK_STRUCTURE_TYPE_DEVICE_QUEUE_CREATE_INFO,
        .queueFamilyIndex = qfam, .queueCount = 1, .pQueuePriorities = &prio};
    VkDeviceCreateInfo dci = {.sType = VK_STRUCTURE_TYPE_DEVICE_CREATE_INFO,
        .queueCreateInfoCount = 1, .pQueueCreateInfos = &qci};
    VkDevice dev;
    if (vkCreateDevice(pd, &dci, NULL, &dev) != VK_SUCCESS) { fprintf(stderr, "no device\n"); return 2; }

    /* set needs7 STORAGE_BUFFER descriptors (ggml's flash-attn set) */
    VkDescriptorSetLayoutBinding b[7];
    for (uint32_t i = 0; i < 7; i++)
        b[i] = (VkDescriptorSetLayoutBinding){i, VK_DESCRIPTOR_TYPE_STORAGE_BUFFER, 1,
                                              VK_SHADER_STAGE_COMPUTE_BIT, NULL};
    VkDescriptorSetLayoutCreateInfo dsli = {VK_STRUCTURE_TYPE_DESCRIPTOR_SET_LAYOUT_CREATE_INFO,
        NULL, 0, 7, b};
    VkDescriptorSetLayout dsl;
    if (vkCreateDescriptorSetLayout(dev, &dsli, NULL, &dsl) != VK_SUCCESS) return 2;

    /* pool provides only ONE storage-buffer descriptor (and maxSets=1) */
    VkDescriptorPoolSize dps = {VK_DESCRIPTOR_TYPE_STORAGE_BUFFER, 1};
    VkDescriptorPoolCreateInfo dpci = {VK_STRUCTURE_TYPE_DESCRIPTOR_POOL_CREATE_INFO,
        NULL, 0, 1, 1, &dps};
    VkDescriptorPool dpool;
    if (vkCreateDescriptorPool(dev, &dpci, NULL, &dpool) != VK_SUCCESS) return 2;

    VkDescriptorSetAllocateInfo dsai = {VK_STRUCTURE_TYPE_DESCRIPTOR_SET_ALLOCATE_INFO,
        NULL, dpool, 1, &dsl};
    VkDescriptorSet dset;
    VkResult r = vkAllocateDescriptorSets(dev, &dsai, &dset);

    printf("set needs7 STORAGE_BUFFER descriptors; pool provides1 (maxSets=1)\n");
    printf("vkAllocateDescriptorSets -> %d (%s)\n", r,
           r == VK_SUCCESS ? "VK_SUCCESS"
         : r == VK_ERROR_OUT_OF_POOL_MEMORY ? "VK_ERROR_OUT_OF_POOL_MEMORY"
                                            : "other VkResult error");
    if (r == VK_ERROR_OUT_OF_POOL_MEMORY) {
        printf("OK: spec-conformant behaviour\n");
        return 0;
    }
    if (r == VK_SUCCESS) {
        printf("BUG: allocation succeeded from an insufficient pool "
               "(spec requires VK_ERROR_OUT_OF_POOL_MEMORY)\n");
        return 1;
    }
    return 2;
}
