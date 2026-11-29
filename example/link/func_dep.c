#include <stddef.h>
#include <stdint.h>

int32_t frodo_compute(char const *buf, size_t len);

void *new_memcpy(void *dst, void const *src, size_t len) {
  char *d = dst;
  char const *s = src;
  for (size_t i = 0; i < len; ++i) {
    d[i] = s[i];
  }
  return dst;
}

int32_t func_checked_copy(void *dst, void const *src, size_t len) {
  new_memcpy(dst, src, len);
  return frodo_compute(dst, len);
}
