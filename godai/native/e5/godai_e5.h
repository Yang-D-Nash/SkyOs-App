#pragma once
#include <stdint.h>
#ifdef __cplusplus
extern "C" {
#endif

// Only immutable, verified, uncompressed files. One serial owner per handle.
// Cancel may run concurrently with encode. Close only after both have returned.
typedef struct godai_e5 godai_e5;
godai_e5 *godai_e5_open(const char *path);
void godai_e5_close(godai_e5 *model);
void godai_e5_cancel(godai_e5 *model);
// Single, unpadded XLM-R sequence including BOS/EOS. Zero on success.
// On cancellation discard the handle. Failure never yields a partial embedding.
int godai_e5_encode(godai_e5 *model, const int32_t *ids, int count, float output[384]);
// Pinned vocab only. UTF-8 NFKC, one ASCII space between words, including prefix.
int godai_e5_tokens(const char *vocab, const char *text, int32_t output[128]);
#ifdef __cplusplus
}
#endif
