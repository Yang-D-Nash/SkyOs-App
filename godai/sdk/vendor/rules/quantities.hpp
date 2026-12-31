#pragma once
#include <cstdint>
#include <string>
#include <string_view>

namespace godai {
inline std::string normalized(std::string_view input) {
    std::string text;
    for (char c : input) {
        if (c == ' ' || c == '\n' || c == '\t' || c == '\r') {
            if (!text.empty() && text.back() != ' ') text += ' ';
        } else text += c >= 'A' && c <= 'Z' ? char(c + 32) : c;
    }
    if (!text.empty() && text.back() == ' ') text.pop_back();
    return text;
}

namespace quantities {
using View = std::string_view;
inline bool take(View& text, View prefix) {
    if (text.substr(0, prefix.size()) != prefix) return false;
    text.remove_prefix(prefix.size());
    return true;
}
inline View word(View& text) {
    const auto value = text.substr(0, text.find(' '));
    text.remove_prefix(value.size());
    take(text, " ");
    return value;
}
inline bool noun(View value) {
    if (value.empty() || value.size() > 48) return false;
    for (unsigned char c : value) if (!(c >= 'a' && c <= 'z') && c < 128) return false;
    return true;
}
inline int number(View value, bool english) {
    static constexpr View de[] = {"null","eins","zwei","drei","vier","fünf","sechs","sieben","acht","neun","zehn","elf","zwölf"};
    static constexpr View en[] = {"zero","one","two","three","four","five","six","seven","eight","nine","ten","eleven","twelve"};
    for (int i = 0; i <= 12; ++i) if (value == (english ? en[i] : de[i])) return i;
    if (value.empty() || value.size() > 7) return -1;
    int n = 0;
    for (char c : value) {
        if (c < '0' || c > '9') return -1;
        n = n * 10 + c - '0';
    }
    return n;
}
inline bool sentence(View& input, View& out) {
    const auto end = input.find(". ");
    if (end == View::npos) return false;
    out = input.substr(0, end);
    input.remove_prefix(end + 2);
    return !out.empty();
}
} // namespace quantities

// Entire input must fit the grammar. Never evaluate arbitrary expressions or strip unknown clauses.
inline std::string quantity(std::string_view input) {
    using namespace quantities;
    const auto lower = normalized(input);
    View text = lower;
    const auto mark = text.find('?');
    if (mark == View::npos) return {};
    View format = text.substr(mark + 1);
    text = text.substr(0, mark);
    if (!format.empty() && format.back() == '.') format.remove_suffix(1);
    const bool en = text.find("how many ") != View::npos;
    if (!format.empty() && format != (en ? " just the number" : " nur die zahl") &&
        format != (en ? " number only" : " nur die ziffer")) return {};
    take(text, en ? "source: " : "text: ");
    View start;
    if (!sentence(text, start)) return {};
    if (en) { take(start, "there are "); }
    else if (!take(start, "es gibt ")) { take(start, "im raum stehen "); }
    const int groups = number(word(start), en);
    if (groups < 0) return {};
    View unit = word(start);
    if (!noun(unit)) return {};
    int64_t total = groups;
    if (!start.empty()) {
        if (en ? !take(start, "with ") : (!take(start, "mit je ") && !take(start, "mit jeweils "))) return {};
        const int per = number(word(start), en);
        unit = word(start);
        if (per < 0 || !noun(unit) || (en ? start != "each" : !start.empty())) return {};
        total *= per;
    }
    std::string explanation = std::to_string(total);
    bool inconsistent = false;
    View change;
    while (sentence(text, change)) {
        const int n = number(word(change), en);
        if (n < 0 || word(change) != unit) return {};
        const bool add = en ? change == "are added" : change == "kommen hinzu" || change == "werden hinzugefügt";
        const bool remove = en ? change == "are removed" : change == "werden entnommen" || change == "werden entfernt";
        if (!add && !remove) return {};
        total += add ? n : -n;
        inconsistent |= total < 0;
        explanation += (add ? " + " : " − ") + std::to_string(n);
    }
    if (!take(text, en ? "how many " : "wie viele ")) return {};
    if (text != (en ? "remain" : "bleiben") && text != (en ? "are left" : "bleiben übrig")) {
        if (word(text) != unit) return {};
        if (text != (en ? "remain" : "bleiben") && text != (en ? "are left" : "bleiben übrig") &&
            text != (en ? "are there" : "sind es")) return {};
    }
    if (inconsistent) return en ? "More removed than available." : "Es wird mehr entnommen, als vorhanden ist.";
    const auto value = std::to_string(total);
    return format.empty() && explanation != value ? explanation + " = " + value : value;
}
} // namespace godai
