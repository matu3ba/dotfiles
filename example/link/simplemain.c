#include <stddef.h>
#include <stdint.h>

char src[] = {1, 2, 3, 4, 5};
char dst[50] = {0};

void copy_bytes(void *dst, void const *src, size_t len);

int32_t main(int32_t argc, char const *argv[]) {
  (void)argc;
  (void)argv;
  __asm__ volatile("" : : "g"(src), "g"(dst) : "memory");
  copy_bytes(dst, src, sizeof(src));
  __asm__ volatile("" : : "g"(dst) : "memory");
  return dst[4];
}
