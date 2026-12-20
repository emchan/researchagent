/* fa_spv_harness.c — Route B of tensorverify/spirv/radv-validation/runbook.md
 *
 * Loads each producer/spv/fa_*.spv directly (no ggml), dispatches it on
 * RADV/ACO, and compares O (binding 5) against a CPU flash-attention
 * reference over the same inputs. v2: config sweep (shapes, tiling, Clamp,
 * causal mask, sinks, softcap+ALiBi) × runnable variants.
 *
 * Dispatch contract (extracted from ggml-vulkan.cpp + flash_attn_base.glsl,
 * gqa_ratio = 1, k_num = 1):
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

/* ---- per-config problem description ------------------------------------ */
typedef struct {
    const char *name;
    unsigned NQ, NKV, H;        /* query rows, KV length, heads (batch = 1)  */
    unsigned HSK, HSV;          /* Q/K dim, V dim                            */
    unsigned Br, Bc, Ds, Rs;    /* tile rows, tile cols, D_split, row_split  */
    unsigned sg;                /* spec SubGroupSize (must match HW wave)    */
    float scale;                /* pre-dot scale on Q                        */
    float softcap;              /* 0 = off; else S = cap*tanh(S/cap)         */
    float max_bias;             /* 0 = off; ALiBi slopes from m0/m1          */
    int causal;                 /* mask[k,r] = k<=r ? 0 : -inf               */
    int sinks;                  /* per-head attention sinks                  */
} cfg_t;

static const cfg_t CFGS[] = {
 /* name          NQ  KV  H  HSK HSV  Br Bc Ds Rs sg  scale  cap  bias mask sink */
  { "base",        16, 64, 2,  64, 64,  8,32, 8, 1, 64, .125f, 0,   0,  0,  0 },
  { "unaligned",   20, 48, 2,  64, 64,  8,32, 8, 1, 64, .125f, 0,   0,  0,  0 },
  { "tiling",      64,128, 4, 128, 64, 16,64,16, 1, 64, .125f, 0,   0,  0,  0 },
  { "mask",        16, 64, 2,  64, 64,  8,32, 8, 1, 64, .125f, 0,   0,  1,  0 },
  { "sinks",       16, 64, 2,  64, 64,  8,32, 8, 1, 64, .125f, 0,   0,  0,  1 },
  { "cap_alibi",   16, 64, 2,  64, 64,  8,32, 8, 1, 64, .125f, 10.f,8.f, 1, 0 },
  { "alibi_only",  16, 64, 2,  64, 64,  8,32, 8, 1, 64, .125f, 0,   8.f, 1, 0 },
  { "cap_only",    16, 64, 2,  64, 64,  8,32, 8, 1, 64, .125f, 10.f,0,   0,  0 },
};
#define NCFGS ((int)(sizeof(CFGS)/sizeof(CFGS[0])))

#define BATCH 1u
#define O_ELEMS(c)  ((c)->HSV * (c)->H * (c)->NQ * BATCH)
#define Q_ELEMS(c)  ((c)->HSK * (c)->NQ * (c)->H * BATCH)
#define KF16_SIZE(c) ((size_t)(c)->H * (c)->NKV * (c)->HSK * 2u)
#define V16_SIZE(c)  ((size_t)(c)->H * (c)->NKV * (c)->HSV * 2u)
#define KQ8_SIZE(c)  ((size_t)(c)->H * (c)->NKV * ((c)->HSK / 32u) * 34u)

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

static uint32_t rng_state = 0xC0FFEEu;
static float rnd01(void) {
    rng_state = rng_state * 1664525u + 1013904223u;
    return (float)(rng_state >> 8) / (float)0x1000000u;
}
static float rnd_sym(void) { return 2.0f * rnd01() - 1.0f; }

/* ---- per-variant description -------------------------------------------- */
typedef struct {
    const char *file, *name;
    uint32_t ktype, vtype;    /* ggml_type enum (spec ids 12/13)             */
    uint32_t kblock, vblock;  /* FaBlockBytes   (spec ids 14/15)             */
    float atol, rtol;
} variant_t;

static const variant_t VARIANTS[] = {
    { "fa_scalar_fp32.spv", "scalar_fp32", 1, 1,  2,  2, 1e-4f, 1e-4f },
    { "fa_scalar_f16.spv",  "scalar_f16",  1, 1,  2,  2, 1e-2f, 2e-2f },
    { "fa_mmq_int8.spv",    "mmq_int8",    8, 1, 34,  2, 3e-2f, 5e-2f }, /* Q8_0 K, F16 V */
    /* dot2/cm2 excluded: EXT pre-flight (see module_missing_exts) */
};
#define NVARIANTS ((int)(sizeof(VARIANTS)/sizeof(VARIANTS[0])))

/* ---- CPU reference ------------------------------------------------------
 * Per shader order: S = scale*dot; [softcap: S = cap*tanh(S)];
 * S += slope_h * mask (mask = -inf where disallowed); online softmax over
 * the full KV range; sinks fold exp(sink) into the denominator.
 * O layout: d + head*HSV + row*HSV*H (+ batch). K F16 or Q8_0; V F16;
 * mask f16 [KV,N,H]; sinks f32 [H]. Accumulation in double. */
static void cpu_ref(const cfg_t *c, const float *Q, const void *K, int k_is_q8,
                    const void *V, const uint16_t *M, const float *sinks, float *O)
{
    const uint16_t *Vf = (const uint16_t *)V;
    unsigned NQ = c->NQ, NKV = c->NKV, H = c->H, HSK = c->HSK, HSV = c->HSV;
    /* ALiBi slopes (host computes m0/m1 exactly as ggml does) */
    float m0 = powf(2.0f, -(c->max_bias) / (float)(1u << (unsigned)floorf(log2f((float)H))));
    float m1 = powf(2.0f, -(c->max_bias / 2.0f) / (float)(1u << (unsigned)floorf(log2f((float)H))));
    unsigned nhl = 1u << (unsigned)floorf(log2f((float)H));
    double *s = malloc(NKV * sizeof(double));
    double *w = malloc(NKV * sizeof(double));
    for (unsigned h = 0; h < H; h++) {
        float slope = 1.0f;
        if (c->max_bias > 0.0f) {
            unsigned exph = (h < nhl) ? h + 1 : 2 * (h - nhl) + 1;
            float base = (h < nhl) ? m0 : m1;
            slope = powf(base, (float)exph);
        }
        for (unsigned r = 0; r < NQ; r++) {
            const float *q = Q + ((h * NQ + r) * HSK);
            double best = -1e300;
            for (unsigned k = 0; k < NKV; k++) {
                double acc = 0.0;
                if (k_is_q8) {
                    const uint8_t *kb = (const uint8_t *)K +
                        ((size_t)h * NKV + k) * (HSK / 32) * 34;
                    for (unsigned blk = 0; blk < HSK / 32; blk++) {
                        uint16_t dh; memcpy(&dh, kb + blk * 34, 2);
                        float d = f16_to_f32(dh);
                        const int8_t *qs = (const int8_t *)(kb + blk * 34 + 2);
                        for (int i = 0; i < 32; i++)
                            acc += (double)q[blk * 32 + i] * ((double)d * qs[i]);
                    }
                } else {
                    const uint16_t *kh = (const uint16_t *)K +
                        ((size_t)h * NKV + k) * HSK;
                    for (unsigned d = 0; d < HSK; d++)
                        acc += (double)q[d] * (double)f16_to_f32(kh[d]);
                }
                double sc = (double)c->scale * acc;
                if (c->softcap != 0.0f)
                    sc = (double)c->softcap * tanh(sc / (double)c->softcap);
                if (c->causal) {
                    uint16_t mv = M[((size_t)h * NQ + r) * NKV + k];
                    float mfv = f16_to_f32(mv);
                    if (isinf(mfv) && mfv < 0) sc = -INFINITY;
                    else sc += (double)slope * mfv;
                }
                s[k] = sc;
                if (sc > best) best = sc;
            }
            /* sinks: O = Σe^(s-T)V / (Σe^(s-T) + e^(sink-T)), T = max(key max,
             * sink) — common factor cancels, so T may be either (matches CPU
             * ops.cpp: ms/vs fold with M = key-max only). */
            double sink = c->sinks ? (double)sinks[h] : -INFINITY;
            double top = best > sink ? best : sink;
            double z = exp(sink - top);             /* e^(sink-T); =0 if no sinks */
            for (unsigned k = 0; k < NKV; k++) {
                w[k] = isinf(s[k]) ? 0.0 : exp(s[k] - top);
                z += w[k];
            }
            for (unsigned d = 0; d < HSV; d++) {
                double acc = 0.0;
                for (unsigned k = 0; k < NKV; k++) {
                    float v = f16_to_f32(Vf[((size_t)h * NKV + k) * HSV + d]);
                    acc += w[k] * (double)v;
                }
                O[(size_t)d + (size_t)h * HSV + (size_t)r * HSV * H
                  + (size_t)0 * HSV * H * NQ] = (float)(acc / z);
            }
        }
    }
    free(s); free(w);
}

/* ---- vulkan scaffolding -------------------------------------------------- */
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

/* ---- module pre-flight (see runbook findings: RADV segfaults on some) ---- */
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
        if (op == 10) {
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

/* ---- main ---------------------------------------------------------------- */
int main(int argc, char **argv) {
    setvbuf(stdout, NULL, _IOLBF, 0);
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
        if (p.vendorID == 0x1002) { pd = pds[i]; break; }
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
    for (size_t e = 0; e < sizeof want_exts / sizeof want_exts[0]; e++) {
        for (uint32_t i = 0; i < navail; i++)
            if (!strcmp(avail[i].extensionName, want_exts[e])) {
                enabled[nenabled++] = want_exts[e];
                printf(" %s", want_exts[e]);
                break;
            }
    }
    printf("\n");

    VkPhysicalDeviceVulkan11Features q11 = {VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_VULKAN_1_1_FEATURES};
    VkPhysicalDeviceVulkan12Features q12 = {VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_VULKAN_1_2_FEATURES};
    q12.pNext = &q11;
    VkPhysicalDeviceVulkan13Features q13 = {VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_VULKAN_1_3_FEATURES};
    q13.pNext = &q12;
    VkPhysicalDeviceFeatures2 qf2 = {VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_FEATURES_2};
    qf2.pNext = &q13;
    vkGetPhysicalDeviceFeatures2(pd, &qf2);
    int have_ssc = q13.subgroupSizeControl;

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

    /* pre-read the modules once (pre-flight + pipeline creation per cfg) */
    typedef struct { void *spv; size_t len; int skipped; char why[512]; } mod_t;
    mod_t mods[NVARIANTS];
    for (int vi = 0; vi < NVARIANTS; vi++) {
        char path[512];
        snprintf(path, sizeof path, "%s/%s", spv_dir, VARIANTS[vi].file);
        mods[vi].spv = read_file(path, &mods[vi].len);
        mods[vi].skipped = 0; mods[vi].why[0] = 0;
        if (!mods[vi].spv) { snprintf(mods[vi].why, sizeof mods[vi].why, "cannot read %s", path); mods[vi].skipped = 1; continue; }
        if (module_missing_exts(mods[vi].spv, mods[vi].len, avail, navail,
                                mods[vi].why, sizeof mods[vi].why))
            mods[vi].skipped = 1;
    }

    printf("\n%-9s %-13s %-6s %-11s %s\n", "CONFIG", "VARIANT", "RESULT", "MAX_ABS", "DETAIL");
    int nrun = 0, nfail = 0, nskip = 0;

    for (int ci = 0; ci < NCFGS; ci++) {
        const cfg_t *c = &CFGS[ci];
        rng_state = 0xC0FFEEu;   /* identical inputs across variants */

        /* inputs */
        size_t qe = Q_ELEMS(c);
        float *Q = malloc(qe * sizeof(float));
        uint16_t *Kf16 = malloc(KF16_SIZE(c));
        uint16_t *Vf16 = malloc(V16_SIZE(c));
        uint8_t  *Kq8  = malloc(KQ8_SIZE(c));
        uint16_t *Mf16 = malloc((size_t)c->H * c->NQ * c->NKV * 2);
        float *sinks = malloc(c->H * sizeof(float));
        for (size_t i = 0; i < qe; i++) Q[i] = rnd_sym();
        for (unsigned h = 0; h < c->H; h++)
        for (unsigned k = 0; k < c->NKV; k++) {
            float row[c->HSK > 512 ? 512 : c->HSK];
            for (unsigned d = 0; d < c->HSK; d++) {
                row[d] = rnd_sym();
                Kf16[((size_t)h * c->NKV + k) * c->HSK + d] = f32_to_f16(row[d]);
            }
            for (unsigned d = 0; d < c->HSV; d++)
                Vf16[((size_t)h * c->NKV + k) * c->HSV + d] = f32_to_f16(rnd_sym());
            for (unsigned blk = 0; blk < c->HSK / 32; blk++) {
                const float *p = row + blk * 32;
                float amax = 0.f;
                for (int i = 0; i < 32; i++) if (fabsf(p[i]) > amax) amax = fabsf(p[i]);
                float d = amax / 127.0f;
                if (d == 0.f) d = 1.f;
                uint8_t *bp = Kq8 + (((size_t)h * c->NKV + k) * (c->HSK / 32) + blk) * 34;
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
        /* causal mask: M[h,r,k] = k<=r ? (alibi offset if max_bias else 0)
         * : -inf (f16). ggml semantics is literally S += slope*mask (CPU
         * ops.cpp `mv *= slope; s += mv`), so with ALiBi the allowed cells
         * carry the position offset (k-r). */
        uint16_t neg_inf16 = f32_to_f16(-INFINITY);
        for (unsigned h = 0; h < c->H; h++)
        for (unsigned r = 0; r < c->NQ; r++)
        for (unsigned k = 0; k < c->NKV; k++) {
            uint16_t v;
            if (k > r) v = neg_inf16;
            else if (c->max_bias > 0.0f) v = f32_to_f16((float)((int)k - (int)r));
            else v = 0;
            Mf16[((size_t)h * c->NQ + r) * c->NKV + k] = v;
        }
        for (unsigned h = 0; h < c->H; h++) sinks[h] = (h & 1) ? -0.25f : 0.5f;

        float *ref_O = malloc(O_ELEMS(c) * sizeof(float));

        for (int vi = 0; vi < NVARIANTS; vi++) {
            const variant_t *V = &VARIANTS[vi];
            nrun++;
            if (mods[vi].skipped) {
                printf("%-9s %-13s %-6s %-11s EXT_SKIP: %s\n",
                       c->name, V->name, "SKIP", "-", mods[vi].why);
                nskip++;
                continue;
            }
            int k_is_q8 = (V->ktype == 8);
            cpu_ref(c, Q, (const void *)(k_is_q8 ? Kq8 : Kf16), k_is_q8, Vf16,
                    c->causal ? Mf16 : NULL, c->sinks ? sinks : NULL, ref_O);

            size_t ksize = k_is_q8 ? KQ8_SIZE(c) : KF16_SIZE(c);
            size_t msize = (size_t)c->H * c->NQ * c->NKV * 2;
            gpu_buf_t bq = buf_create(pd, dev, qe * 4);
            gpu_buf_t bk = buf_create(pd, dev, ksize);
            gpu_buf_t bv = buf_create(pd, dev, V16_SIZE(c));
            gpu_buf_t bm = buf_create(pd, dev, msize < 4096 ? 4096 : msize);
            gpu_buf_t bs = buf_create(pd, dev, c->H * 4 < 64 ? 64 : c->H * 4);
            gpu_buf_t bo = buf_create(pd, dev, O_ELEMS(c) * 4);
            gpu_buf_t bmo = buf_create(pd, dev, 4096);
            memcpy(bq.map, Q, qe * 4);
            if (k_is_q8) memcpy(bk.map, Kq8, KQ8_SIZE(c));
            else         memcpy(bk.map, Kf16, KF16_SIZE(c));
            memcpy(bv.map, Vf16, V16_SIZE(c));
            if (c->causal) memcpy(bm.map, Mf16, msize);
            else memset(bm.map, 0, msize < 4096 ? 4096 : msize);
            if (c->sinks) memcpy(bs.map, sinks, c->H * 4);
            else memset(bs.map, 0, 64);
            memset(bmo.map, 0, 4096);
            memset(bo.map, 0, O_ELEMS(c) * 4);

            VkResult r;
            VkShaderModule sm;
            VkShaderModuleCreateInfo smci = {VK_STRUCTURE_TYPE_SHADER_MODULE_CREATE_INFO};
            smci.codeSize = mods[vi].len; smci.pCode = (const uint32_t *)mods[vi].spv;
            r = vkCreateShaderModule(dev, &smci, NULL, &sm);
            if (r != VK_SUCCESS) {
                printf("%-9s %-13s %-6s %-11s vkCreateShaderModule=%d\n",
                       c->name, V->name, "FAIL", "-", (int)r);
                nfail++;
                buf_destroy(dev,&bq); buf_destroy(dev,&bk); buf_destroy(dev,&bv);
                buf_destroy(dev,&bm); buf_destroy(dev,&bs); buf_destroy(dev,&bo); buf_destroy(dev,&bmo);
                continue;
            }

            /* Flags bits (ggml-vulkan.cpp:1556 get_fa_pipeline_state):
             * bit0 use_mask_opt, bit1 use_mask, bit2 use_logit_softcap,
             * bit3 old_amd_windows. Missing bit2 was caught by the cap_alibi
             * sweep config (shader skipped the tanh the reference applied). */
            unsigned flags = (c->causal ? 2u : 0u) | (c->softcap != 0.0f ? 4u : 0u);
            unsigned sink_mask_nhl = (c->sinks ? (1u << 24) : 0u)
                | (1u << (unsigned)floorf(log2f((float)c->H)));
            uint32_t spec_vals[16] = {
                256, c->Br, c->Bc, c->HSK, c->HSV,
                (c->NKV % c->Bc) ? 1u : 0u,        /* Clamp = !aligned        */
                c->Ds, c->Rs, c->sg,
                0, flags, 0,
                V->ktype, V->vtype, V->kblock, V->vblock
            };
            if (getenv("FA_DEBUG") && c->softcap != 0.0f)
                printf("  [dbg] %s/%s flags=%u spec10=%u softcap=%g\n",
                       c->name, V->name, flags, spec_vals[10], (double)c->softcap);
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

            VkPipelineShaderStageRequiredSubgroupSizeCreateInfo req =
                {VK_STRUCTURE_TYPE_PIPELINE_SHADER_STAGE_REQUIRED_SUBGROUP_SIZE_CREATE_INFO};
            VkPipeline pipe = VK_NULL_HANDLE;
            int forced = 0;
            if (have_ssc && !getenv("FA_NO_FORCE")) {
                req.requiredSubgroupSize = c->sg;
                ssci.pNext = &req;
                cpci.stage = ssci;
                r = vkCreateComputePipelines(dev, VK_NULL_HANDLE, 1, &cpci, NULL, &pipe);
                ssci.pNext = NULL;
                cpci.stage = ssci;
                if (r == VK_SUCCESS) forced = 1;
            }
            if (!forced)
                r = vkCreateComputePipelines(dev, VK_NULL_HANDLE, 1, &cpci, NULL, &pipe);
            if (r != VK_SUCCESS) {
                printf("%-9s %-13s %-6s %-11s pipeline creation failed: %d%s\n",
                       c->name, V->name, "FAIL", "-", (int)r,
                       forced ? " (forced-subgroup attempt; retrying unforced)" : "");
                if (forced) {
                    r = vkCreateComputePipelines(dev, VK_NULL_HANDLE, 1, &cpci, NULL, &pipe);
                    forced = 0;
                }
                if (r != VK_SUCCESS) {
                    nfail++;
                    vkDestroyShaderModule(dev, sm, NULL);
                    buf_destroy(dev,&bq); buf_destroy(dev,&bk); buf_destroy(dev,&bv);
                    buf_destroy(dev,&bm); buf_destroy(dev,&bs); buf_destroy(dev,&bo); buf_destroy(dev,&bmo);
                    continue;
                }
            }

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

            /* push constants (vk_flash_attn_push_constants,32 words) */
            uint32_t pc[32];
            memset(pc, 0, sizeof pc);
            pc[0] = c->NQ;  pc[1] = c->NKV;
            pc[2] = c->H;   pc[3] = c->NQ;  pc[4] = BATCH;
            pc[5] = c->H;   pc[6] = c->NKV; pc[7] = c->H; pc[8] = BATCH;
            pc[9] = c->H;   pc[10] = BATCH;
            pc[11] = c->NQ;                 /* nem1 = query rows             */
            pc[12] = c->H;                  /* nem2 = heads (mask dim2)      */
            pc[13] = BATCH;                 /* nem3                          */
            pc[14] = c->HSK;                /* nb01 = q_stride (elements)    */
            pc[15] = c->HSK * c->NQ * 4;
            pc[16] = c->HSK * c->NQ * c->H * 4;
            if (k_is_q8) {
                pc[17] = c->HSK / 32;
                pc[18] = (c->HSK / 32 * 34) * c->NKV;
                pc[19] = (c->HSK / 32 * 34) * c->NKV * c->H;
            } else {
                pc[17] = c->HSK;
                pc[18] = c->HSK * c->NKV * 2;
                pc[19] = c->HSK * c->NKV * 2 * c->H;
            }
            pc[20] = c->HSV;
            pc[21] = c->HSV * c->NKV * 2;
            pc[22] = c->HSV * c->NKV * 2 * c->H;
            /* ggml-vulkan.cpp:10262 — pc.scale is pre-divided by the
             * softcap: the shader computes cap*tanh(Sf) with no division,
             * so scale must arrive as scale/cap when softcap != 0. */
            { float f = (c->softcap != 0.0f) ? c->scale / c->softcap : c->scale;
              memcpy(&pc[23], &f, 4); }
            { float f = c->max_bias;  memcpy(&pc[24], &f, 4); }
            { float f = c->softcap;   memcpy(&pc[25], &f, 4); }
            pc[26] = sink_mask_nhl;
            { float f = 1.0f; memcpy(&pc[27], &f, 4); }   /* m0 (set below) */
            { float f = 1.0f; memcpy(&pc[28], &f, 4); }   /* m1 (set below) */
            if (c->max_bias > 0.0f) {
                unsigned nhl = 1u << (unsigned)floorf(log2f((float)c->H));
                float m0 = powf(2.0f, -(c->max_bias) / (float)nhl);
                float m1 = powf(2.0f, -(c->max_bias / 2.0f) / (float)nhl);
                memcpy(&pc[27], &m0, 4);
                memcpy(&pc[28], &m1, 4);
            }
            pc[29] = 1;                 /* gqa_ratio                        */
            pc[30] = c->NKV;            /* split_kv                         */
            pc[31] = 1;                 /* k_num                            */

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
            vkCmdDispatch(cmd, (c->NQ + c->Br - 1) / c->Br, c->H, BATCH);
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

            const float *out = (const float *)bo.map;
            float maxabs = 0.f;
            uint32_t nbad = 0, ninf = 0;
            uint32_t nelem = O_ELEMS(c);
            uint32_t shown = 0;
            for (uint32_t i = 0; i < nelem; i++) {
                float a = out[i], b = ref_O[i];
                if (!isfinite(a)) { ninf++; continue; }
                float e = fabsf(a - b);
                if (e > maxabs) maxabs = e;
                if (e > V->atol + V->rtol * fabsf(b)) {
                    nbad++;
                    if (shown < 5) {
                        printf("  [dbg] mismatch[%u] got=%.9g ref=%.9g (err %.3g)\n",
                               i, (double)a, (double)b, (double)e);
                        shown++;
                    }
                }
            }
            int passed = (nbad == 0 && ninf == 0);
            if (!passed) nfail++;
            printf("%-9s %-13s %-6s %-11.6g %u/%u mismatched, %u non-finite%s\n",
                   c->name, V->name, passed ? "PASS" : "FAIL", maxabs, nbad, nelem, ninf,
                   forced ? " (sg forced)" : "");

            vkDestroyPipeline(dev, pipe, NULL);
            vkDestroyShaderModule(dev, sm, NULL);
            vkFreeDescriptorSets(dev, dpool, 1, &dset);
            buf_destroy(dev,&bq); buf_destroy(dev,&bk); buf_destroy(dev,&bv);
            buf_destroy(dev,&bm); buf_destroy(dev,&bs); buf_destroy(dev,&bo); buf_destroy(dev,&bmo);
        }
        free(Q); free(Kf16); free(Vf16); free(Kq8); free(Mf16); free(sinks); free(ref_O);
    }

    printf("\nsummary: %d run, %d pass, %d fail, %d skipped (unsupported module extension)\n",
           nrun, nrun - nfail - nskip, nfail, nskip);
    return nfail ? 1 : 0;
}
