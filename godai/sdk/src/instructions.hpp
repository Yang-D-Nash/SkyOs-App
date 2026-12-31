#pragma once
#include <godai/sdk.hpp>
#include <array>
#include <charconv>
#include <cstdint>

namespace godai::sdk::local {
using View = std::string_view;

inline bool take(View& text, View prefix) {
    if (text.substr(0, prefix.size()) != prefix) return false;
    text.remove_prefix(prefix.size());
    return true;
}
inline bool stripEnd(View& text, View suffix) {
    if (text.size() < suffix.size() || text.substr(text.size()-suffix.size()) != suffix) return false;
    text.remove_suffix(suffix.size());
    return true;
}
// Complete UTF-8 input has already been validated. Delimiters are ASCII only.
inline bool token(View word) {
    if (word.empty() || word.size() > 96) return false;
    for (unsigned char c : word)
        if (c < 128 && !(c >= 'A' && c <= 'Z') && !(c >= 'a' && c <= 'z') &&
            !(c >= '0' && c <= '9') && c != '-' && c != '_') return false;
    return true;
}
template<size_t N>
inline View next(View key, const View (&names)[N]) {
    for (size_t i = 0; i < N; ++i) if (key == names[i]) return names[(i + 1) % N];
    return {};
}
inline View instruction(View s) {
    if (take(s, "Antworte nur mit dem Wort ") || take(s, "Reply with only the word ")) {
        stripEnd(s, ".");
        return token(s) ? s : View{};
    }
    const bool first = take(s, "Gib nur das erste Wort aus der Liste aus: ") ||
                       take(s, "Return only the first word of this list: ");
    if (first || take(s, "Gib nur das letzte Wort aus der Liste aus: ") ||
        take(s, "Return only the last word of this list: ")) {
        View chosen;
        for (int i = 0; i < 32; ++i) {
            const auto sep = s.find(", ");
            const auto word = s.substr(0, sep);
            if (!token(word)) return {};
            if (!i || !first) chosen = word;
            if (sep == s.npos) return chosen;
            s.remove_prefix(sep + 2);
        }
        return {};
    }
    static constexpr View daysDE[] = {"Montag","Dienstag","Mittwoch","Donnerstag","Freitag","Samstag","Sonntag"};
    static constexpr View daysEN[] = {"Monday","Tuesday","Wednesday","Thursday","Friday","Saturday","Sunday"};
    static constexpr View monthsDE[] = {"Januar","Februar","März","April","Mai","Juni","Juli","August","September","Oktober","November","Dezember"};
    static constexpr View monthsEN[] = {"January","February","March","April","May","June","July","August","September","October","November","December"};
    if (take(s, "Welcher Tag folgt direkt auf "))
        return stripEnd(s, "? Nur der Wochentag.") ? next(s, daysDE) : View{};
    if (take(s, "Welcher Monat folgt direkt auf "))
        return stripEnd(s, "? Nur der Monatsname.") ? next(s, monthsDE) : View{};
    if (take(s, "Which day comes immediately after "))
        return stripEnd(s, "? One word only.") ? next(s, daysEN) : View{};
    if (take(s, "Which month comes immediately after "))
        return stripEnd(s, "? One word only.") ? next(s, monthsEN) : View{};
    return {};
}

inline bool number(View& s, int64_t& value) {
    const auto length = s.find_first_not_of("0123456789");
    const auto digits = s.substr(0, length);
    if (digits.empty() || digits.size() > 9) return false;
    const auto parsed = std::from_chars(digits.data(), digits.data()+digits.size(), value);
    s.remove_prefix(digits.size());
    return parsed.ec == std::errc{};
}
inline std::string arithmetic(View s) {
    const bool de = take(s, "Was ist ");
    if (!de && !take(s, "What is ")) return {};
    if (!stripEnd(s, de ? "? Nur die Zahl." : "? Number only.")) return {};
    int64_t a = 0, b = 0;
    if (!number(s, a)) return {};
    const bool times = take(s, de ? " mal " : " times ");
    if (!times && !take(s, de ? " geteilt durch " : " divided by ")) return {};
    if (!number(s, b) || !s.empty()) return {};
    if (times) return std::to_string(a * b); // two 9-digit operands fit int64_t
    return b && a % b == 0 ? std::to_string(a / b) : std::string{};
}

// Parse only explicitly bounded records. Do not invent a missing value or
// forward a malformed record to the model. Duplicate keys are ambiguous.
inline ToolResult fields(View s) {
    const bool de = take(s, "Daten: ");
    if (!de && !take(s, "Data: ")) return {Status::noMatch};
    const View marker = de ? ". Feld: " : ". Field: ";
    const auto split = s.find(marker);
    if (split == s.npos) return {Status::invalidInput};
    auto query = s.substr(split + marker.size());
    if (!stripEnd(query, de ? "? Falls unbekannt, antworte nur unbekannt." :
                              "? If missing, reply only unknown.") || !token(query))
        return {Status::invalidInput};
    s = s.substr(0, split);
    std::array<View, 32> seen{};
    View found;
    for (size_t i = 0; i < seen.size(); ++i) {
        const auto sep = s.find("; ");
        const auto field = s.substr(0, sep);
        const auto eq = field.find('=');
        if (eq == field.npos) return {Status::invalidInput};
        const auto key = field.substr(0, eq), value = field.substr(eq+1);
        if (!token(key) || !token(value)) return {Status::invalidInput};
        for (size_t j = 0; j < i; ++j) if (seen[j] == key) return {Status::invalidInput};
        seen[i] = key;
        if (key == query) found = value;
        if (sep == s.npos) {
            if (found.empty()) return {Status::ok, de ? "unbekannt" : "unknown", "sdk/missing", std::string(version)};
            return {Status::ok, std::string(found), "sdk/fields", std::string(version)};
        }
        s.remove_prefix(sep + 2);
    }
    return {Status::inputLimit};
}
} // namespace godai::sdk::local
