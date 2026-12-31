#pragma once
#include <array>
#include <utility>
#include <string_view>

// Closed grammar: strict comparisons of ASCII identifiers, e.g. R>S, T<R. S<T?
// Only syntactically complete queries are decided here. No eval or text extraction.
namespace godai {
inline std::string_view order(std::string_view source) {
    constexpr size_t limit = 32;
    std::array<std::string_view, limit> names{};
    bool greater[limit][limit]{};
    size_t count = 0;
    auto spaces = [&] {
        while (!source.empty() && std::string_view(" \t\r\n").find(source.front()) != source.npos)
            source.remove_prefix(1);
    };
    auto name = [&]() -> size_t {
        spaces();
        auto word = source;
        auto alpha = [](char c) { return (c >= 'A' && c <= 'Z') || (c >= 'a' && c <= 'z'); };
        if (source.empty() || !alpha(source.front())) return limit;
        while (!source.empty()) {
            const char c = source.front();
            if (!alpha(c) && !(c >= '0' && c <= '9') && c != '_') break;
            source.remove_prefix(1);
        }
        word = word.substr(0, word.size() - source.size());
        for (size_t i = 0; i < count; ++i) if (names[i] == word) return i;
        if (count == limit) return limit;
        names[count] = word;
        return count++;
    };
    bool query = false;
    while (!source.empty()) {
        auto a = name();
        spaces();
        if (a == limit || source.empty()) return {};
        const char op = source.front();
        if (op != '>' && op != '<') return {};
        source.remove_prefix(1);
        auto b = name();
        spaces();
        if (b == limit || source.empty()) return {};
        if (op == '<') std::swap(a, b);
        const char sep = source.front();
        source.remove_prefix(1);
        spaces();
        if (query) {
            if (sep != '?' || !source.empty()) return {};
            for (size_t k = 0; k < count; ++k)
                for (size_t i = 0; i < count; ++i)
                    if (greater[i][k])
                        for (size_t j = 0; j < count; ++j)
                            greater[i][j] |= greater[k][j];
            for (size_t i = 0; i < count; ++i) if (greater[i][i]) return "contradiction";
            if (greater[a][b]) return "yes";
            return a == b || greater[b][a] ? "no" : "unknown";
        }
        if (sep != ',' && sep != ';' && sep != '.') return {};
        greater[a][b] = true;
        query = sep == '.';
    }
    return {};
}
} // namespace godai
