#pragma once
#include <godai/permissions.hpp>
#include <atomic>
#include <vector>
#include <cstddef>
#include <string>
#include <string_view>

namespace godai::sdk {
inline constexpr std::string_view version = "1.0.0-RC.1";
inline constexpr std::size_t maxInputBytes = 2048;

enum class Model { chi = 0, ka = 1, ku = 2 };
enum class Status {
    ok = 0, unavailable = 1, busy = 2, cancelled = 3, inputLimit = 4,
    engineError = 5, invalidInput = 6, closed = 7, toolDenied = 8, invalidModel = 9, noMatch = 10, invalidCatalog = 11, conflict = 12, sourceUnavailable = 13
};
struct Request { std::string_view text; };
struct Response {
    Status status;
    std::string text{};
    explicit operator bool() const noexcept { return status == Status::ok; }
};

// Immutable per session. Only curated public data, never private messages.
struct Entry { std::string key, value; };
struct Table {
    std::string name, revision;
    std::vector<Entry> entries;
};
using Catalog = std::vector<Table>;
struct ToolResult {
    Status status;
    std::string text{}, source{}, revision{};
    explicit operator bool() const noexcept { return status == Status::ok; }
};

enum class Evidence {
    none, derived, insufficient, contradiction, calculated, reference, unverifiedEngine
};
struct Resolution {
    ToolResult result;
    Evidence evidence = Evidence::none;
};

// All requested source revisions must be present. Only matching sources are cited.
struct SourcePin { std::string name, revision; };
struct Finding {
    Status status;
    Evidence evidence = Evidence::none;
    std::string text{};
    std::vector<SourcePin> citations{};
};

// The host owns the local descriptor. Verify the complete file against expectedHex.
using Verify = bool (*)(int fd, const char* expectedHex, const std::atomic_bool& closed) noexcept;
struct LocalWeights { int fd; Verify verify; };

class Session final {
public:
    explicit Session(Model model, bool allowOrder = false) noexcept
        : model_(model), permissions_{allowOrder} {}
    Session(Model model, PrivatePermissions permissions, Catalog catalog);
    Model model() const noexcept { return model_; }
    void close() noexcept { closed_.store(true); }
    bool closed() const noexcept { return closed_.load(); }

    Status validate(Request request) const noexcept;

    // Synchronous. Request storage and weights must remain valid until return.
    [[nodiscard]] Response ask(Request request, LocalWeights weights) const;
    [[nodiscard]] Response compare(Request request) const;

    // Explicit, local operations. Only lookup takes a table name.
    [[nodiscard]] ToolResult run(Operation op, Request request, std::string_view table = {}) const;

    // Strict queries never call the engine, irrespective of allowEngineOnMiss.
    [[nodiscard]] Resolution ground(Request request) const;
    [[nodiscard]] Finding groundFrom(Request request, const std::vector<SourcePin>& selected) const;

    // A named table is exclusive. No history or implicit model call.
    [[nodiscard]] Resolution resolve(Request request, std::string_view table = {}) const;
    // Explicit, opt-in engine path for open questions only.
    [[nodiscard]] Resolution resolveWithEngine(Request request, LocalWeights weights) const;

private:
    ToolResult runValidated(Operation op, Request request, std::string_view table) const;
    static bool validCatalog(const Catalog& catalog);
    static bool validText(std::string_view text) noexcept;
    const Model model_;
    const PrivatePermissions permissions_;
    const Catalog catalog_{};
    const bool catalogValid_ = true;
    std::atomic_bool closed_{false};
};
// Session from 0.1 remains private. There is no switch into project mode.
using PrivateSession = Session;
} // namespace godai::sdk
