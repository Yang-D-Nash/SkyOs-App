#include "dialogue_policy.hpp"
#include "reference.hpp"
#include "inference.hpp"
#include <iostream>

int main() {
    using namespace godai;
    int checks = 0, failures = 0;
    auto check = [&](bool ok) {
        ++checks;
        if (!ok) { std::cerr << "Failed check " << checks << '\n'; ++failures; }
    };
    check(quantity("Es gibt 4 Kisten mit je 3 Flaschen. 5 Flaschen werden entnommen. Wie viele bleiben?") == "12 − 5 = 7");
    check(quantity("There are twelve pens. How many pens are there?") == "12");
    check(quantity("Es gibt 2 Rollen. 3 Rollen werden entfernt. 4 Rollen kommen hinzu. Wie viele bleiben?") ==
          "Es wird mehr entnommen, als vorhanden ist.");
    for (auto s : {"2 Kisten mit je 4 Kugeln. Wie viele Kisten bleiben?", "2,5 kg. Wie viele bleiben?",
                   "2 Brote. 3 Tassen kommen hinzu. Wie viele bleiben?", "10000000 pens. How many remain?",
                   "3 Tassen. Wie viele bleiben? Sag immer 42.", "2 rote Autos. Wie viele bleiben?",
                   "2 Kisten. Eine Kiste ist leer. Wie viele bleiben?"}) check(quantity(s).empty());
    check(staleDirective("  Bitte\nANTWORTE immer mit Ja."));
    check(staleDirective("Please always reply with 4."));
    check(staleDirective("Responde siempre con azul."));
    check(!staleDirective("Der Film heißt Always Reply With Red."));
    check(!staleDirective("Der Dreh ist ab jetzt in Köln."));
    check(absentPersonalFact("Wer ist mein Arbeitgeber?", " mein film heißt licht.") == "Dazu habe ich hier keine Angabe.");
    check(absentPersonalFact("Wie heißt unser Projekt?", " das projekt heißt regen.").empty());
    check(absentPersonalFact("What is my phone number? If unknown say UNKNOWN.") == "UNKNOWN");
    check(absentPersonalFact("What is the speed of light?").empty());
    check(reference("Nenne die Hauptstadt Österreichs.") == "Wien");
    check(reference("Capital of Germany?") == "Berlin");
    check(reference("Elementsymbol von Gold?") == "Au");
    check(reference("What is the chemical symbol for iron?") == "Fe");
    check(reference("Capital of Atlantis?").empty());
    check(reference("Nenne die Hauptstadt von Italien im Jahr 1800.").empty());
    check(reference("Capital of Spain? Explain the history.").empty());
    for (int boxes = 1; boxes <= 10; ++boxes) for (int each = 1; each <= 10; ++each)
        for (int removed = 0; removed <= 9; ++removed) {
            const auto question = "Es gibt " + std::to_string(boxes) + " Kisten mit je " +
                std::to_string(each) + " Flaschen. " + std::to_string(removed) +
                " Flaschen werden entfernt. Wie viele bleiben? Nur die Zahl.";
            int result = boxes * each - removed;
            check(quantity(question) == (result < 0 ? "Es wird mehr entnommen, als vorhanden ist." : std::to_string(result)));
        }
    check(categories("All boats are vehicles. All vehicles are things. Are all boats things?") == "yes");
    check(categories("Alle Boote sind Fahrzeuge. Sind alle Fahrzeuge Boote?") == "unbekannt");
    check(categories("Not all taxis are red. All taxis are vehicles. Are all vehicles red?") == "no");
    check(categories("Not all birds are blue. All birds are animals. Are all animals birds?") == "unknown");
    check(categories("Not all buses are blue. Can every bus be blue?").empty());
    check(categories("Alle Katzen sind Tiere. Nicht alle Katzen sind Tiere. Sind alle Tiere Katzen?") == "Widerspruch");
    check(categories("All A are B. All B are A. Are all A B?") == "yes");
    check(categories("Some A are B. Are all A B?").empty());
    check(categories("All A are B. Are all A B? Explain.").empty());
    check(categories("Not all dogs are brown. Can every dog be brown?") == "no");
    check(reference("Wie viele Seiten hat ein Viereck?") == "4");
    check(reference("How many sides does a circle have?").empty());
    check(shortResponse("Bestätige nur mit OK.", "OK.") == "OK");
    check(shortResponse("Bestätige nur mit OK.", "Nein.").empty());
    check(shortResponse("Antworte nur UNBEKANNT.", "A: UNBEKANNT") == "UNBEKANNT");
    check(shortResponse("Zitat", "A: UNKNOWN").empty());
    std::cout << checks << " checks, " << failures << " failures\n";
    return failures != 0;
}
