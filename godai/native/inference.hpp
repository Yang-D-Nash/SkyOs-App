#pragma once
#include "quantities.hpp"
#include <array>

namespace godai {
// Single-word class labels. A counterexample to A ⊆ B also disproves X ⊆ Y
// when A ⊆ X and Y ⊆ B. Missing paths are not negative evidence.
inline std::string categories(std::string_view input) {
    using namespace quantities;
    const auto lower = normalized(input);
    View text = lower;
    const bool de = text.substr(0, 5) == "alle " || text.substr(0, 11) == "nicht alle ";
    constexpr size_t limit = 32;
    std::array<View, limit> labels{};
    bool subset[limit][limit]{}, counter[limit][limit]{};
    size_t count = 0;
    auto id = [&](View word) -> size_t {
        if (!noun(word)) return limit;
        for (size_t i = 0; i < count; ++i) if (labels[i] == word) return i;
        if (count == limit) return limit;
        labels[count] = word;
        return count++;
    };
    View premise;
    while (text.find('?') > text.find(". ") && sentence(text, premise)) {
        bool negative = take(premise, de ? "nicht " : "not ");
        if (!take(premise, de ? "alle " : "all ")) return {};
        auto a = id(word(premise));
        if (!take(premise, de ? "sind " : "are ")) return {};
        auto b = id(premise);
        if (a == limit || b == limit) return {};
        (negative ? counter : subset)[a][b] = true;
    }
    const auto end = text.find('?');
    if (!count || end == text.npos) return {};
    auto format = text.substr(end + 1);
    if (!format.empty() && format != (de ? " antworte nur ja oder nein." : " answer only yes or no.")) return {};
    text = text.substr(0,end);
    const bool every = !de && take(text, "can every ");
    if (!every && !take(text, de ? "sind alle " : "are all ")) return {};
    auto subject = word(text);
    if (every) {
        if (!take(text, "be ") || subject.empty()) return {};
        // Only accept regular plurals actually present; avoid guessing irregular forms.
        View plural;
        for (size_t i = 0; i < count; ++i)
            if (labels[i].size() == subject.size()+1 && labels[i].back() == 's' &&
                labels[i].substr(0,subject.size()) == subject) plural = labels[i];
        if (plural.empty()) return {};
        subject = plural;
    }
    auto x = id(subject), y = id(text);
    if (x == limit || y == limit) return {};
    for (size_t i=0; i<count; ++i) subset[i][i] = true;
    for (size_t k=0; k<count; ++k)
        for (size_t i=0; i<count; ++i) if (subset[i][k])
            for (size_t j=0; j<count; ++j) subset[i][j] |= subset[k][j];
    bool disproved = false;
    for (size_t a=0; a<count; ++a) for (size_t b=0; b<count; ++b) if (counter[a][b]) {
        if (subset[a][b]) return de ? "Widerspruch" : "contradiction";
        disproved |= subset[a][x] && subset[y][b];
    }
    if (disproved) return de ? "nein" : "no";
    if (subset[x][y]) return de ? "ja" : "yes";
    if (every) return {}; // possibility and entailment differ
    return de ? "unbekannt" : "unknown";
}
} // namespace godai
