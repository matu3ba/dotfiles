#include <stddef.h>
#include <stdint.h>

void *new_memcpy(void *dst, void const *src, size_t len);

int32_t frodo_compute(char const *buf, size_t len) {
  char tmp[50] = {0};
  if (len > sizeof(tmp)) {
    len = sizeof(tmp);
  }
  new_memcpy(tmp, buf, len);
  return tmp[0];
}
