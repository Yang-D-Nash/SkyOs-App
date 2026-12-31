#pragma once
#include <godai/sdk.hpp>
#include <CommonCrypto/CommonDigest.h>
#include <cerrno>
#include <unistd.h>

namespace godai::sdk {
// pread keeps the caller's file offset unchanged. No model bytes are persisted.
inline bool verifyApple(int fd, const char* expected, const std::atomic_bool& closed) noexcept {
    if (!expected || std::string_view(expected).size() != 2 * CC_SHA256_DIGEST_LENGTH)
        return false;
    CC_SHA256_CTX hash;
    if (!CC_SHA256_Init(&hash)) return false;
    unsigned char block[32768];
    off_t offset = 0;
    while (!closed.load()) {
        const auto n = pread(fd, block, sizeof block, offset);
        if (n < 0 && errno == EINTR) continue;
        if (n < 0) return false;
        if (n == 0) break;
        if (!CC_SHA256_Update(&hash, block, static_cast<CC_LONG>(n))) return false;
        offset += n;
    }
    unsigned char digest[CC_SHA256_DIGEST_LENGTH];
    if (closed.load() || !CC_SHA256_Final(digest, &hash)) return false;
    constexpr char hex[] = "0123456789abcdef";
    for (std::size_t i = 0; i < sizeof digest; ++i)
        if (expected[2*i] != hex[digest[i] >> 4] || expected[2*i+1] != hex[digest[i] & 15])
            return false;
    return !closed.load();
}
} // namespace godai::sdk
