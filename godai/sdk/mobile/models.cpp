#include "GodaiMobile.h"
#include <godai/sdk.hpp>
#include <godai.h>
#include <fcntl.h>
#include <sys/stat.h>
#include <cstring>
#if defined(__APPLE__)
// ld requires definitions even for weak imports when no archive is present.
// A force-loaded native archive provides strong definitions of both symbols.
extern "C" __attribute__((weak)) const char* godai_filename(int) { return nullptr; }
extern "C" __attribute__((weak)) godai_result godai_answer(
    int, int, const char*, size_t, void*, godai_verify, godai_stop, godai_sink) {
    return GODAI_UNAVAILABLE;
}
#elif defined(__ANDROID__)
#include <dlfcn.h>
#endif

namespace {
using namespace godai::sdk;
struct Profile { const char* file; int64_t bytes; const char* hash; };
constexpr Profile profiles[] = {
#include "profiles.inc"
};
static_assert(sizeof(profiles) / sizeof(Profile) == 3);
struct Engine {
    decltype(&godai_answer) answer;
    decltype(&godai_filename) filename;
};
Engine engine() {
#if defined(__APPLE__)
    return {godai_answer, godai_filename};
#elif defined(__ANDROID__)
    // Fixed library name inside the application's linker namespace. Retain the handle.
    static void* lib = dlopen("libgodai_native.so", RTLD_NOW | RTLD_LOCAL);
    if (lib) return {reinterpret_cast<decltype(&godai_answer)>(dlsym(lib, "godai_answer")),
                     reinterpret_cast<decltype(&godai_filename)>(dlsym(lib, "godai_filename"))};
#endif
    return {};
}
struct Turn {
    void* state;
    godai_mobile_stop stop;
    godai_mobile_verify verify;
    int fd;
    const char* hash;
    bool verified = false;
    bool failed = false;
    std::string text{};
};
bool stopped(void* opaque) {
    auto& t = *static_cast<Turn*>(opaque);
    return t.stop(t.state);
}
bool check(void* opaque, int fd, const char* hash) {
    auto& t = *static_cast<Turn*>(opaque);
    t.verified = fd == t.fd && hash && !std::strcmp(hash, t.hash) &&
        !stopped(opaque) && t.verify(t.state, fd, t.hash) && !stopped(opaque);
    return t.verified;
}
bool receive(void* opaque, const char* data, size_t count) {
    auto& t = *static_cast<Turn*>(opaque);
    if (stopped(opaque)) return false;
    if (!t.verified || !data || count > 768 * 1024) { t.failed = true; return false; }
    try { t.text.assign(data, count); } // cumulative snapshots, never concatenate
    catch (...) { t.failed = true; return false; }
    return true;
}
}

const char* godai_mobile_filename(int tier) {
    return tier >= 0 && tier < 3 ? profiles[tier].file : nullptr;
}

int godai_mobile_probe(int tier, int fd) {
    if (!godai_mobile_filename(tier)) return static_cast<int>(Status::invalidModel);
    struct stat s{};
    if (fd < 0 || fstat(fd, &s) || !S_ISREG(s.st_mode) || s.st_size != profiles[tier].bytes ||
        (fcntl(fd, F_GETFL) & O_ACCMODE) != O_RDONLY) return GODAI_UNAVAILABLE;
    const auto api = engine();
    const auto name = api.answer && api.filename ? api.filename(tier) : nullptr;
    return name && !std::strcmp(name, profiles[tier].file) ? GODAI_OK : GODAI_UNAVAILABLE;
}

int godai_mobile_generate(int tier, int fd, const uint8_t* input, size_t count, void* state,
                          godai_mobile_stop stop, godai_mobile_verify verify, godai_mobile_output output) try {
    if (!input || !count || !state || !stop || !verify || !output) return int(Status::invalidInput);
    if (!godai_mobile_filename(tier)) return int(Status::invalidModel);
    Session session(static_cast<Model>(tier));
    const auto text = reinterpret_cast<const char*>(input);
    const auto status = session.validate({{text, count}});
    if (status != Status::ok) return int(status);
    if (stop(state)) return GODAI_CANCELLED;
    const int probe = godai_mobile_probe(tier, fd);
    if (probe != GODAI_OK) return probe;
    Turn turn{state, stop, verify, fd, profiles[tier].hash};
    const auto result = engine().answer(tier, fd, text, count, &turn, check, stopped, receive);
    if (stop(state)) return GODAI_CANCELLED;
    if (turn.failed) return GODAI_ERROR;
    if (result != GODAI_OK) return result;
    if (!turn.verified || turn.text.empty() || turn.text.find('\0') != std::string::npos) return GODAI_ERROR;
    return output(state, reinterpret_cast<const uint8_t*>(turn.text.data()), turn.text.size())
        ? GODAI_OK : GODAI_ERROR;
} catch (...) { return GODAI_ERROR; }
