/* fa_spv_harness.c — dispatch the project's ggml flash-attention .spv files
 * directly on a Vulkan device and compare against a double-precision CPU
 * reference. Mirrors ggml-vulkan.cpp's `ggml_vk_flash_attn` conventions
 * (spec constants from get_fa_tuning_params_scalar/get_fa_pipeline_state,
 * push constants from vk_flash_attn_push_constants, descriptor bindings
 * {Q,K,V,M,S,O,MO} = {0..6}, dispatch = CEIL_DIV({neq1,neq2,neq3},{Br,1,1})).
 *
 * Usage: fa_spv_harness <file.spv> <f32|f16> <nvidia|intel|any>
 *   f32/f16 selects the K/V element type (FaTypeK/FaTypeV spec constants),
 *   matching the fa_scalar_fp32 vs fa_scalar_f16/mmq/dot2/cm2 build variants.
 */
#include <vulkan/vulkan.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <math.h>
#include <stdint.h>

/* VK_VALVE_shader_mixed_float_dot_product feature struct: absent from the
   system vulkan_core.h (1.3.275); same fallback ggml-vulkan.cpp carries. */
#ifndef VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_SHADER_MIXED_FLOAT_DOT_PRODUCT_FEATURES_VALVE
#define VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_SHADER_MIXED_FLOAT_DOT_PRODUCT_FEATURES_VALVE ((VkStructureType)1000673000)
typedef struct VkPhysicalDeviceShaderMixedFloatDotProductFeaturesVALVE {
    VkStructureType    sType;
    void*              pNext;
    VkBool32           shaderMixedFloatDotProductFloat16AccFloat32;
    VkBool32           shaderMixedFloatDotProductFloat16AccFloat16;
    VkBool32           shaderMixedFloatDotProductBFloat16Acc;
    VkBool32           shaderMixedFloatDotProductFloat8AccFloat32;
} VkPhysicalDeviceShaderMixedFloatDotProductFeaturesVALVE;
#endif

/* ---- shapes (fixed test configuration) ---- */
#define HSK   64          /* head size K  (nek0)                     */
#define HSV   64          /* head size V  (nev0)                     */
#define NTOK  1024        /* q rows N     (neq1)                     */
#define KVL   128         /* kv length    (nek1)                     */
#define NHEAD 8           /* heads        (neq2 = nek2 = nev2)        */
#define NBATCH 1          /* batch        (neq3 = nek3 = nev3)        */

#define Q_ELEMS  (HSK * NTOK * NHEAD * NBATCH)
#define K_ELEMS  (HSK * KVL  * NHEAD * NBATCH)
#define V_ELEMS  (HSV * KVL  * NHEAD * NBATCH)
#define O_ELEMS  (HSV * NTOK * NHEAD * NBATCH)

typedef struct {
    uint32_t N, KV;
    uint32_t ne1, ne2, ne3;
    uint32_t neq2, neq3, nek2, nek3, nev2, nev3;
    uint32_t nem1, nem2, nem3;
    uint32_t nb01, nb02, nb03;
    uint32_t nb11, nb12, nb13;
    uint32_t nb21, nb22, nb23;
    float scale, max_bias, logit_softcap;
    uint32_t mask_n_head_log2;
    float m0, m1;
    uint32_t gqa_ratio, split_kv, k_num;
} push_t;
_Static_assert(sizeof(push_t) == 128, "push constants must be128 bytes");

/* ---- f16 helpers (round-to-nearest-even; our data is f16-exact) ---- */
static uint16_t f32_to_f16(float f) {
    uint32_t x; memcpy(&x, &f, 4);
    uint32_t sign = (x >> 16) & 0x8000u;
    uint32_t biased = (x >> 23) & 0xFF;
    uint32_t mant = x & 0x7FFFFFu;
    if (biased == 0) return (uint16_t)sign;              /* zero/denorm ->0 (unused) */
    if (biased == 0xFF) return (uint16_t)(sign | 0x7C00u | (mant ?0x200u :0));
    int32_t exp = (int32_t)biased - 127 + 15;
    if (exp >= 31) return (uint16_t)(sign | 0x7C00u);    /* overflow -> inf */
    if (exp <= 0) return (uint16_t)sign;                 /* underflow ->0 (unused) */
    uint32_t half_m = mant >> 13;
    uint32_t round_bit = (mant >> 12) & 1u;
    uint32_t sticky = mant &0xFFFu;
    if (round_bit && (sticky || (half_m & 1u))) half_m++;
    if (half_m >= 0x400u) { half_m =0; exp++; if (exp >=31) return (uint16_t)(sign |0x7C00u); }
    return (uint16_t)(sign | ((uint32_t)exp << 10) | (half_m &0x3FFu));
}
static float f16_to_f32(uint16_t h) {
    uint32_t sign = ((uint32_t)(h &0x8000u)) << 16;
    uint32_t exp = (h >> 10) &0x1Fu;
    uint32_t mant = h &0x3FFu;
    uint32_t out;
    if (exp ==0) out = sign;                              /* zero (no denorms in data) */
    else if (exp ==31) out = sign |0x7F800000u | (mant <<13);
    else out = sign | ((exp +112u) <<23) | (mant <<13);
    float f; memcpy(&f, &out,4); return f;
}

static uint32_t lcg_state =0xC0FFEE11u;
static uint32_t lcg(void) { lcg_state = lcg_state *1664525u +1013904223u; return lcg_state; }
/* values in [-2,2] step1/16 — exactly representable in f16 */
static float gen_val(void) { return (float)((int)((lcg() >>16) %65u) -32) /16.0f; }

static const char *vk_err(VkResult r) {
    switch (r) {
    case VK_SUCCESS: return "VK_SUCCESS";
    case VK_ERROR_OUT_OF_HOST_MEMORY: return "VK_ERROR_OUT_OF_HOST_MEMORY";
    case VK_ERROR_OUT_OF_DEVICE_MEMORY: return "VK_ERROR_OUT_OF_DEVICE_MEMORY";
    case VK_ERROR_INITIALIZATION_FAILED: return "VK_ERROR_INITIALIZATION_FAILED";
    case VK_ERROR_DEVICE_LOST: return "VK_ERROR_DEVICE_LOST";
    case VK_ERROR_EXTENSION_NOT_PRESENT: return "VK_ERROR_EXTENSION_NOT_PRESENT";
    case VK_ERROR_FEATURE_NOT_PRESENT: return "VK_ERROR_FEATURE_NOT_PRESENT";
    case VK_ERROR_INCOMPATIBLE_DRIVER: return "VK_ERROR_INCOMPATIBLE_DRIVER";
    case VK_ERROR_FORMAT_NOT_SUPPORTED: return "VK_ERROR_FORMAT_NOT_SUPPORTED";
    case VK_ERROR_TOO_MANY_OBJECTS: return "VK_ERROR_TOO_MANY_OBJECTS";
    default: return "VkResult(other)";
    }
}

#define CHECK(expr) do { VkResult _r = (expr); if (_r != VK_SUCCESS) { \
    fprintf(stderr, "FATAL %s:%d: %s -> %s\n", __FILE__, __LINE__, #expr, vk_err(_r)); \
    exit(1);} } while (0)

int main(int argc, char **argv) {
    if (argc !=4) { fprintf(stderr, "usage: %s <file.spv> <f32|f16|q8_0> <nvidia|intel|any>\n", argv[0]); return 2; }
    setvbuf(stdout, NULL, _IONBF,0);
    const char *spv_path = argv[1];
    const char *kvmode = argv[2];
    const int kv_f16 = strcmp(kvmode, "f16") ==0;
    const int kv_q8  = strcmp(kvmode, "q8_0") ==0;
    const int kv_f32 = strcmp(kvmode, "f32") ==0;
    const char *dev_req = argv[3];
    if (!kv_f16 && !kv_q8 && !kv_f32) { fprintf(stderr, "bad mode\n"); return 2; }

    /* ---- read .spv ---- */
    FILE *fp = fopen(spv_path, "rb");
    if (!fp) { fprintf(stderr, "cannot open %s\n", spv_path); return 2; }
    fseek(fp,0, SEEK_END); long fsz = ftell(fp); fseek(fp,0, SEEK_SET);
    if (fsz <20 || fsz %4) { fprintf(stderr, "bad .spv size %ld\n", fsz); return 2; }
    uint32_t *code = malloc((size_t)fsz);
    if (fread(code,1,(size_t)fsz, fp) != (size_t)fsz) { fprintf(stderr, "short read\n"); return 2; }
    fclose(fp);
    size_t code_words = (size_t)fsz /4;
    if (code[0] !=0x07230203u) { fprintf(stderr, "bad SPIR-V magic\n"); return 2; }

    /* ---- instance ---- */
    VkApplicationInfo app = {
        .sType = VK_STRUCTURE_TYPE_APPLICATION_INFO,
        .pApplicationName = "fa_spv_harness", .applicationVersion =1,
        .pEngineName = "fa_spv_harness", .engineVersion =1,
        .apiVersion = VK_API_VERSION_1_3};
    VkInstanceCreateInfo ici = {
        .sType = VK_STRUCTURE_TYPE_INSTANCE_CREATE_INFO,
        .pApplicationInfo = &app};
    VkInstance inst; CHECK(vkCreateInstance(&ici, NULL, &inst));

    /* ---- pick device by vendor ---- */
    uint32_t ndev =0; vkEnumeratePhysicalDevices(inst, &ndev, NULL);
    if (!ndev) { fprintf(stderr, "no Vulkan devices\n"); return 2; }
    VkPhysicalDevice *devs = calloc(ndev, sizeof(*devs));
    vkEnumeratePhysicalDevices(inst, &ndev, devs);
    uint32_t want_vendor = strcmp(dev_req,"nvidia")==0 ?0x10DEu
                         : strcmp(dev_req,"intel")==0 ?0x8086u :0u;
    VkPhysicalDevice pd = VK_NULL_HANDLE;
    for (uint32_t i =0; i < ndev; i++) {
        VkPhysicalDeviceProperties p; vkGetPhysicalDeviceProperties(devs[i], &p);
        if (want_vendor ==0u || p.vendorID == want_vendor) { pd = devs[i]; break; }
    }
    if (!pd) { fprintf(stderr, "no device with vendor0x%04x\n", want_vendor); return 2; }
    VkPhysicalDeviceProperties props; vkGetPhysicalDeviceProperties(pd, &props);
    printf("mode: %s\n", kvmode);
    printf("device: %s (vendor0x%04x device0x%04x api%d.%d.%d)\n",
           props.deviceName, props.vendorID, props.deviceID,
           VK_API_VERSION_MAJOR(props.apiVersion),
           VK_API_VERSION_MINOR(props.apiVersion),
           VK_API_VERSION_PATCH(props.apiVersion));
    uint32_t next = props.driverVersion;
    printf("driverVersion:0x%08x (%u.%u.%u)\n", next,
           (next >>22)&0x3FF, (next >>12)&0x3FF, next &0xFFF);

    /* ---- queues: one compute family ---- */
    uint32_t nqf =0; vkGetPhysicalDeviceQueueFamilyProperties(pd, &nqf, NULL);
    VkQueueFamilyProperties *qf = calloc(nqf, sizeof(*qf));
    vkGetPhysicalDeviceQueueFamilyProperties(pd, &nqf, qf);
    uint32_t qfam = UINT32_MAX;
    for (uint32_t i =0; i < nqf; i++)
        if (qf[i].queueFlags & VK_QUEUE_COMPUTE_BIT) { qfam = i; break; }
    if (qfam == UINT32_MAX) { fprintf(stderr, "no compute queue\n"); return 2; }

    /* ---- device extensions (recorded; enabling left to feature structs) ---- */
    uint32_t nde =0; vkEnumerateDeviceExtensionProperties(pd, NULL, &nde, NULL);
    VkExtensionProperties *de = calloc(nde, sizeof(*de));
    vkEnumerateDeviceExtensionProperties(pd, NULL, &nde, de);
    int has_int_dot =0, has_cm =0, has_cm2_nv =0, has_tensor_addr =0, has_subsize =0;
    int has_valve_dot =0;
    for (uint32_t i =0; i < nde; i++) {
        if (!strcmp(de[i].extensionName, VK_KHR_SHADER_INTEGER_DOT_PRODUCT_EXTENSION_NAME)) has_int_dot =1;
        if (!strcmp(de[i].extensionName, VK_KHR_COOPERATIVE_MATRIX_EXTENSION_NAME)) has_cm =1;
        if (!strcmp(de[i].extensionName, "VK_NV_cooperative_matrix2")) has_cm2_nv =1;
        if (!strcmp(de[i].extensionName, "VK_NV_tensor_addressing")) has_tensor_addr =1;
        if (!strcmp(de[i].extensionName, VK_EXT_SUBGROUP_SIZE_CONTROL_EXTENSION_NAME)) has_subsize =1;
        if (!strcmp(de[i].extensionName, "VK_VALVE_shader_mixed_float_dot_product")) has_valve_dot =1;
    }
    /* device extensions to enable (only those present) */
    const char *want_ext[8]; uint32_t n_want =0;
    if (has_int_dot)     want_ext[n_want++] = VK_KHR_SHADER_INTEGER_DOT_PRODUCT_EXTENSION_NAME;
    if (has_cm)          want_ext[n_want++] = VK_KHR_COOPERATIVE_MATRIX_EXTENSION_NAME;
    if (has_cm2_nv)      want_ext[n_want++] = "VK_NV_cooperative_matrix2";
    if (has_tensor_addr) want_ext[n_want++] = "VK_NV_tensor_addressing";
    if (has_subsize)     want_ext[n_want++] = VK_EXT_SUBGROUP_SIZE_CONTROL_EXTENSION_NAME;
    if (has_valve_dot)   want_ext[n_want++] = "VK_VALVE_shader_mixed_float_dot_product";
    printf("ext: integer_dot_product=%d KHR_cooperative_matrix=%d NV_coopmat2=%d "
           "NV_tensor_addressing=%d subgroup_size_control=%d VALVE_mixed_float_dot=%d\n",
           has_int_dot, has_cm, has_cm2_nv, has_tensor_addr, has_subsize, has_valve_dot);

    /* ---- features: query then enable what's supported ---- */
    VkPhysicalDeviceVulkan11Features f11 = {VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_VULKAN_1_1_FEATURES};
    VkPhysicalDeviceVulkan12Features f12 = {VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_VULKAN_1_2_FEATURES};
    VkPhysicalDeviceShaderIntegerDotProductFeatures fid =
        {VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_SHADER_INTEGER_DOT_PRODUCT_FEATURES};
    VkPhysicalDeviceShaderMixedFloatDotProductFeaturesVALVE fvd;
    memset(&fvd,0, sizeof(fvd));
    fvd.sType = VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_SHADER_MIXED_FLOAT_DOT_PRODUCT_FEATURES_VALVE;
    VkPhysicalDeviceFeatures2 q2 = {VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_FEATURES_2};
    q2.pNext = &f12; f12.pNext = &f11; f11.pNext = &fid;
    if (has_valve_dot) fid.pNext = &fvd;
    vkGetPhysicalDeviceFeatures2(pd, &q2);

    VkPhysicalDeviceVulkan12Features e12 = {VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_VULKAN_1_2_FEATURES};
    VkPhysicalDeviceVulkan11Features e11 = {VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_VULKAN_1_1_FEATURES};
    VkPhysicalDeviceShaderIntegerDotProductFeatures eid =
        {VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_SHADER_INTEGER_DOT_PRODUCT_FEATURES};
    VkPhysicalDeviceShaderMixedFloatDotProductFeaturesVALVE evd;
    memset(&evd,0, sizeof(evd));
    evd.sType = VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_SHADER_MIXED_FLOAT_DOT_PRODUCT_FEATURES_VALVE;
    e12.shaderFloat16 = f12.shaderFloat16;
    e12.shaderSubgroupExtendedTypes = f12.shaderSubgroupExtendedTypes;
    eid.shaderIntegerDotProduct = fid.shaderIntegerDotProduct;
    if (has_valve_dot) {
        evd.shaderMixedFloatDotProductFloat16AccFloat32 = fvd.shaderMixedFloatDotProductFloat16AccFloat32;
        evd.shaderMixedFloatDotProductFloat16AccFloat16 = fvd.shaderMixedFloatDotProductFloat16AccFloat16;
        evd.shaderMixedFloatDotProductBFloat16Acc = fvd.shaderMixedFloatDotProductBFloat16Acc;
        evd.shaderMixedFloatDotProductFloat8AccFloat32 = fvd.shaderMixedFloatDotProductFloat8AccFloat32;
        printf("VALVE mixed-dot feature f16accf32=%d\n", fvd.shaderMixedFloatDotProductFloat16AccFloat32);
    }
    e11.storageBuffer16BitAccess = f11.storageBuffer16BitAccess;
    e11.uniformAndStorageBuffer16BitAccess = f11.uniformAndStorageBuffer16BitAccess;
    printf("features: storageBuffer16BitAccess=%d shaderFloat16=%d "
           "subgroupExtendedTypes=%d integerDotProduct=%d\n",
           e11.storageBuffer16BitAccess, e12.shaderFloat16,
           e12.shaderSubgroupExtendedTypes, eid.shaderIntegerDotProduct);

    float prio =1.0f;
    VkDeviceQueueCreateInfo qci = {
        .sType = VK_STRUCTURE_TYPE_DEVICE_QUEUE_CREATE_INFO,
        .queueFamilyIndex = qfam, .queueCount =1, .pQueuePriorities = &prio};
    VkPhysicalDeviceFeatures2 ef2 = {VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_FEATURES_2};
    ef2.pNext = &e12; e12.pNext = &e11; e11.pNext = &eid;
    if (has_valve_dot) eid.pNext = &evd;
    VkDeviceCreateInfo dci = {
        .sType = VK_STRUCTURE_TYPE_DEVICE_CREATE_INFO,
        .queueCreateInfoCount =1, .pQueueCreateInfos = &qci,
        .enabledExtensionCount = n_want, .ppEnabledExtensionNames = want_ext,
        .pNext = &ef2};
    VkDevice dev; CHECK(vkCreateDevice(pd, &dci, NULL, &dev));
    VkQueue queue; vkGetDeviceQueue(dev, qfam,0, &queue);

    /* ---- subgroup size (for spec constants) ---- */
    VkPhysicalDeviceSubgroupProperties sgp = {VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_SUBGROUP_PROPERTIES};
    VkPhysicalDeviceProperties2 p2 = {VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_PROPERTIES_2, &sgp};
    vkGetPhysicalDeviceProperties2(pd, &p2);
    uint32_t sg = sgp.subgroupSize;
    printf("subgroup: subgroupSize=%u\n", sgp.subgroupSize);

    /* ---- ggml tuning mirror (get_fa_tuning_params_scalar) ---- */
    const int is_intel = props.vendorID ==0x8086u;
    const int is_nvidia = props.vendorID ==0x10DEu;
    const uint32_t D = HSK | HSV;
    const uint32_t D_lsb = D ^ (D & (D -1));               /* lowest set bit */
    const uint32_t n_rows = NTOK;
    /* tuning subgroup_size (drives workgroup size / d_split) vs the SubGroupSize
       spec constant: ggml disables subgroup ops on Intel (spec=0, the shader's
       shmem-reduction path) while still sizing the workgroup from32 */
    const uint32_t tune_sg = is_intel ?32 : sg;
    const uint32_t subg_spec = is_intel ?0 : sg;
    const uint32_t wg_size = (tune_sg >32 && (n_rows <4 || HSK <128)) ? tune_sg*2 : tune_sg*4;
    /* row_split: (n_rows<4 || hsk<=64)?1:4 (AMD non-GCN overrides omitted) */
    const uint32_t row_split = (n_rows <4 || HSK <=64) ?1 :4;
    const int reduce_block_rows = (D &8) || (KVL <1024) || is_intel;
    uint32_t Br;
    if (n_rows ==1) Br =1;
    else if (row_split ==1) Br = (n_rows ==2) ?2 : ((n_rows <=4 || reduce_block_rows) ?4 :8);
    else Br = (n_rows <=4) ?4 : ((n_rows <=8 || reduce_block_rows) ?8 :16);
    const uint32_t Bc = (D &8) ?64 :32;
    const uint32_t t8 = tune_sg <8 ? tune_sg :8;
    const uint32_t d_split = t8 < (D_lsb/4) ? t8 : (D_lsb/4);
    const uint32_t shmem_staging = (is_nvidia && HSK <256 && HSV <256) ?1 :0;

    /* aligned? (mirror ggml_vk_flash_attn) */
    const uint32_t q_stride = HSK;                          /* nbq1/4 (f32 q) */
    /* row stride in bytes per K/V row (dim0), per element type */
    const uint32_t k_rowbytes = kv_q8 ? (HSK/32*34) : HSK * (kv_f16 ?2 :4);
    const uint32_t v_rowbytes = kv_q8 ? (HSV/32*34) : HSV * (kv_f16 ?2 :4);
    /* host k_stride = nbk1/type_size (and /=4 more for f32), as ggml computes */
    const uint32_t k_stride_raw = kv_q8 ? HSK/32 : (kv_f16 ? HSK : HSK/4);
    const uint32_t v_stride_raw = kv_q8 ? HSV/32 : (kv_f16 ? HSV : HSV/4);
    const uint32_t align = Bc;
    const int aligned = (KVL % align ==0) && (q_stride %8 ==0) &&
                        (k_stride_raw %8 ==0) && (v_stride_raw %8 ==0);
    const uint32_t Clamp = aligned ?0 :1;

    uint32_t spec[16] = {
        wg_size, Br, Bc, HSK, HSV, Clamp, d_split, row_split,
        subg_spec, shmem_staging,0 /*Flags*/,0 /*LIMIT_OCCUPANCY_SHMEM*/,
        kv_q8 ?8 : kv_f16 ?1 :0,                          /* FaTypeK (ggml_type) */
        kv_q8 ?8 : kv_f16 ?1 :0,                          /* FaTypeV */
        kv_q8 ?34 : kv_f16 ?2 :16,                        /* FaBlockBytesK */
        kv_q8 ?34 : kv_f16 ?2 :16,                        /* FaBlockBytesV */
    };
    printf("spec: WorkGroupSize=%u Br=%u Bc=%u HSK=%u HSV=%u Clamp=%u D_split=%u "
           "row_split=%u SubGroupSize=%u SHMEM_STAGING=%u Flags=0 LIMIT=0 "
           "FaTypeK=%u FaTypeV=%u FaBlockBytesK=%u FaBlockBytesV=%u\n",
           spec[0], spec[1], spec[2], spec[3], spec[4], spec[5], spec[6], spec[7],
           spec[8], spec[9], spec[12], spec[13], spec[14], spec[15]);

    /* ---- push constants (vk_flash_attn_push_constants mirror) ---- */
    push_t pc;
    memset(&pc,0, sizeof(pc));
    pc.N = NTOK; pc.KV = KVL;
    /* dst = [HSV, n_head, N, batch]: O's coords1,2 are swapped vs Q's
       (ggml-vulkan: GGML_ASSERT(ne2 == N); flash_attn.comp: "O and Q have
       swapped coord 1,2") -> ne1 = n_head, ne2 = tokens */
    pc.ne1 = NHEAD; pc.ne2 = NTOK; pc.ne3 = NBATCH;
    pc.neq2 = NHEAD; pc.neq3 = NBATCH;
    pc.nek2 = NHEAD; pc.nek3 = NBATCH;
    pc.nev2 = NHEAD; pc.nev3 = NBATCH;
    pc.nem1 =0; pc.nem2 =0; pc.nem3 =0;                    /* no mask */
    pc.nb01 = q_stride;
    pc.nb02 = HSK * NTOK *4;                               /* bytes (q dim2 stride) */
    pc.nb03 = HSK * NTOK * NHEAD *4;
    pc.nb11 = k_stride_raw;
    pc.nb12 = k_rowbytes * KVL;
    pc.nb13 = k_rowbytes * KVL * NHEAD;
    pc.nb21 = v_stride_raw;
    pc.nb22 = v_rowbytes * KVL;
    pc.nb23 = v_rowbytes * KVL * NHEAD;
    pc.scale =1.0f; pc.max_bias =0.0f; pc.logit_softcap =0.0f;
    pc.mask_n_head_log2 =1u << (uint32_t)floorf(log2f((float)NHEAD)); /* sinks bit=0 */
    pc.m0 =1.0f; pc.m1 =1.0f;                              /* max_bias=0 */
    pc.gqa_ratio =1; pc.split_kv = KVL; pc.k_num =1;       /* split_k=1 (forced by shapes) */
    printf("push: N=%u KV=%u nb01=%u nb02=%u nb03=%u nb11=%u nb12=%u nb13=%u "
           "nb21=%u nb22=%u nb23=%u scale=%g mask_n_head_log2=%u split_k=%u\n",
           pc.N, pc.KV, pc.nb01, pc.nb02, pc.nb03, pc.nb11, pc.nb12, pc.nb13,
           pc.nb21, pc.nb22, pc.nb23, pc.scale, pc.mask_n_head_log2, pc.k_num);

    /* split_k guard: ggml would enable split-k if Tr*heads*batch <2*cores —
       with Tr=ceil(N/Br)=256 and8 heads the product is2048, so split_k=1
       on any device; assert it here. */
    uint32_t Tr = (NTOK + Br -1) / Br;
    uint32_t total_wg = Tr * NHEAD * NBATCH;
    printf("split_k guard: Tr=%u total_wg=%u (must be >=2*shader_cores; split_k forced1)\n",
           Tr, total_wg);
    if (pc.k_num !=1) { fprintf(stderr, "unexpected split_k\n"); return 2; }

    /* ---- data ---- */
    float *h_q = malloc(Q_ELEMS *4);
    float *h_o_ref = malloc(O_ELEMS *4);
    float *h_o_gpu = malloc(O_ELEMS *4);
    float *kref = malloc(K_ELEMS *4);   /* the values the shader actually sees */
    float *vref = malloc(V_ELEMS *4);   /* (f16-rounded / dequantized)          */
    size_t k_bytes = kv_q8 ? (size_t)(K_ELEMS/32*34) : (size_t)K_ELEMS * (kv_f16 ?2 :4);
    size_t v_bytes = kv_q8 ? (size_t)(V_ELEMS/32*34) : (size_t)V_ELEMS * (kv_f16 ?2 :4);
    void *h_k = malloc(k_bytes);
    void *h_v = malloc(v_bytes);
    uint16_t *k16 = (uint16_t *)h_k; uint16_t *v16 = (uint16_t *)h_v;
    float *k32 = (float *)h_k; float *v32 = (float *)h_v;
    float *ktmp = malloc(K_ELEMS *4); float *vtmp = malloc(V_ELEMS *4);
    for (int i =0; i < Q_ELEMS; i++) h_q[i] = gen_val();
    for (int i =0; i < K_ELEMS; i++) ktmp[i] = gen_val();
    for (int i =0; i < V_ELEMS; i++) vtmp[i] = gen_val();
    if (kv_q8) {
        /* ggml Q8_0 blocks: {f16 d; int8 qs[32]} over consecutive dim0 elems */
        uint8_t *kp = (uint8_t *)h_k, *vp = (uint8_t *)h_v;
        for (size_t blk =0; blk < (size_t)K_ELEMS/32; blk++) {
            float amax =0.0f;
            for (int j =0; j <32; j++) { float a = fabsf(ktmp[blk*32+j]); if (a > amax) amax = a; }
            float df = amax /127.0f; if (df ==0.0f) df =1.0f;
            uint16_t d16 = f32_to_f16(df); float du = f16_to_f32(d16);
            kp[blk*34+0] = (uint8_t)(d16 &0xFF); kp[blk*34+1] = (uint8_t)(d16 >>8);
            for (int j =0; j <32; j++) {
                float qf = nearbyintf(ktmp[blk*32+j] / du);
                if (qf >127.0f) qf =127.0f; if (qf < -127.0f) qf = -127.0f;
                int8_t q = (int8_t)qf;
                kp[blk*34+2+j] = (uint8_t)q;
                kref[blk*32+j] = du * (float)q;
            }
        }
        for (size_t blk =0; blk < (size_t)V_ELEMS/32; blk++) {
            float amax =0.0f;
            for (int j =0; j <32; j++) { float a = fabsf(vtmp[blk*32+j]); if (a > amax) amax = a; }
            float df = amax /127.0f; if (df ==0.0f) df =1.0f;
            uint16_t d16 = f32_to_f16(df); float du = f16_to_f32(d16);
            vp[blk*34+0] = (uint8_t)(d16 &0xFF); vp[blk*34+1] = (uint8_t)(d16 >>8);
            for (int j =0; j <32; j++) {
                float qf = nearbyintf(vtmp[blk*32+j] / du);
                if (qf >127.0f) qf =127.0f; if (qf < -127.0f) qf = -127.0f;
                int8_t q = (int8_t)qf;
                vp[blk*34+2+j] = (uint8_t)q;
                vref[blk*32+j] = du * (float)q;
            }
        }
        printf("q8_0: packed K=%zu bytes V=%zu bytes (34B blocks)\n", k_bytes, v_bytes);
    } else if (kv_f16) {
        for (int i =0; i < K_ELEMS; i++) { k16[i] = f32_to_f16(ktmp[i]); kref[i] = f16_to_f32(k16[i]); }
        for (int i =0; i < V_ELEMS; i++) { v16[i] = f32_to_f16(vtmp[i]); vref[i] = f16_to_f32(v16[i]); }
    } else {
        memcpy(h_k, ktmp, K_ELEMS*4); memcpy(h_v, vtmp, V_ELEMS*4);
        memcpy(kref, ktmp, K_ELEMS*4); memcpy(vref, vtmp, V_ELEMS*4);
    }
    free(ktmp); free(vtmp);
    /* Q seen by the shader: raw for scalar modes (our Q is f16-exact anyway);
       for the mmq path the shader quantizes Q to int8 per32-element block —
       replicate that exactly so the reference matches bit-for-bit intent. */
    float *qdeq = malloc(Q_ELEMS *4);
    if (kv_q8) {
        for (int head =0; head < NHEAD; head++)
        for (int n =0; n < NTOK; n++) {
            size_t base = (size_t)HSK * ((size_t)n + (size_t)NTOK * (size_t)head);
            float *row = h_q + base;
            for (uint32_t seg =0; seg < HSK/32; seg++) {
                float amax =0.0f;
                for (int j =0; j <32; j++) {
                    float v = f16_to_f32(f32_to_f16(row[seg*32+j]));
                    float a = fabsf(v); if (a > amax) amax = a;
                }
                uint16_t amax16 = f32_to_f16(amax);
                uint16_t qd16 = (amax16 ==0) ?0 : f32_to_f16(f16_to_f32(amax16) /127.0f);
                uint16_t qdinv16 = (qd16 ==0) ?0 : f32_to_f16(1.0f / f16_to_f32(qd16));
                for (int j =0; j <32; j++) {
                    float v16 = f16_to_f32(f32_to_f16(row[seg*32+j]));
                    float prod = f16_to_f32(f32_to_f16(v16 * f16_to_f32(qdinv16)));
                    float rf = nearbyintf(prod);          /* GLSL round(): nearest even */
                    if (rf >127.0f) rf =127.0f; if (rf < -127.0f) rf = -127.0f;
                    qdeq[base + seg*32 + j] = f16_to_f32(qd16) * rf;
                }
            }
        }
        printf("q8_0: replicated shader Q-quantization (qd f16, round-even)\n");
    } else {
        memcpy(qdeq, h_q, Q_ELEMS*4);
    }

    /* ---- CPU reference: double-precision FA, no mask, scale on scores ---- */
    double *score = malloc(KVL * sizeof(double));
    for (int b =0; b < NBATCH; b++)
    for (int head =0; head < NHEAD; head++)
    for (int n =0; n < NTOK; n++) {
        double m = -1e300, l =0.0, acc[HSV];
        for (int d =0; d < HSV; d++) acc[d] =0.0;
        for (int kv =0; kv < KVL; kv++) {
            double s =0.0;
            for (int h =0; h < HSK; h++) {
                double qq = qdeq[h + HSK*((size_t)n + (size_t)NTOK*((size_t)head + (size_t)NHEAD*b))];
                double kk = kref[h + HSK*((size_t)kv + (size_t)KVL*((size_t)head + (size_t)NHEAD*b))];
                s += qq * kk;
            }
            s *= pc.scale;
            score[kv] = s;
            if (s > m) m = s;
        }
        for (int kv =0; kv < KVL; kv++) {
            double p = exp(score[kv] - m);
            l += p;
            for (int d =0; d < HSV; d++) {
                double vv = vref[d + HSV*((size_t)kv + (size_t)KVL*((size_t)head + (size_t)NHEAD*b))];
                acc[d] += p * vv;
            }
        }
        for (int d =0; d < HSV; d++)
            h_o_ref[d + HSV*((size_t)head + (size_t)NHEAD*((size_t)n + (size_t)NTOK*b))] = (float)(acc[d] / l);
    }
    free(score);

    /* ---- buffers ---- */
    typedef struct { VkBuffer buf; VkDeviceMemory mem; void *map; size_t size; } buf_t;
    uint32_t mem_type = UINT32_MAX;
    VkPhysicalDeviceMemoryProperties mp; vkGetPhysicalDeviceMemoryProperties(pd, &mp);
    for (uint32_t i =0; i < mp.memoryTypeCount; i++)
        if ((mp.memoryTypes[i].propertyFlags &
             (VK_MEMORY_PROPERTY_HOST_VISIBLE_BIT | VK_MEMORY_PROPERTY_HOST_COHERENT_BIT)) ==
            (VK_MEMORY_PROPERTY_HOST_VISIBLE_BIT | VK_MEMORY_PROPERTY_HOST_COHERENT_BIT) &&
            (mp.memoryTypes[i].propertyFlags &0) ==0) { mem_type = i; break; }
    if (mem_type == UINT32_MAX) { fprintf(stderr, "no host-visible coherent memory\n"); return 2; }

    buf_t b_q, b_k, b_v, b_o;
    buf_t bufs[4] = {0};
    const char *bnames[4] = {"Q","K","V","O"};
    size_t bsizes[4] = {Q_ELEMS*4, k_bytes, v_bytes, O_ELEMS*4};
    for (int i =0; i <4; i++) {
        VkBufferCreateInfo bci = {VK_STRUCTURE_TYPE_BUFFER_CREATE_INFO, NULL,0,
            bsizes[i], VK_BUFFER_USAGE_STORAGE_BUFFER_BIT, VK_SHARING_MODE_EXCLUSIVE,0,NULL};
        CHECK(vkCreateBuffer(dev, &bci, NULL, &bufs[i].buf));
        VkMemoryRequirements mr; vkGetBufferMemoryRequirements(dev, bufs[i].buf, &mr);
        VkMemoryAllocateInfo mai = {VK_STRUCTURE_TYPE_MEMORY_ALLOCATE_INFO, NULL, mr.size, mem_type};
        CHECK(vkAllocateMemory(dev, &mai, NULL, &bufs[i].mem));
        CHECK(vkBindBufferMemory(dev, bufs[i].buf, bufs[i].mem,0));
        CHECK(vkMapMemory(dev, bufs[i].mem,0, VK_WHOLE_SIZE,0, &bufs[i].map));
        bufs[i].size = bsizes[i];
    }
    memcpy(bufs[0].map, h_q, Q_ELEMS*4);
    memcpy(bufs[1].map, h_k, k_bytes);
    memcpy(bufs[2].map, h_v, v_bytes);
    memset(bufs[3].map,0, O_ELEMS*4);

    /* ---- descriptor set layout:7 storage buffers (bindings0..6) ---- */
    VkDescriptorSetLayoutBinding b[7];
    for (uint32_t i =0; i <7; i++) {
        b[i] = (VkDescriptorSetLayoutBinding){ i, VK_DESCRIPTOR_TYPE_STORAGE_BUFFER,1,
            VK_SHADER_STAGE_COMPUTE_BIT, NULL};
    }
    VkDescriptorSetLayoutCreateInfo dsli = {VK_STRUCTURE_TYPE_DESCRIPTOR_SET_LAYOUT_CREATE_INFO,
        NULL,0,7,b};
    VkDescriptorSetLayout dsl; CHECK(vkCreateDescriptorSetLayout(dev, &dsli, NULL, &dsl));

    VkPushConstantRange pcr = {VK_SHADER_STAGE_COMPUTE_BIT,0,128};
    VkPipelineLayoutCreateInfo plci = {
        .sType = VK_STRUCTURE_TYPE_PIPELINE_LAYOUT_CREATE_INFO,
        .setLayoutCount =1, .pSetLayouts = &dsl,
        .pushConstantRangeCount =1, .pPushConstantRanges = &pcr};
    VkPipelineLayout pl; CHECK(vkCreatePipelineLayout(dev, &plci, NULL, &pl));

    /* ---- shader module + specialization (16×u32, constantID=offset=index) ---- */
    VkShaderModuleCreateInfo smci = {VK_STRUCTURE_TYPE_SHADER_MODULE_CREATE_INFO,
        NULL,0, (size_t)fsz, code};
    fprintf(stderr, "STEP: vkCreateShaderModule\n");
    VkShaderModule sm; CHECK(vkCreateShaderModule(dev, &smci, NULL, &sm));
    fprintf(stderr, "STEP: vkCreateComputePipelines\n");
    VkSpecializationMapEntry map[16];
    for (uint32_t i =0; i <16; i++) { map[i].constantID = i; map[i].offset = i*4; map[i].size =4; }
    VkSpecializationInfo spi = {
        .mapEntryCount =16, .pMapEntries = map,
        .dataSize = sizeof(spec), .pData = spec};
    VkPipelineShaderStageCreateInfo ssci = {
        .sType = VK_STRUCTURE_TYPE_PIPELINE_SHADER_STAGE_CREATE_INFO,
        .stage = VK_SHADER_STAGE_COMPUTE_BIT,
        .module = sm, .pName = "main", .pSpecializationInfo = &spi};
    VkComputePipelineCreateInfo cpci = {
        .sType = VK_STRUCTURE_TYPE_COMPUTE_PIPELINE_CREATE_INFO,
        .stage = ssci, .layout = pl};
    VkPipeline pipeline; VkResult pr = vkCreateComputePipelines(dev, VK_NULL_HANDLE,1,&cpci,NULL,&pipeline);
    fprintf(stderr, "STEP: pipeline result=%s\n", vk_err(pr));
    if (pr != VK_SUCCESS) {
        fprintf(stderr, "PIPELINE-CREATE-FAILED: %s (spec/workgroup/subgroup mismatch "
                "or unsupported SPIR-V capability/extension for this driver)\n", vk_err(pr));
        return 3;
    }

    /* ---- descriptor set: {Q,K,V,Q,Q,O,Q} ---- */
    VkDescriptorPoolSize dps = {VK_DESCRIPTOR_TYPE_STORAGE_BUFFER,7};  /* one set ×7 bindings */
    VkDescriptorPoolCreateInfo dpci = {VK_STRUCTURE_TYPE_DESCRIPTOR_POOL_CREATE_INFO,
        NULL,0,1,1,&dps};  /* maxSets=1, one pool size */
    VkDescriptorPool dpool; CHECK(vkCreateDescriptorPool(dev, &dpci, NULL, &dpool));
    VkDescriptorSetAllocateInfo dsai = {VK_STRUCTURE_TYPE_DESCRIPTOR_SET_ALLOCATE_INFO,
        NULL,dpool,1,&dsl};
    VkDescriptorSet dset; CHECK(vkAllocateDescriptorSets(dev, &dsai, &dset));
    VkDescriptorBufferInfo dbi[7];
    VkWriteDescriptorSet wds = {VK_STRUCTURE_TYPE_WRITE_DESCRIPTOR_SET, NULL, dset,0,0,7,
        VK_DESCRIPTOR_TYPE_STORAGE_BUFFER, NULL, NULL,NULL};
    /* bindings:0 Q,1 K,2 V,3 M(dummy Q),4 S(dummy Q),5 O,6 MO(dummy Q) */
    VkBuffer bind_map[7] = {bufs[0].buf, bufs[1].buf, bufs[2].buf,
                            bufs[0].buf, bufs[0].buf, bufs[3].buf, bufs[0].buf};
    for (int i =0; i <7; i++) {
        dbi[i].buffer = bind_map[i]; dbi[i].offset =0; dbi[i].range = VK_WHOLE_SIZE;
    }
    wds.pBufferInfo = dbi;
    vkUpdateDescriptorSets(dev,1,&wds,0,NULL);

    /* ---- record + submit: dispatch CEIL_DIV({N,heads,batch},{Br,1,1}) ---- */
    uint32_t dx = (NTOK + Br -1)/Br, dy = NHEAD, dz = NBATCH;
    printf("dispatch: vkCmdDispatch(%u,%u,%u) push=%zu bytes\n", dx,dy,dz, sizeof(pc));

    VkCommandPoolCreateInfo cpci2 = {VK_STRUCTURE_TYPE_COMMAND_POOL_CREATE_INFO,
        NULL,0,qfam};
    VkCommandPool cp; CHECK(vkCreateCommandPool(dev, &cpci2, NULL, &cp));
    VkCommandBufferAllocateInfo cbai = {VK_STRUCTURE_TYPE_COMMAND_BUFFER_ALLOCATE_INFO,
        NULL,cp, VK_COMMAND_BUFFER_LEVEL_PRIMARY,1};
    VkCommandBuffer cb; CHECK(vkAllocateCommandBuffers(dev, &cbai, &cb));
    VkCommandBufferBeginInfo cbii = {VK_STRUCTURE_TYPE_COMMAND_BUFFER_BEGIN_INFO,
        NULL, VK_COMMAND_BUFFER_USAGE_ONE_TIME_SUBMIT_BIT,NULL};
    CHECK(vkBeginCommandBuffer(cb, &cbii));
    vkCmdBindPipeline(cb, VK_PIPELINE_BIND_POINT_COMPUTE, pipeline);
    vkCmdPushConstants(cb, pl, VK_SHADER_STAGE_COMPUTE_BIT,0,128,&pc);
    vkCmdBindDescriptorSets(cb, VK_PIPELINE_BIND_POINT_COMPUTE, pl,0,1,&dset,0,NULL);
    vkCmdDispatch(cb, dx,dy,dz);
    CHECK(vkEndCommandBuffer(cb));
    fprintf(stderr, "STEP: submit+dispatch\n");
    VkSubmitInfo si = {
        .sType = VK_STRUCTURE_TYPE_SUBMIT_INFO,
        .commandBufferCount =1, .pCommandBuffers = &cb};
    CHECK(vkQueueSubmit(queue,1,&si, VK_NULL_HANDLE));
    CHECK(vkQueueWaitIdle(queue));
    fprintf(stderr, "STEP: done, reading back\n");

    memcpy(h_o_gpu, bufs[3].map, O_ELEMS*4);

    /* ---- compare ---- */
    double max_abs =0.0, max_rel =0.0;
    int worst_i =0;
    for (int i =0; i < O_ELEMS; i++) {
        double e = fabs((double)h_o_gpu[i] - (double)h_o_ref[i]);
        if (e > max_abs) { max_abs = e; worst_i = i; }
        double a = fabs((double)h_o_ref[i]);
        if (a >0.05) { double r = e/a; if (r > max_rel) max_rel = r; }
    }
    const double tol = (kv_f16 || kv_q8) ?0.15 :1e-4;
    /* diagnostic breakdown: failures by head and by row */
    {
        long fail_by_head[8] = {0}, fail_by_row[NTOK] = {0};
        long nfail =0, shown =0;
        for (int b =0; b < NBATCH; b++)
        for (int head =0; head < NHEAD; head++)
        for (int n =0; n < NTOK; n++)
        for (int d =0; d < HSV; d++) {
            int i = d + HSV*(head + NHEAD*(n + NTOK*b));
            double e = fabs((double)h_o_gpu[i] - (double)h_o_ref[i]);
            if (e > tol) {
                nfail++; fail_by_head[head]++; fail_by_row[n]++;
                if (shown <10) {
                    printf("  FAIL n=%d head=%d d=%d gpu=%.9g ref=%.9g err=%.3e\n",
                           n, head, d, h_o_gpu[i], h_o_ref[i], e);
                    shown++;
                }
            }
        }
        printf("diag: total_fail=%ld/%d\n", nfail, O_ELEMS);
        printf("diag: fail_by_head=");
        for (int h =0; h < NHEAD; h++) printf("%ld%s", fail_by_head[h], h==NHEAD-1?"\n":" ");
        long first_row =-1, last_row =-1;
        for (int n =0; n < NTOK; n++) if (fail_by_row[n]) { if (first_row<0) first_row=n; last_row=n; }
        printf("diag: fail_rows range=[%ld,%ld] distinct=", first_row, last_row);
        long nd =0; for (int n =0; n < NTOK; n++) if (fail_by_row[n]) nd++;
        printf("%ld\n", nd);
    }
    printf("compare: O[%d] gpu=%.9g ref=%.9g | max_abs_err=%.3e max_rel_err=%.3e tol=%.0e -> %s\n",
           worst_i, h_o_gpu[worst_i], h_o_ref[worst_i], max_abs, max_rel, tol,
           max_abs <= tol ? "PASS" : "FAIL");
    /* spot check first element too */
    printf("spot: O[0] gpu=%.9g ref=%.9g\n", h_o_gpu[0], h_o_ref[0]);

    int ok = max_abs <= tol;
    /* cleanup (process exits anyway) */
    (void)b_q; (void)b_k; (void)b_v; (void)b_o;
    free(code); free(devs); free(qf); free(de);
    free(h_q); free(h_k); free(h_v); free(h_o_ref); free(h_o_gpu); free(kref); free(vref); free(qdeq);
    return ok ?0 :1;
}
