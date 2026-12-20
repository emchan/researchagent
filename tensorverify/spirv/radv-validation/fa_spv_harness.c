/* fa_spv_harness.c — Route B of tensorverify/spirv/radv-validation/runbook.md
 *
 * Loads each producer/spv/fa_*.spv directly (no ggml), dispatches it on
 * RADV/ACO, and compares O (binding 5) against a CPU flash-attention
 * reference over the same inputs.
 *
 * Dispatch contract (extracted from ggml-vulkan.cpp + flash_attn_base.glsl,
 * gqa_ratio = 1, k_num = 1, no mask / sinks / bias / softcap):
 *   local size   = (WorkGroupSize, 1, 1)   [local_size_y/z are literal 1]
 *   dispatch     = (ceil(N/Br), n_heads, batch)
 *   push constants: vk_flash_attn_push_constants (32 words, 128 bytes)
 *   bindings     0 Q(f32) 1 K 2 V 3 M 4 S 5 O(f32) 6 MO
 *
 * Build:  gcc -O2 -Wall -o fa_spv_harness fa_spv_harness.c -lvulkan -lm
 * Run:    VK_ICD_FILENAMES=/usr/share/vulkan/icd.d/radeon_icd.json \
 *             ./fa_spv_harness <dir-with-.spv>
 */
#define _GNU_SOURCE
#include <vulkan/vulkan.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <math.h>
#include <stdint.h>

/* ---- problem shape (one config for all five variants) ---------------- */
#define HSK      64u        /* Q/K head dim                                  */
#define HSV      64u        /* V head dim = O head dim                       */
#define NQ       16u        /* query rows (multiple of Br)                   */
#define NKV      64u        /* KV length (multiple of Bc)                    */
#define NHEAD    2u         /* query heads = K/V heads (no GQA)              */
#define NBATCH   1u
#define BR       8u
#define BC       32u
#define WG       256u       /* WorkGroupSize (spec id 0)                     */
#define DSPLIT   8u         /* spec id 6                                     */
#define ROWSPLIT 1u         /* spec id 7                                     */
#define SCALE    0.125f     /* 1/sqrt(HSK)                                   */

#define Q_ELEMS  (HSK * NQ * NHEAD * NBATCH)
#define O_ELEMS  (HSV * NHEAD * NQ * NBATCH)
#define KQ8_SIZE ((size_t)NHEAD * NKV * (HSK / 32u) * 34u)  /* Q8_0 K bytes  */
#define KF16_SIZE ((size_t)NHEAD * NKV * HSK * 2u)          /* F16 K/V bytes  */

/* ---- helpers ----------------------------------------------------------- */
static void die(const char *msg, VkResult r) {
    fprintf(stderr, "FATAL: %s (VkResult=%d)\n", msg, r);
    exit(1);
}
#define VKCK(f, msg) do { VkResult _r = (f); if (_r != VK_SUCCESS) die(msg, _r); } while (0)

static void *read_file(const char *path, size_t *len) {
    FILE *f = fopen(path, "rb");
    if (!f) return NULL;
    fseek(f, 0, SEEK_END); *len = (size_t)ftell(f); fseek(f, 0, SEEK_SET);
    void *buf = malloc(*len);
    if (fread(buf, 1, *len, f) != *len) { fclose(f); free(buf); return NULL; }
    fclose(f);
    return buf;
}

/* float <-> IEEE half (round-to-nearest-even) */
static uint16_t f32_to_f16(float f) {
    uint32_t x; memcpy(&x, &f, 4);
    uint32_t sign = (x >> 16) & 0x8000u;
    int32_t exp = (int32_t)((x >> 23) & 0xFF) - 127 + 15;
    uint32_t mant = x & 0x7FFFFFu;
    if (((x >> 23) & 0xFF) == 0xFF) return (uint16_t)(sign | 0x7C00u | (mant ? 0x200u : 0));
    if (exp >= 31) return (uint16_t)(sign | 0x7C00u);
    if (exp <= 0) {
        if (exp < -10) return (uint16_t)sign;
        mant |= 0x800000u;
        uint32_t sh = (uint32_t)(14 - exp);
        uint32_t half = mant >> sh;
        uint32_t rem = mant & ((1u << sh) - 1);
        uint32_t mid = 1u << (sh - 1);
        if (rem > mid || (rem == mid && (half & 1))) half++;
        return (uint16_t)(sign | half);
    }
    uint32_t half = ((uint32_t)exp << 10) | (mant >> 13);
    uint32_t rem = mant & 0x1FFFu;
    if (rem > 0x1000u || (rem == 0x1000u && (half & 1))) half++;
    return (uint16_t)(sign | half);
}
static float f16_to_f32(uint16_t h) {
    uint32_t sign = (uint32_t)(h & 0x8000u) << 16;
    uint32_t exp = (h >> 10) & 0x1Fu;
    uint32_t mant = h & 0x3FFu;
    uint32_t out;
    if (exp == 0) {
        if (mant == 0) { out = sign; }
        else {
            exp = 127 - 15 + 1;
            while (!(mant & 0x400u)) { mant <<= 1; exp--; }
            mant &= 0x3FFu;
            out = sign | (exp << 23) | (mant << 13);
        }
    } else if (exp == 31) out = sign | 0x7F800000u | (mant << 13);
    else out = sign | ((exp + 127 - 15) << 23) | (mant << 13);
    float f; memcpy(&f, &out, 4); return f;
}

/* deterministic inputs */
static uint32_t rng_state = 0xC0FFEEu;
static float rnd01(void) {
    rng_state = rng_state * 1664525u + 1013904223u;
    return (float)(rng_state >> 8) / (float)0x1000000u;      /* [0,1)   */
}
static float rnd_sym(void) { return 2.0f * rnd01() - 1.0f; } /* [-1,1)  */

/* ---- per-variant description ------------------------------------------- */
typedef struct {
    const char *file, *name;
    uint32_t ktype, vtype;    /* ggml_type enum (spec ids 12/13)            */
    uint32_t kblock, vblock;  /* FaBlockBytes   (spec ids 14/15)            */
    float atol, rtol;
} variant_t;

static const variant_t VARIANTS[] = {
    { "fa_scalar_fp32.spv", "scalar_fp32", 1, 1,  2,  2, 1e-4f, 1e-4f },
    { "fa_scalar_f16.spv",  "scalar_f16",  1, 1,  2,  2, 1e-2f, 2e-2f },
    { "fa_dot2_f16.spv",    "dot2_f16",    1, 1,  2,  2, 1e-2f, 2e-2f },
    { "fa_mmq_int8.spv",    "mmq_int8",    8, 1, 34,  2, 3e-2f, 5e-2f }, /* Q8_0 K, F16 V */
    { "fa_cm2_f16.spv",     "cm2_f16",     1, 1,  2,  2, 1e-2f, 2e-2f },
};
#define NVARIANTS ((int)(sizeof(VARIANTS)/sizeof(VARIANTS[0])))

/* ---- CPU reference ------------------------------------------------------
 * O layout (from the shader store): d + head*HSV + row*HSV*NHEAD (+ batch).
 * K is F16 (k_is_q8 = 0) or ggml Q8_0 blocks {f16 d; i8 qs[32]} (k_is_q8 = 1).
 * V is always F16. Softmax over the full KV range (mask/bias/sinks/softcap
 * all disabled in the harness config). Accumulation in double. */
static void cpu_ref(const float *Q, const void *K, const void *V,
                    int k_is_q8, float *O)
{
    const uint16_t *Vf = (const uint16_t *)V;
    double *s = malloc(NKV * sizeof(double));
    double *w = malloc(NKV * sizeof(double));
    for (uint32_t b = 0; b < NBATCH; b++)
    for (uint32_t h = 0; h < NHEAD; h++) {
        for (uint32_t r = 0; r < NQ; r++) {
            const float *q = Q + ((b * NHEAD + h) * NQ + r) * HSK;
            double best = -1e300;
            for (uint32_t k = 0; k < NKV; k++) {
                double acc = 0.0;
                if (k_is_q8) {
                    const uint8_t *kb = (const uint8_t *)K + ((size_t)h * NKV + k) * (HSK / 32) * 34;
                    for (uint32_t blk = 0; blk < HSK / 32; blk++) {
                        float d;
                        uint16_t dh; memcpy(&dh, kb + blk * 34, 2);
                        d = f16_to_f32(dh);
                        const int8_t *qs = (const int8_t *)(kb + blk * 34 + 2);
                        for (int i = 0; i < 32; i++)
                            acc += (double)q[blk * 32 + i] * ((double)d * qs[i]);
                    }
                } else {
                    const uint16_t *kh = (const uint16_t *)K + ((size_t)h * NKV + k) * HSK;
                    for (uint32_t d = 0; d < HSK; d++)
                        acc += (double)q[d] * (double)f16_to_f32(kh[d]);
                }
                s[k] = (double)SCALE * acc;
                if (s[k] > best) best = s[k];
            }
            double z = 0.0;
            for (uint32_t k = 0; k < NKV; k++) { w[k] = exp(s[k] - best); z += w[k]; }
            for (uint32_t d = 0; d < HSV; d++) {
                double acc = 0.0;
                for (uint32_t k = 0; k < NKV; k++) {
                    float v = f16_to_f32(Vf[((size_t)h * NKV + k) * HSV + d]);
                    acc += (double)w[k] * (double)v;
                }
                O[(size_t)d + (size_t)h * HSV
                  + (size_t)r * HSV * NHEAD
                  + (size_t)b * HSV * NHEAD * NQ] = (float)(acc / z);
            }
        }
    }
    free(s); free(w);
}

/* ---- vulkan scaffolding ------------------------------------------------- */
typedef struct { VkBuffer buf; VkDeviceMemory mem; void *map; size_t size; } gpu_buf_t;

static uint32_t find_mem_type(VkPhysicalDevice pd, uint32_t bits, VkMemoryPropertyFlags want) {
    VkPhysicalDeviceMemoryProperties mp;
    vkGetPhysicalDeviceMemoryProperties(pd, &mp);
    for (uint32_t i = 0; i < mp.memoryTypeCount; i++)
        if ((bits & (1u << i)) && (mp.memoryTypes[i].propertyFlags & want) == want)
            return i;
    for (uint32_t i = 0; i < mp.memoryTypeCount; i++)
        if ((bits & (1u << i)) && (mp.memoryTypes[i].propertyFlags & VK_MEMORY_PROPERTY_HOST_VISIBLE_BIT))
            return i;
    return UINT32_MAX;
}

static gpu_buf_t buf_create(VkPhysicalDevice pd, VkDevice dev, size_t size) {
    gpu_buf_t b; memset(&b, 0, sizeof b); b.size = size;
    VkBufferCreateInfo ci = {VK_STRUCTURE_TYPE_BUFFER_CREATE_INFO};
    ci.size = size; ci.usage = VK_BUFFER_USAGE_STORAGE_BUFFER_BIT;
    ci.sharingMode = VK_SHARING_MODE_EXCLUSIVE;
    VKCK(vkCreateBuffer(dev, &ci, NULL, &b.buf), "vkCreateBuffer");
    VkMemoryRequirements mr; vkGetBufferMemoryRequirements(dev, b.buf, &mr);
    VkMemoryAllocateInfo ai = {VK_STRUCTURE_TYPE_MEMORY_ALLOCATE_INFO};
    ai.allocationSize = mr.size;
    ai.memoryTypeIndex = find_mem_type(pd, mr.memoryTypeBits,
        VK_MEMORY_PROPERTY_HOST_VISIBLE_BIT | VK_MEMORY_PROPERTY_HOST_COHERENT_BIT);
    if (ai.memoryTypeIndex == UINT32_MAX)
        ai.memoryTypeIndex = find_mem_type(pd, mr.memoryTypeBits, VK_MEMORY_PROPERTY_HOST_VISIBLE_BIT);
    if (ai.memoryTypeIndex == UINT32_MAX) die("no host-visible memory type", -1);
    VKCK(vkAllocateMemory(dev, &ai, NULL, &b.mem), "vkAllocateMemory");
    VKCK(vkBindBufferMemory(dev, b.buf, b.mem, 0), "vkBindBufferMemory");
    VKCK(vkMapMemory(dev, b.mem, 0, VK_WHOLE_SIZE, 0, &b.map), "vkMapMemory");
    return b;
}
static void buf_destroy(VkDevice dev, gpu_buf_t *b) {
    if (b->map) vkUnmapMemory(dev, b->mem);
    if (b->buf) vkDestroyBuffer(dev, b->buf, NULL);
    if (b->mem) vkFreeMemory(dev, b->mem, NULL);
    memset(b, 0, sizeof(*b));
}

/* ---- module pre-flight ---------------------------------------------------
 * Some artifacts declare SPIR-V extensions the installed driver does not
 * expose (dot2: SPV_VALVE_mixed_float_dot_product; cm2: SPV_NV_* family).
 * Feeding those to RADV was observed to SEGFAULT the driver inside
 * vkCreateComputePipelines (Mesa 25.2.8) instead of returning an error,
 * so the harness refuses them up front and records them as findings. */
static int module_missing_exts(const void *spv, size_t len,
                               const VkExtensionProperties *avail, uint32_t navail,
                               char *why, size_t whysz)
{
    static const struct { const char *spirv, *vk; } map[] = {
        { "SPV_KHR_integer_dot_product",             "VK_KHR_shader_integer_dot_product" },
        { "SPV_KHR_vulkan_memory_model",             "VK_KHR_vulkan_memory_model" },
        { "SPV_KHR_physical_storage_buffer",         "VK_KHR_buffer_device_address" },
        { "SPV_KHR_buffer_device_address",           "VK_KHR_buffer_device_address" },
        { "SPV_KHR_cooperative_matrix",              "VK_KHR_cooperative_matrix" },
        { "SPV_VALVE_mixed_float_dot_product",       "VK_VALVE_mixed_float_dot_product" },
        { "SPV_NV_cooperative_matrix2",              "VK_NV_cooperative_matrix2" },
        { "SPV_NV_cooperative_matrix_decode_vector", "VK_NV_cooperative_matrix_decode_vector" },
        { "SPV_NV_tensor_addressing",                "VK_NV_tensor_addressing" },
    };
    const uint32_t *w = (const uint32_t *)spv;
    size_t nw = len / 4;
    if (nw < 5 || w[0] != 0x07230203u) return 0;
    why[0] = 0;
    int missing = 0;
    size_t i = 5;
    while (i < nw) {
        uint32_t op = w[i] & 0xFFFFu, ln = w[i] >> 16;
        if (ln == 0 || i + ln > nw) break;
        if (op == 10) {                       /* OpExtension */
            char ext[128]; size_t k = 0;
            for (size_t j = 1; j < ln && k + 4 < sizeof ext; j++) {
                for (int b = 0; b < 4; b++) {
                    char c = (char)((w[i + j] >> (8 * b)) & 0xFF);
                    if (!c) { j = ln; break; }
                    ext[k++] = c;
                }
            }
            ext[k] = 0;
            const char *vkext = NULL;
            for (size_t m = 0; m < sizeof map / sizeof map[0]; m++)
                if (!strcmp(map[m].spirv, ext)) { vkext = map[m].vk; break; }
            int have = 0;
            if (vkext)
                for (uint32_t a = 0; a < navail; a++)
                    if (!strcmp(avail[a].extensionName, vkext)) { have = 1; break; }
            if (!have) {
                missing++;
                snprintf(why + strlen(why), whysz - strlen(why), "%s%s%s",
                         why[0] ? ", " : "", vkext ? vkext : ext,
                         vkext ? "" : " (device ext unknown)");
            }
        }
        i += ln;
    }
    return missing;
}

/* ---- main --------------------------------------------------------------- */
int main(int argc, char **argv) {
    setvbuf(stdout, NULL, _IOLBF, 0);   /* keep evidence if a driver crashes */
    const char *spv_dir = argc > 1 ? argv[1] : "../producer/spv";

    VkInstanceCreateInfo ici = {VK_STRUCTURE_TYPE_INSTANCE_CREATE_INFO};
    VkApplicationInfo ai = {VK_STRUCTURE_TYPE_APPLICATION_INFO};
    ai.pApplicationName = "fa_spv_harness"; ai.apiVersion = VK_API_VERSION_1_3;
    ici.pApplicationInfo = &ai;
    VkInstance inst;
    VKCK(vkCreateInstance(&ici, NULL, &inst), "vkCreateInstance");

    uint32_t ndev = 0;
    vkEnumeratePhysicalDevices(inst, &ndev, NULL);
    if (!ndev) die("no Vulkan devices", -1);
    VkPhysicalDevice *pds = calloc(ndev, sizeof *pds);
    vkEnumeratePhysicalDevices(inst, &ndev, pds);
    VkPhysicalDevice pd = pds[0];
    for (uint32_t i = 0; i < ndev; i++) {
        VkPhysicalDeviceProperties p; vkGetPhysicalDeviceProperties(pds[i], &p);
        if (p.vendorID == 0x1002) { pd = pds[i]; break; }   /* prefer AMD */
    }
    VkPhysicalDeviceProperties props;
    vkGetPhysicalDeviceProperties(pd, &props);
    printf("device: %s (vendor 0x%x, api %u.%u.%u)\n", props.deviceName, props.vendorID,
           VK_VERSION_MAJOR(props.apiVersion), VK_VERSION_MINOR(props.apiVersion),
           VK_VERSION_PATCH(props.apiVersion));

    VkPhysicalDeviceSubgroupProperties sgp = {VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_SUBGROUP_PROPERTIES};
    VkPhysicalDeviceProperties2 p2 = {VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_PROPERTIES_2};
    p2.pNext = &sgp;
    vkGetPhysicalDeviceProperties2(pd, &p2);
    uint32_t sg = sgp.subgroupSize;
    printf("subgroupSize = %u\n", sg);

    uint32_t nqf = 0;
    vkGetPhysicalDeviceQueueFamilyProperties(pd, &nqf, NULL);
    VkQueueFamilyProperties *qf = calloc(nqf, sizeof *qf);
    vkGetPhysicalDeviceQueueFamilyProperties(pd, &nqf, qf);
    uint32_t qfam = UINT32_MAX;
    for (uint32_t i = 0; i < nqf; i++)
        if (qf[i].queueFlags & VK_QUEUE_COMPUTE_BIT) { qfam = i; break; }
    if (qfam == UINT32_MAX) die("no compute queue", -1);

    /* device extensions: enable whatever is available from the desired set.
     * VK_VALVE_mixed_float_dot_product (dot2) and VK_NV_cooperative_matrix2 /
     * VK_NV_tensor_addressing (cm2) are deliberately absent from this list —
     * if the driver lacks them, pipeline creation fails and that is recorded
     * as a finding, not an error. */
    static const char *want_exts[] = {
        "VK_KHR_shader_integer_dot_product",
        "VK_KHR_vulkan_memory_model",
        "VK_KHR_buffer_device_address",
        "VK_EXT_subgroup_size_control",
        "VK_KHR_cooperative_matrix",
    };
    uint32_t navail = 0;
    vkEnumerateDeviceExtensionProperties(pd, NULL, &navail, NULL);
    VkExtensionProperties *avail = calloc(navail, sizeof *avail);
    vkEnumerateDeviceExtensionProperties(pd, NULL, &navail, avail);
    const char *enabled[8]; uint32_t nenabled = 0;
    printf("enabled device extensions:");
    for (size_t e = 0; e < sizeof(want_exts) / sizeof(want_exts[0]); e++) {
        for (uint32_t i = 0; i < navail; i++)
            if (!strcmp(avail[i].extensionName, want_exts[e])) {
                enabled[nenabled++] = want_exts[e];
                printf(" %s", want_exts[e]);
                break;
            }
    }
    printf("\n");

    /* query supported features (never request something unsupported).
     * subgroupSizeControl/computeFullSubgroups are core 1.3 fields of
     * VkPhysicalDeviceVulkan13Features (VUID-VkDeviceCreateInfo-pNext-06532
     * forbids chaining the old EXT struct alongside Vulkan13Features). */
    VkPhysicalDeviceVulkan11Features q11 = {VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_VULKAN_1_1_FEATURES};
    VkPhysicalDeviceVulkan12Features q12 = {VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_VULKAN_1_2_FEATURES};
    q12.pNext = &q11;
    VkPhysicalDeviceVulkan13Features q13 = {VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_VULKAN_1_3_FEATURES};
    q13.pNext = &q12;
    VkPhysicalDeviceFeatures2 qf2 = {VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_FEATURES_2};
    qf2.pNext = &q13;
    vkGetPhysicalDeviceFeatures2(pd, &qf2);
    int have_ssc = q13.subgroupSizeControl;   /* core-1.3 subgroup size control */

    float prio = 1.0f;
    VkDeviceQueueCreateInfo qci = {VK_STRUCTURE_TYPE_DEVICE_QUEUE_CREATE_INFO};
    qci.queueFamilyIndex = qfam; qci.queueCount = 1; qci.pQueuePriorities = &prio;

    VkDeviceCreateInfo dci = {VK_STRUCTURE_TYPE_DEVICE_CREATE_INFO};
    dci.pNext = &q13;
    dci.queueCreateInfoCount = 1; dci.pQueueCreateInfos = &qci;
    dci.enabledExtensionCount = nenabled; dci.ppEnabledExtensionNames = enabled;
    dci.pEnabledFeatures = &qf2.features;
    VkDevice dev;
    VKCK(vkCreateDevice(pd, &dci, NULL, &dev), "vkCreateDevice");
    VkQueue queue; vkGetDeviceQueue(dev, qfam, 0, &queue);

    VkCommandPoolCreateInfo pci = {VK_STRUCTURE_TYPE_COMMAND_POOL_CREATE_INFO};
    pci.flags = VK_COMMAND_POOL_CREATE_RESET_COMMAND_BUFFER_BIT;
    pci.queueFamilyIndex = qfam;
    VkCommandPool pool;
    VKCK(vkCreateCommandPool(dev, &pci, NULL, &pool), "vkCreateCommandPool");

    printf("harness config: HSK=HSV=%u N=%u KV=%u heads=%u Br=%u Bc=%u WG=%u Dsplit=%u scale=%g\n",
           HSK, NQ, NKV, NHEAD, BR, BC, WG, DSPLIT, (double)SCALE);
    printf("local size = (%u,1,1), dispatch = (%u,%u,%u)\n\n",
           WG, (NQ + BR - 1) / BR, NHEAD, NBATCH);

    /* descriptor set layout: 7 storage buffers */
    VkDescriptorSetLayoutBinding bl[7];
    for (int i = 0; i < 7; i++) {
        bl[i].binding = (uint32_t)i;
        bl[i].descriptorType = VK_DESCRIPTOR_TYPE_STORAGE_BUFFER;
        bl[i].descriptorCount = 1;
        bl[i].stageFlags = VK_SHADER_STAGE_COMPUTE_BIT;
    }
    VkDescriptorSetLayoutCreateInfo dslci = {VK_STRUCTURE_TYPE_DESCRIPTOR_SET_LAYOUT_CREATE_INFO};
    dslci.bindingCount = 7; dslci.pBindings = bl;
    VkDescriptorSetLayout dsl;
    VKCK(vkCreateDescriptorSetLayout(dev, &dslci, NULL, &dsl), "vkCreateDescriptorSetLayout");

    VkPushConstantRange pcr = { VK_SHADER_STAGE_COMPUTE_BIT, 0, 128 };
    VkPipelineLayoutCreateInfo plci = {VK_STRUCTURE_TYPE_PIPELINE_LAYOUT_CREATE_INFO};
    plci.setLayoutCount = 1; plci.pSetLayouts = &dsl;
    plci.pushConstantRangeCount = 1; plci.pPushConstantRanges = &pcr;
    VkPipelineLayout pl;
    VKCK(vkCreatePipelineLayout(dev, &plci, NULL, &pl), "vkCreatePipelineLayout");

    VkDescriptorPoolSize dps = { VK_DESCRIPTOR_TYPE_STORAGE_BUFFER, 8 };
    VkDescriptorPoolCreateInfo dpci = {VK_STRUCTURE_TYPE_DESCRIPTOR_POOL_CREATE_INFO};
    dpci.flags = VK_DESCRIPTOR_POOL_CREATE_FREE_DESCRIPTOR_SET_BIT;
    dpci.maxSets = 2; dpci.poolSizeCount = 1; dpci.pPoolSizes = &dps;
    VkDescriptorPool dpool;
    VKCK(vkCreateDescriptorPool(dev, &dpci, NULL, &dpool), "vkCreateDescriptorPool");

    /* shared input tensors (identical across variants) */
    float *Q = malloc(Q_ELEMS * sizeof(float));
    uint16_t *Kf16 = malloc(KF16_SIZE);
    uint16_t *Vf16 = malloc(KF16_SIZE);
    uint8_t  *Kq8  = malloc(KQ8_SIZE);
    for (size_t i = 0; i < Q_ELEMS; i++) Q[i] = rnd_sym();
    for (uint32_t h = 0; h < NHEAD; h++)
    for (uint32_t k = 0; k < NKV; k++) {
        float row[HSK];
        for (uint32_t d = 0; d < HSK; d++) {
            row[d] = rnd_sym();
            Kf16[(size_t)(h * NKV + k) * HSK + d] = f32_to_f16(row[d]);
        }
        for (uint32_t d = 0; d < HSV; d++)
            Vf16[(size_t)(h * NKV + k) * HSV + d] = f32_to_f16(rnd_sym());
        /* Q8_0 K: ggml layout {f16 d; int8 qs[32]} per 32-element block */
        for (uint32_t blk = 0; blk < HSK / 32; blk++) {
            const float *p = row + blk * 32;
            float amax = 0.f;
            for (int i = 0; i < 32; i++) if (fabsf(p[i]) > amax) amax = fabsf(p[i]);
            float d = amax / 127.0f;
            if (d == 0.f) d = 1.f;
            uint8_t *bp = Kq8 + (((size_t)h * NKV + k) * (HSK / 32) + blk) * 34;
            uint16_t dh = f32_to_f16(d);
            memcpy(bp, &dh, 2);
            for (int i = 0; i < 32; i++) {
                int qq = (int)lrintf(p[i] / d);
                if (qq > 127) qq = 127;
                if (qq < -127) qq = -127;
                bp[2 + i] = (uint8_t)(int8_t)qq;
            }
        }
    }
    float *ref_O = malloc(O_ELEMS * sizeof(float));

    printf("%-14s %-6s %-12s %s\n", "VARIANT", "RESULT", "MAX_ABS", "DETAIL");
    int nrun = 0, nfail = 0, nskip = 0;

    for (int vi = 0; vi < NVARIANTS; vi++) {
        const variant_t *V = &VARIANTS[vi];
        char path[512];
        snprintf(path, sizeof path, "%s/%s", spv_dir, V->file);
        size_t spv_len = 0;
        void *spv = read_file(path, &spv_len);
        if (!spv) {
            printf("%-14s %-6s %-12s cannot read %s\n", V->name, "SKIP", "-", path);
            nrun++; nfail++; continue;
        }
        /* pre-flight: refuse modules whose SPIR-V extensions the driver
         * lacks (RADV segfaults on them — see module_missing_exts) */
        char why[512];
        int missing = module_missing_exts(spv, spv_len, avail, navail, why, sizeof why);
        if (missing) {
            printf("%-14s %-6s %-12s module needs unsupported: %s "
                   "[recorded finding: driver extension gap]\n",
                   V->name, "EXT_SKIP", "-", why);
            nrun++; nskip++; free(spv); continue;
        }
        nrun++;

        /* reference for this variant's K type */
        if (V->ktype == 8) cpu_ref(Q, Kq8, Vf16, 1, ref_O);
        else               cpu_ref(Q, Kf16, Vf16, 0, ref_O);

        /* buffers: Q K V M S O MO */
        size_t ksize = (V->ktype == 8) ? KQ8_SIZE : KF16_SIZE;
        gpu_buf_t bq = buf_create(pd, dev, Q_ELEMS * 4);
        gpu_buf_t bk = buf_create(pd, dev, ksize);
        gpu_buf_t bv = buf_create(pd, dev, KF16_SIZE);
        gpu_buf_t bm = buf_create(pd, dev, 4096);
        gpu_buf_t bs = buf_create(pd, dev, 64);
        gpu_buf_t bo = buf_create(pd, dev, O_ELEMS * 4);
        gpu_buf_t bmo = buf_create(pd, dev, 4096);
        memcpy(bq.map, Q, Q_ELEMS * 4);
        if (V->ktype == 8) memcpy(bk.map, Kq8, KQ8_SIZE);
        else               memcpy(bk.map, Kf16, KF16_SIZE);
        memcpy(bv.map, Vf16, KF16_SIZE);
        memset(bm.map, 0, 4096);
        memset(bs.map, 0, 64);
        memset(bmo.map, 0, 4096);
        memset(bo.map, 0, O_ELEMS * 4);

        VkResult r;
        VkShaderModule sm;
        VkShaderModuleCreateInfo smci = {VK_STRUCTURE_TYPE_SHADER_MODULE_CREATE_INFO};
        smci.codeSize = spv_len; smci.pCode = (const uint32_t *)spv;
        r = vkCreateShaderModule(dev, &smci, NULL, &sm);
        if (r != VK_SUCCESS) {
            printf("%-14s %-6s %-12s vkCreateShaderModule=%d\n", V->name, "FAIL", "-", (int)r);
            nfail++; free(spv);
            buf_destroy(dev,&bq); buf_destroy(dev,&bk); buf_destroy(dev,&bv);
            buf_destroy(dev,&bm); buf_destroy(dev,&bs); buf_destroy(dev,&bo); buf_destroy(dev,&bmo);
            continue;
        }

        /* specialization constants 0..15 (ids from the module; see spvinfo) */
        uint32_t spec_vals[16] = {
            WG, BR, BC, HSK, HSV, 0 /*Clamp*/, DSPLIT, ROWSPLIT,
            sg, 0 /*shmem staging*/, 0 /*flags*/, 0 /*occupancy*/,
            V->ktype, V->vtype, V->kblock, V->vblock
        };
        VkSpecializationMapEntry map[16];
        for (int i = 0; i < 16; i++) {
            map[i].constantID = (uint32_t)i;
            map[i].offset = (uint32_t)(i * 4);
            map[i].size = 4;
        }
        VkSpecializationInfo speci = {16, map, sizeof spec_vals, spec_vals};

        VkPipelineShaderStageCreateInfo ssci = {VK_STRUCTURE_TYPE_PIPELINE_SHADER_STAGE_CREATE_INFO};
        ssci.stage = VK_SHADER_STAGE_COMPUTE_BIT; ssci.module = sm; ssci.pName = "main";
        ssci.pSpecializationInfo = &speci;

        VkComputePipelineCreateInfo cpci = {VK_STRUCTURE_TYPE_COMPUTE_PIPELINE_CREATE_INFO};
        cpci.stage = ssci; cpci.layout = pl;

        /* attempt 1: force the subgroup size to match spec id 8 (so the
         * shader's num_subgroups arithmetic cannot diverge from the HW) */
        VkPipelineShaderStageRequiredSubgroupSizeCreateInfo req =
            {VK_STRUCTURE_TYPE_PIPELINE_SHADER_STAGE_REQUIRED_SUBGROUP_SIZE_CREATE_INFO};
        VkPipeline pipe = VK_NULL_HANDLE;
        int forced = 0;
        int do_force = have_ssc && !getenv("FA_NO_FORCE");
        if (do_force) {
            req.requiredSubgroupSize = sg;
            ssci.pNext = &req;
            cpci.stage = ssci;              /* re-copy so pNext is chained */
            r = vkCreateComputePipelines(dev, VK_NULL_HANDLE, 1, &cpci, NULL, &pipe);
            ssci.pNext = NULL;
            cpci.stage = ssci;
            if (r == VK_SUCCESS) forced = 1;
        }
        if (!forced)
            r = vkCreateComputePipelines(dev, VK_NULL_HANDLE, 1, &cpci, NULL, &pipe);

        if (r != VK_SUCCESS) {
            const char *es = "see VkResult";
            if (r == VK_ERROR_EXTENSION_NOT_PRESENT)
                es = "EXTENSION_NOT_PRESENT [recorded finding: module needs a device extension this driver lacks]";
            else if (r == VK_ERROR_FEATURE_NOT_PRESENT)
                es = "FEATURE_NOT_PRESENT [recorded finding]";
            printf("%-14s %-6s %-12s pipeline creation failed: %s (%d)\n",
                   V->name, "FAIL", "-", es, (int)r);
            nfail++;
            vkDestroyShaderModule(dev, sm, NULL); free(spv);
            buf_destroy(dev,&bq); buf_destroy(dev,&bk); buf_destroy(dev,&bv);
            buf_destroy(dev,&bm); buf_destroy(dev,&bs); buf_destroy(dev,&bo); buf_destroy(dev,&bmo);
            continue;
        }

        /* descriptor set */
        VkDescriptorSetAllocateInfo dsai = {VK_STRUCTURE_TYPE_DESCRIPTOR_SET_ALLOCATE_INFO};
        dsai.descriptorPool = dpool; dsai.descriptorSetCount = 1; dsai.pSetLayouts = &dsl;
        VkDescriptorSet dset;
        VKCK(vkAllocateDescriptorSets(dev, &dsai, &dset), "vkAllocateDescriptorSets");
        VkDescriptorBufferInfo dbi[7] = {
            {bq.buf,0,VK_WHOLE_SIZE},{bk.buf,0,VK_WHOLE_SIZE},{bv.buf,0,VK_WHOLE_SIZE},
            {bm.buf,0,VK_WHOLE_SIZE},{bs.buf,0,VK_WHOLE_SIZE},{bo.buf,0,VK_WHOLE_SIZE},
            {bmo.buf,0,VK_WHOLE_SIZE},
        };
        VkWriteDescriptorSet wd[7];
        for (int i = 0; i < 7; i++) {
            memset(&wd[i], 0, sizeof wd[i]);
            wd[i].sType = VK_STRUCTURE_TYPE_WRITE_DESCRIPTOR_SET;
            wd[i].dstSet = dset; wd[i].dstBinding = (uint32_t)i;
            wd[i].descriptorCount = 1; wd[i].descriptorType = VK_DESCRIPTOR_TYPE_STORAGE_BUFFER;
            wd[i].pBufferInfo = &dbi[i];
        }
        vkUpdateDescriptorSets(dev, 7, wd, 0, NULL);

        /* push constants: vk_flash_attn_push_constants (32 words, 128 bytes) */
        uint32_t pc[32];
        memset(pc, 0, sizeof pc);
        pc[0] = NQ;            /* N                                          */
        pc[1] = NKV;           /* KV                                         */
        pc[2] = NHEAD;         /* ne1 = dst dim1 = n_heads                    */
        pc[3] = NQ;            /* ne2 = dst dim2 = N (GGML_ASSERT ne2 == N)   */
        pc[4] = NBATCH;        /* ne3                                         */
        pc[5] = NHEAD;         /* neq2 = n_heads of Q                         */
        pc[6] = NKV;           /* host passes nek1 in the shader's neq3 slot  */
        pc[7] = NHEAD;         /* nek2                                        */
        pc[8] = NBATCH;        /* nek3                                        */
        pc[9] = NHEAD;         /* nev2                                        */
        pc[10] = NBATCH;       /* nev3                                        */
        pc[11] = NQ;           /* nem1 (unused: mask disabled)                */
        pc[12] = 1;            /* nem2 — keeps the mask branch compiled out   */
        pc[13] = 1;            /* nem3                                         */
        pc[14] = HSK;          /* nb01 = q_stride in elements                  */
        pc[15] = HSK * NQ * 4;        /* nb02 bytes                           */
        pc[16] = HSK * NQ * NHEAD * 4;/* nb03 bytes                           */
        if (V->ktype == 8) {   /* Q8_0 K: strides in blocks / raw bytes        */
            pc[17] = HSK / 32;                 /* nb11 = 2 blocks per row      */
            pc[18] = (HSK / 32 * 34) * NKV;    /* nb12 bytes                   */
            pc[19] = (HSK / 32 * 34) * NKV * NHEAD;
        } else {
            pc[17] = HSK;                       /* nb11 = elements             */
            pc[18] = HSK * NKV * 2;
            pc[19] = HSK * NKV * 2 * NHEAD;
        }
        pc[20] = HSV;                /* nb21 = v_stride in elements             */
        pc[21] = HSV * NKV * 2;      /* nb22 bytes                              */
        pc[22] = HSV * NKV * 2 * NHEAD;
        { float f; f = SCALE;       memcpy(&pc[23], &f, 4); }  /* scale         */
        { float f; f = 0.0f;        memcpy(&pc[24], &f, 4); }  /* max_bias      */
        { float f; f = 0.0f;        memcpy(&pc[25], &f, 4); }  /* logit_softcap */
        pc[26] = 2;                 /* mask_n_head_log2 (sink bit clear)        */
        { float f; f = 1.0f;        memcpy(&pc[27], &f, 4); }  /* m0            */
        { float f; f = 1.0f;        memcpy(&pc[28], &f, 4); }  /* m1            */
        pc[29] = 1;                 /* gqa_ratio                                */
        pc[30] = NKV;               /* split_kv                                 */
        pc[31] = 1;                 /* k_num                                    */

        /* command buffer */
        VkCommandBufferAllocateInfo cbai = {VK_STRUCTURE_TYPE_COMMAND_BUFFER_ALLOCATE_INFO};
        cbai.commandPool = pool;
        cbai.level = VK_COMMAND_BUFFER_LEVEL_PRIMARY; cbai.commandBufferCount = 1;
        VkCommandBuffer cmd;
        VKCK(vkAllocateCommandBuffers(dev, &cbai, &cmd), "vkAllocateCommandBuffers");

        VkCommandBufferBeginInfo cbbi = {VK_STRUCTURE_TYPE_COMMAND_BUFFER_BEGIN_INFO};
        cbbi.flags = VK_COMMAND_BUFFER_USAGE_ONE_TIME_SUBMIT_BIT;
        vkBeginCommandBuffer(cmd, &cbbi);
        vkCmdBindPipeline(cmd, VK_PIPELINE_BIND_POINT_COMPUTE, pipe);
        vkCmdBindDescriptorSets(cmd, VK_PIPELINE_BIND_POINT_COMPUTE, pl, 0, 1, &dset, 0, NULL);
        vkCmdPushConstants(cmd, pl, VK_SHADER_STAGE_COMPUTE_BIT, 0, 128, pc);
        vkCmdDispatch(cmd, (NQ + BR - 1) / BR, NHEAD, NBATCH);
        VkMemoryBarrier mb = {VK_STRUCTURE_TYPE_MEMORY_BARRIER};
        mb.srcAccessMask = VK_ACCESS_SHADER_WRITE_BIT;
        mb.dstAccessMask = VK_ACCESS_HOST_READ_BIT;
        vkCmdPipelineBarrier(cmd, VK_PIPELINE_STAGE_COMPUTE_SHADER_BIT,
                             VK_PIPELINE_STAGE_HOST_BIT, 0, 1, &mb, 0, NULL, 0, NULL);
        vkEndCommandBuffer(cmd);

        VkSubmitInfo sub = {VK_STRUCTURE_TYPE_SUBMIT_INFO};
        sub.commandBufferCount = 1; sub.pCommandBuffers = &cmd;
        VKCK(vkQueueSubmit(queue, 1, &sub, VK_NULL_HANDLE), "vkQueueSubmit");
        VKCK(vkQueueWaitIdle(queue), "vkQueueWaitIdle");

        /* compare O against the reference */
        const float *out = (const float *)bo.map;
        float maxabs = 0.f;
        uint32_t nbad = 0, ninf = 0;
        for (uint32_t i = 0; i < O_ELEMS; i++) {
            float a = out[i], b = ref_O[i];
            if (!isfinite(a)) { ninf++; continue; }
            float e = fabsf(a - b);
            if (e > maxabs) maxabs = e;
            if (e > V->atol + V->rtol * fabsf(b)) nbad++;
        }
        int passed = (nbad == 0 && ninf == 0);
        if (!passed) nfail++;
        printf("%-14s %-6s %-12.6g %u/%u mismatched, %u non-finite%s\n",
               V->name, passed ? "PASS" : "FAIL", maxabs, nbad, O_ELEMS, ninf,
               forced ? " (subgroup size forced)" : "");

        vkDestroyPipeline(dev, pipe, NULL);
        vkDestroyShaderModule(dev, sm, NULL);
        vkFreeDescriptorSets(dev, dpool, 1, &dset);
        free(spv);
        buf_destroy(dev,&bq); buf_destroy(dev,&bk); buf_destroy(dev,&bv);
        buf_destroy(dev,&bm); buf_destroy(dev,&bs); buf_destroy(dev,&bo); buf_destroy(dev,&bmo);
    }

    printf("\nsummary: %d run, %d pass, %d fail, %d skipped (unsupported module extension)\n",
           nrun, nrun - nfail - nskip, nfail, nskip);
    return nfail ? 1 : 0;
}
