#include "GodaiMobile.h"
#include <godai/sdk.hpp>
#include <godai/film_review.hpp>
#include <cstring>

using namespace godai::sdk;
static_assert(version == "1.0.0-RC.1", "Update the mobile API and manifests together");

size_t godai_mobile_resolve(const uint8_t* input, size_t count, int flags,
                            uint8_t* output, size_t capacity) try {
    if (!output || capacity < 4) return 0;
    auto error = [&](Status code) -> size_t {
        std::memset(output, 0, 4);
        output[0] = static_cast<uint8_t>(code);
        return 4;
    };
    const bool strict = flags == 64;
    if (!strict && (flags & ~63) != 0) return error(Status::toolDenied);
    if (count > maxInputBytes) return error(Status::inputLimit);
    if (!count || !input) return error(Status::invalidInput);
    PrivatePermissions permissions;
    permissions.allowOrder = flags & 1;
    permissions.allowCategories = flags & 2;
    permissions.allowQuantity = flags & 4;
    permissions.allowGlossary = strict || (flags & 8);
    permissions.allowInstructions = flags & 16;
    permissions.allowFields = flags & 32;
    Session session(Model::chi, permissions, {});
    const Request request{{reinterpret_cast<const char*>(input), count}};
    auto answer = strict ? session.ground(request) : session.resolve(request);
    session.close();
    const auto& result = answer.result;
    if (!result) {
        const auto size = error(result.status);
        output[1] = static_cast<uint8_t>(answer.evidence);
        return size;
    }
    const auto required = 4 + result.text.size() + result.source.size() + result.revision.size();
    if (required > capacity) return error(Status::engineError);
    output[0] = static_cast<uint8_t>(result.status);
    output[1] = static_cast<uint8_t>(answer.evidence);
    auto cursor = output + 2;
    for (const auto* field : {&result.text, &result.source}) {
        std::memcpy(cursor, field->c_str(), field->size() + 1);
        cursor += field->size() + 1;
    }
    std::memcpy(cursor, result.revision.data(), result.revision.size());
    return required;
} catch (...) {
    return 0; // No C++ exception may cross the language boundary.
}

int godai_mobile_review(int kind, int grants, int first, int second) {
    constexpr int denied = static_cast<int>(ReviewResult::denied);
    if (grants != 15) return denied; // confirmed, tool, first field, second field
    FilmGrant grant;
    grant.projectConfirmed = true;
    if (kind == 1) {
        grant.allowSubtitleCheck = grant.shareRequirement = grant.shareAvailability = true;
        if (first < 0 || first > 2 || second < 0 || second > 2)
            return static_cast<int>(ReviewResult::incomplete);
        return static_cast<int>(FilmReview(grant).checkSubtitles(
            {static_cast<Requirement>(first), static_cast<Availability>(second)}));
    }
    if (kind == 2) {
        grant.allowDurationCheck = grant.shareTarget = grant.shareActual = true;
        if (first <= 0 || second <= 0) return static_cast<int>(ReviewResult::incomplete);
        return static_cast<int>(FilmReview(grant).checkDuration(
            {static_cast<unsigned>(first), static_cast<unsigned>(second)}));
    }
    return denied;
}
