#pragma once
#include <stdbool.h>
#include <stddef.h>
#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

enum godai_result {
    GODAI_OK, GODAI_UNAVAILABLE, GODAI_BUSY, GODAI_CANCELLED, GODAI_INPUT_LIMIT, GODAI_ERROR
};

// Local file descriptor: caller owns it and keeps it open, read-only and unmodified.
enum { GODAI_MAX_EXCHANGES = 8 };
// Borrow at most eight complete exchanges, oldest first, for this call only.
struct godai_previous {
    const char *question;
    size_t question_size;
    const char *reply;
    size_t reply_size;
};
typedef bool (*godai_stop)(void *state);
typedef bool (*godai_sink)(void *state, const char *utf8, size_t count);
typedef bool (*godai_verify)(void *state, int fd, const char *sha256);
const char *godai_filename(int tier);
enum godai_result godai_dialogue(
    int tier, int fd, const char *input, size_t size, const struct godai_previous *history,
    size_t count, void *state, godai_verify verify, godai_stop stop, godai_sink sink);
enum godai_result godai_followup(
    int tier, int fd, const char *input, size_t size, const struct godai_previous *previous,
    void *state, godai_verify verify, godai_stop stop, godai_sink sink);
// Prepare only Chi's public system prefix. No user text or output allowed.
enum godai_result godai_prepare_chi(int fd, void *state, godai_verify verify, godai_stop stop);
enum godai_result godai_answer(
    int tier, int fd, const char *input, size_t size, void *state,
    godai_verify verify, godai_stop stop, godai_sink sink);

#ifdef __cplusplus
}
#endif
