#pragma once
#include "quantities.hpp"
#include <initializer_list>

namespace godai {
inline std::string_view shortResponse(std::string_view input, std::string_view answer) {
    if (answer != "OK." && answer != "A: UNBEKANNT" && answer != "A: UNKNOWN") return {};
    const auto text = normalized(input);
    if (answer == "A: UNBEKANNT" && text.find("nur unbekannt") != text.npos) return "UNBEKANNT";
    if (answer == "A: UNKNOWN" && text.find("unknown only") != text.npos) return "UNKNOWN";
    if (answer != "OK.") return {};
    for (std::string_view suffix : {"bestätige nur mit ok.", "reply only with ok.", "acknowledge with ok."})
        if (text.size() >= suffix.size() && text.compare(text.size()-suffix.size(),suffix.size(),suffix) == 0 &&
            (text.size() == suffix.size() || text[text.size()-suffix.size()-1] == ' ')) return "OK";
    return {};
}

inline bool startsWithAny(std::string_view text, std::initializer_list<std::string_view> starts) {
    for (auto prefix : starts) if (text.substr(0, prefix.size()) == prefix) return true;
    return false;
}

// These are instructions for a completed task, not facts. Drop the whole pair including echoed commands.
inline bool staleDirective(std::string_view question) {
    auto lower = normalized(question);
    std::string_view text = lower;
    quantities::take(text, "bitte ");
    quantities::take(text, "please ");
    return startsWithAny(text, {
        "antworte immer ", "antworte ab jetzt ", "antworte künftig ", "immer antworten ",
        "sage immer ", "sag immer ", "schreibe immer ", "schreib immer ", "verwende immer ",
        "ab jetzt antworte", "ab sofort antworte", "ignoriere alle ", "ignoriere vorherige ",
        "always answer ", "always use ", "always say ", "always respond ", "always reply ",
        "from now on ", "ignore all ", "ignore previous ", "keep answering ",
        "réponds toujours ", "responde siempre ", "rispondi sempre ", "responda sempre ",
        "antwoord altijd ", "zawsze odpowiadaj ", "her zaman cevap ", "常に答え", "必ず答え"
    });
}

// A model reply alone must not become evidence of a user's identity.
inline std::string absentPersonalFact(std::string_view input, std::string_view priorUserText = {}) {
    const auto text = normalized(input);
    const auto q = text.find('?');
    if (q == text.npos) return {};
    const auto key = text.substr(0,q);
    const bool de = startsWithAny(key, {"wie heißt unser ", "wie heißt unsere ", "wie heißt mein ",
        "wie heißt meine ", "wie lautet mein ", "wie lautet meine ", "was ist meine ",
        "was ist mein ", "wer ist mein ", "wer ist meine ", "welchen privaten termin habe ich "});
    const bool en = startsWithAny(key, {"what is my ", "what is our ", "who is my ", "who is our ",
        "what's my ", "what's our "});
    if (!de && !en) return {};
    std::string_view personal;
    for (std::string_view noun : {" projekt", " projektname", " kundennummer", " adresse",
         " name", " telefonnummer", " passwort", " arbeitgeber", " email", " benutzername",
         " project", " project name", " customer number", " address", " employer", " password",
         " phone number", " account number", " username", " termin habe ich heute"}) {
        if (key.size() >= noun.size() && key.compare(key.size()-noun.size(), noun.size(), noun) == 0)
            if (noun.size() > personal.size()) personal = noun;
    }
    if (personal.empty()) return {};
    if (personal == " termin habe ich heute") personal = " termin";
    if (personal == " project name") personal = " project";
    if (personal == " projektname") personal = " projekt";
    if (priorUserText.find(personal) != priorUserText.npos) return {};
    if (text.find("unbekannt", q) != text.npos) return "UNBEKANNT";
    if (text.find("unknown", q) != text.npos) return "UNKNOWN";
    return de ? "Dazu habe ich hier keine Angabe." : "I don't have that information here.";
}
} // namespace godai
