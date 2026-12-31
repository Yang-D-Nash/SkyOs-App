#pragma once
#include <godai/permissions.hpp>
#include <atomic>

namespace godai::sdk {
// Local pilot only. No strings, model, tools from the private session or callbacks.
enum class Requirement { unknown, required, optional };
enum class Availability { unknown, present, missing };
struct SubtitleFields {
    Requirement requirement = Requirement::unknown;
    Availability availability = Availability::unknown;
};

// Positive whole seconds, exact target. Zero means unknown.
struct DurationFields {
    unsigned targetSeconds = 0;
    unsigned actualSeconds = 0;
};

enum class ReviewResult { denied, closed, incomplete, missingRequiredSubtitles, noConflict, durationMismatch };

// A single attempt consumes the grant, including denied and incomplete requests.
class FilmReview final {
public:
    explicit FilmReview(FilmGrant grant = {}) noexcept : grant_(grant) {}
    void close() noexcept { closed_.store(true); }

    [[nodiscard]] ReviewResult checkSubtitles(SubtitleFields fields) noexcept {
        if (closed_.exchange(true)) return ReviewResult::closed;
        if (!grant_.permits(Operation::checkSubtitles, Source::selectedFilmFields))
            return ReviewResult::denied;
        if ((fields.requirement != Requirement::required && fields.requirement != Requirement::optional) ||
            (fields.availability != Availability::present && fields.availability != Availability::missing))
            return ReviewResult::incomplete;
        if (fields.requirement == Requirement::required && fields.availability == Availability::missing)
            return ReviewResult::missingRequiredSubtitles;
        return ReviewResult::noConflict;
    }

    [[nodiscard]] ReviewResult checkDuration(DurationFields fields) noexcept {
        if (closed_.exchange(true)) return ReviewResult::closed;
        if (!grant_.permits(Operation::checkDuration, Source::selectedFilmFields))
            return ReviewResult::denied;
        if (!fields.targetSeconds || !fields.actualSeconds) return ReviewResult::incomplete;
        return fields.targetSeconds == fields.actualSeconds
            ? ReviewResult::noConflict : ReviewResult::durationMismatch;
    }

private:
    const FilmGrant grant_;
    std::atomic_bool closed_{false};
};
} // namespace godai::sdk
