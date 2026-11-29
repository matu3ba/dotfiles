#include <stddef.h>

void *new_memcpy(void *dst, void const *src, size_t len);

void copy_bytes(void *dst, void const *src, size_t len) { new_memcpy(dst, src, len); }
