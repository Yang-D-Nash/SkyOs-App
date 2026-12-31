#pragma once
#include "reference.hpp"
#include <godai/sdk.hpp>

namespace godai::sdk::knowledge {
// Internal editorial snapshot. See KNOWLEDGE.md for provenance and scope.
inline constexpr char revision[] = "2026-12-30.1";
struct Planet { std::string_view de, en; };
inline constexpr Planet planets[] = {
    {"Merkur","Mercury"}, {"Venus","Venus"}, {"Erde","Earth"}, {"Mars","Mars"},
    {"Jupiter","Jupiter"}, {"Saturn","Saturn"}, {"Uranus","Uranus"}, {"Neptun","Neptune"}
};

inline std::string_view solar(std::string_view question) {
    auto text = godai::normalized(question);
    if (!text.empty() && text.back() == '.') text.pop_back();
    std::string_view q = text;
    auto sep = q.find('?');
    if (sep == q.npos) return {};
    const auto suffix = q.substr(sep+1);
    q = q.substr(0, sep);
    const bool de = suffix.empty() || suffix == " nur der name" || suffix == " nur ein wort";
    const bool en = suffix.empty() || suffix == " name only" || suffix == " one word only";
    if (de && (q == "wie heißt der rote planet" || q == "welcher planet wird der rote planet genannt"))
        return planets[3].de;
    if (en && (q == "which planet is called the red planet" || q == "what is the red planet"))
        return planets[3].en;
    if (de && (q == "welcher planet ist der sonne am nächsten" || q == "welcher planet ist der sonne am nächsten gelegen"))
        return planets[0].de;
    if (en && (q == "which planet is closest to the sun" || q == "which planet is nearest to the sun"))
        return planets[0].en;
    using godai::quantities::take;
    const bool german = de && take(q, "welcher planet ist nummer ");
    if (!german && !(en && take(q, "which planet is number "))) return {};
    if (q.empty() || q.front() < '1' || q.front() > '8') return {};
    const auto& planet = planets[q.front()-'1'];
    if (q.substr(1) != (german ? " von der sonne aus" : " from the sun")) return {};
    return german ? planet.de : planet.en;
}

inline ToolResult referenceAnswer(std::string_view question) {
    if (const auto value = godai::reference(question); !value.empty())
        return {Status::ok, std::string(value), "native/reference.hpp", revision};
    if (const auto value = solar(question); !value.empty())
        return {Status::ok, std::string(value), "sdk/solar-system", revision};
    return {Status::noMatch};
}
} // namespace godai::sdk::knowledge
