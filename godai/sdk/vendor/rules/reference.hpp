#pragma once
#include "quantities.hpp"

namespace godai {
// Small editorial glossary, not a live lookup. Only exact, unqualified requests.
struct ReferenceEntry {
    std::string_view german, english, result;
};

inline std::string_view element(std::string_view key, bool en) {
    // Atomic numbers 1–36 plus frequently used metals. Symbols, not molecular formulae.
    static constexpr ReferenceEntry elements[] = {
        {"wasserstoff","hydrogen","H"}, {"helium","helium","He"}, {"lithium","lithium","Li"},
        {"beryllium","beryllium","Be"}, {"bor","boron","B"}, {"kohlenstoff","carbon","C"},
        {"stickstoff","nitrogen","N"}, {"sauerstoff","oxygen","O"}, {"fluor","fluorine","F"},
        {"neon","neon","Ne"}, {"natrium","sodium","Na"}, {"magnesium","magnesium","Mg"},
        {"aluminium","aluminium","Al"}, {"silicium","silicon","Si"}, {"phosphor","phosphorus","P"},
        {"schwefel","sulfur","S"}, {"chlor","chlorine","Cl"}, {"argon","argon","Ar"},
        {"kalium","potassium","K"}, {"calcium","calcium","Ca"}, {"scandium","scandium","Sc"},
        {"titan","titanium","Ti"}, {"vanadium","vanadium","V"}, {"chrom","chromium","Cr"},
        {"mangan","manganese","Mn"}, {"eisen","iron","Fe"}, {"cobalt","cobalt","Co"},
        {"nickel","nickel","Ni"}, {"kupfer","copper","Cu"}, {"zink","zinc","Zn"},
        {"gallium","gallium","Ga"}, {"germanium","germanium","Ge"}, {"arsen","arsenic","As"},
        {"selen","selenium","Se"}, {"brom","bromine","Br"}, {"krypton","krypton","Kr"},
        {"silber","silver","Ag"}, {"zinn","tin","Sn"}, {"platin","platinum","Pt"},
        {"gold","gold","Au"}, {"quecksilber","mercury","Hg"}, {"blei","lead","Pb"},
    };
    if (en && key == "aluminum") key = "aluminium";
    if (!en && key == "kobalt") key = "cobalt";
    if (!en && key == "silizium") key = "silicium";
    for (auto entry : elements) if (key == (en ? entry.english : entry.german)) return entry.result;
    return {};
}

inline std::string_view capital(std::string_view key, bool en, bool genitive) {
    struct Place { std::string_view de, english, deName, enName; };
    static constexpr Place places[] = {
        {"belgien","belgium","Brüssel","Brussels"}, {"bulgarien","bulgaria","Sofia","Sofia"},
        {"dänemark","denmark","Kopenhagen","Copenhagen"}, {"deutschland","germany","Berlin","Berlin"},
        {"estland","estonia","Tallinn","Tallinn"}, {"finnland","finland","Helsinki","Helsinki"},
        {"frankreich","france","Paris","Paris"}, {"griechenland","greece","Athen","Athens"},
        {"irland","ireland","Dublin","Dublin"}, {"italien","italy","Rom","Rome"},
        {"kroatien","croatia","Zagreb","Zagreb"}, {"lettland","latvia","Riga","Riga"},
        {"litauen","lithuania","Vilnius","Vilnius"}, {"luxemburg","luxembourg","Luxemburg","Luxembourg"},
        {"malta","malta","Valletta","Valletta"}, {"der niederlande","the netherlands","Amsterdam","Amsterdam"},
        {"österreich","austria","Wien","Vienna"}, {"polen","poland","Warschau","Warsaw"},
        {"portugal","portugal","Lissabon","Lisbon"}, {"rumänien","romania","Bukarest","Bucharest"},
        {"schweden","sweden","Stockholm","Stockholm"}, {"der slowakei","slovakia","Bratislava","Bratislava"},
        {"slowenien","slovenia","Ljubljana","Ljubljana"}, {"spanien","spain","Madrid","Madrid"},
        {"tschechien","czechia","Prag","Prague"}, {"ungarn","hungary","Budapest","Budapest"},
        {"zypern","cyprus","Nikosia","Nicosia"}
    };
    if (!en && (key == "Österreich" || (genitive && key == "Österreichs"))) return "Wien";
    for (auto place : places) {
        if (en && key == place.english) return place.enName;
        if (en) continue;
        if (key == place.de || (genitive && key.size() == place.de.size()+1 &&
            key.back() == 's' && key.substr(0, key.size()-1) == place.de)) return place.deName;
    }
    return {};
}

inline std::string_view reference(std::string_view input) {
    using namespace quantities;
    auto text = normalized(input);
    if (!text.empty() && text.back() == '.') text.pop_back();
    View question = text;
    const bool sidesDE = take(question, "wie viele seiten hat ein ");
    if (sidesDE || take(question, "how many sides does a ")) {
        const auto boundary = question.find('?');
        if (boundary == View::npos) return {};
        auto shape = question.substr(0,boundary);
        const auto suffix = question.substr(boundary+1);
        if (!suffix.empty() && suffix != (sidesDE ? " nur die ziffer" : " just the number") &&
            suffix != (sidesDE ? " nur die zahl" : " number only")) return {};
        if (!sidesDE) {
            if (shape.size() <= 5 || shape.substr(shape.size()-5) != " have") return {};
            shape.remove_suffix(5);
        }
        static constexpr ReferenceEntry shapes[] = {
            {"dreieck","triangle","3"}, {"viereck","quadrilateral","4"}, {"quadrat","square","4"},
            {"rechteck","rectangle","4"}, {"fünfeck","pentagon","5"}, {"sechseck","hexagon","6"},
            {"siebeneck","heptagon","7"}, {"achteck","octagon","8"}, {"neuneck","nonagon","9"},
            {"zehneck","decagon","10"}
        };
        for (auto entry : shapes) if (shape == (sidesDE ? entry.german : entry.english)) return entry.result;
        return {};
    }
    auto end = question.find_first_of("?.");
    if (end != View::npos) {
        auto after = question.substr(end+1);
        if (!after.empty() && after != " nur ein wort" && after != " antworte mit einem wort" &&
            after != " just the symbol" && after != " nur das symbol" && after != " one word only") return {};
        question = question.substr(0,end);
    }
    if (take(question, "what is the chemical symbol for ") || take(question, "element symbol for "))
        return element(question, true);
    if (take(question, "wie lautet das chemische symbol für ") || take(question, "elementsymbol von "))
        return element(question, false);
    if (take(question, "what is the capital of ") || take(question, "capital of "))
        return capital(question, true, false);
    if (take(question, "nenne nur die hauptstadt ") || take(question, "nenne die hauptstadt ") ||
        take(question, "wie heißt die hauptstadt ") || take(question, "hauptstadt ")) {
        const bool von = take(question, "von ");
        return capital(question, false, !von);
    }
    return {};
}
} // namespace godai
