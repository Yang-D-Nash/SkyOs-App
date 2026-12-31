#pragma once
#include <stdint.h>
#include <stdbool.h>
#include <stddef.h>
#ifdef __cplusplus
extern "C" {
#endif
// Single-use calls. The caller owns both buffers. No retained pointers.
// Output: status, evidence, UTF-8 text, NUL, source, NUL, revision.
enum { GODAI_MOBILE_CAPACITY = 4096 };
size_t godai_mobile_resolve(const uint8_t *input, size_t count, int flags,
                            uint8_t *output, size_t capacity);
// All callbacks run synchronously. No borrowed pointers survive a call.
typedef bool (*godai_mobile_stop)(void *);
typedef bool (*godai_mobile_verify)(void *, int, const char *);
typedef bool (*godai_mobile_output)(void *, const uint8_t *, size_t);
const char *godai_mobile_filename(int tier);
int godai_mobile_probe(int tier, int fd);
int godai_mobile_generate(int tier, int fd, const uint8_t *input, size_t count,
                          void *state, godai_mobile_stop stop, godai_mobile_verify verify,
                          godai_mobile_output output);
int godai_mobile_review(int kind, int grants, int first, int second);
#ifdef __cplusplus
}
#endif
