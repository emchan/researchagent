#include <vulkan/vulkan.h>
#include <stdio.h>
#include <stdlib.h>

int main(int argc, char **argv) {
  const char *icd_filter = (argc > 1) ? argv[1] : NULL;
  if (icd_filter) setenv("VK_ICD_FILENAMES", icd_filter, 1);
  printf("VK_ICD_FILENAMES=%s\n", icd_filter ? icd_filter : "(all ICDs)");

  VkApplicationInfo app = {
    .sType = VK_STRUCTURE_TYPE_APPLICATION_INFO,
    .pApplicationName = "vkenum",
    .applicationVersion = 1,
    .pEngineName = "vkenum",
    .engineVersion = 1,
    .apiVersion = VK_API_VERSION_1_0,
  };
  VkInstanceCreateInfo ci = {
    .sType = VK_STRUCTURE_TYPE_INSTANCE_CREATE_INFO,
    .pApplicationInfo = &app,
  };
  VkInstance inst;
  VkResult r = vkCreateInstance(&ci, NULL, &inst);
  if (r != VK_SUCCESS) { printf("vkCreateInstance failed: %d\n", r); return 1; }

  uint32_t n = 0;
  vkEnumeratePhysicalDevices(inst, &n, NULL);
  printf("physical devices: %u\n", n);
  if (n > 0) {
    VkPhysicalDevice *devs = calloc(n, sizeof(*devs));
    vkEnumeratePhysicalDevices(inst, &n, devs);
    for (uint32_t i = 0; i < n; i++) {
      VkPhysicalDeviceProperties p;
      vkGetPhysicalDeviceProperties(devs[i], &p);
      printf("  [%u] %s (vendor 0x%04x, device 0x%04x)\n",
             i, p.deviceName, p.vendorID, p.deviceID);
    }
    free(devs);
  }
  vkDestroyInstance(inst, NULL);
  return 0;
}
