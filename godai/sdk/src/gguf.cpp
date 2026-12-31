#include <godai/sdk.hpp>
#include <godai.h>
#include <utility>

namespace godai::sdk {
namespace {
struct Turn {
    const std::atomic_bool& closed;
    Verify verify;
    std::string answer;
    bool failed = false;
};

bool stop(void* state) noexcept {
    return static_cast<Turn*>(state)->closed.load();
}
bool verify(void* state, int fd, const char* expected) noexcept {
    auto& turn = *static_cast<Turn*>(state);
    return expected && !stop(state) && turn.verify(fd, expected, turn.closed);
}
bool receive(void* state, const char* bytes, size_t count) noexcept {
    auto& turn = *static_cast<Turn*>(state);
    if (stop(state)) return false;
    try {
        // The native sink receives cumulative snapshots, including final corrections.
        turn.answer.assign(bytes, count);
        return true;
    } catch (...) {
        turn.failed = true;
        return false;
    }
}
Status translate(godai_result code) {
    switch (code) {
        case GODAI_OK: return Status::ok;
        case GODAI_BUSY: return Status::busy;
        case GODAI_UNAVAILABLE: return Status::unavailable;
        case GODAI_CANCELLED: return Status::cancelled;
        case GODAI_INPUT_LIMIT: return Status::inputLimit;
        case GODAI_ERROR: return Status::engineError;
    }
    return Status::engineError;
}
}

Response Session::ask(Request request, LocalWeights weights) const {
    const auto status = validate(request);
    if (status != Status::ok) return {status};
    if (!permissions_.permits(Operation::ask, Source::privateInput)) return {Status::toolDenied};
    if (weights.fd < 0 || !weights.verify) return {Status::unavailable};
    Turn turn{closed_, weights.verify, {}};
    const auto result = godai_answer(static_cast<int>(model_), weights.fd,
        request.text.data(), request.text.size(), &turn, verify, stop, receive);
    if (closed()) return {Status::cancelled};
    if (turn.failed) return {Status::engineError};
    if (result != GODAI_OK) return {translate(result)};
    if (turn.answer.empty() || !validText(turn.answer)) return {Status::engineError};
    return {Status::ok, std::move(turn.answer)};
}

Resolution Session::resolveWithEngine(Request request, LocalWeights weights) const {
    auto local = resolve(request);
    if (local.result.status != Status::noMatch) return local;
    // The native engine can run all four rules internally. Require their grants too.
    if (!permissions_.permitsEngineOnMiss())
        return {{Status::toolDenied}};
    auto answer = ask(request, weights);
    if (!answer) return {{answer.status}};
    return {{Status::ok, std::move(answer.text), "native/godai_answer", std::string(version)},
            Evidence::unverifiedEngine};
}
} // namespace godai::sdk
