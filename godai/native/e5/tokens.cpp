#include "godai_e5.h"
#include <algorithm>
#include <cstring>
#include <fcntl.h>
#include <string_view>
#include <sys/mman.h>
#include <sys/stat.h>
#include <unistd.h>

namespace {
constexpr int size = 5581286, count = 249997;
struct Entry { uint32_t offset, id; float score; };
static_assert(sizeof(Entry) == 12);
struct Mapping {
    void *base;
    ~Mapping() { munmap(base, size); }
};
}

int godai_e5_tokens(const char *path, const char *text, int32_t *out) {
    if (!path || !text || !*text || !out || strnlen(text, 257) > 256) return 0;
    int fd = open(path, O_RDONLY | O_CLOEXEC | O_NOFOLLOW);
    if (fd < 0) return 0;
    struct stat s{};
    bool ok = !fstat(fd, &s) && S_ISREG(s.st_mode) && s.st_size == size;
    void *base = ok ? mmap(nullptr, size, PROT_READ, MAP_PRIVATE, fd, 0) : MAP_FAILED;
    close(fd);
    if (base == MAP_FAILED) return 0;
    Mapping mapping{base};
    auto entries = static_cast<const Entry *>(base);
    auto blob = reinterpret_cast<const char *>(entries + count);
    constexpr uint32_t end = size - count * sizeof(Entry);
    auto piece = [&](int i) -> std::string_view {
        auto a = entries[i].offset, b = i+1 == count ? end : entries[i+1].offset;
        return a < b && b <= end ? std::string_view(blob+a, b-a) : std::string_view();
    };
    int n = 1;
    out[0] = 0;
    // Unigram Viterbi per Metaspace word. Never truncate or infer unknown IDs.
    while (*text) {
        char word[260] = "▁";
        int len = 3;
        while (*text && *text != ' ') word[len++] = *text++;
        if (len == 3) return 0;
        if (*text) ++text;
        double score[260]{};
        int prev[260]{}, token[260]{};
        for (int i = 0; i < len; ++i) {
            if (i && !token[i]) continue;
            for (int j = i+1; j <= std::min(len, i+48); ++j) {
                std::string_view key(word+i, j-i);
                int l = 0, r = count;
                while (l < r) {
                    int m = (l+r)/2;
                    if (piece(m) < key) l = m+1; else r = m;
                }
                if (l == count || piece(l).substr(0, key.size()) != key) break;
                if (piece(l) != key) continue;
                auto candidate = score[i] + entries[l].score;
                if (token[j] && candidate <= score[j]) continue;
                score[j] = candidate;
                token[j] = entries[l].id;
                prev[j] = i;
            }
        }
        int start = n;
        for (int j = len; j; j = prev[j]) {
            if (!token[j] || n >= 127) return 0;
            out[n++] = token[j];
        }
        std::reverse(out+start, out+n);
    }
    out[n++] = 2;
    return n;
}
