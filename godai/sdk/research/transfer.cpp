#include <godai/sdk.hpp>
#include <iostream>

using namespace godai::sdk;
int main() {
    PrivatePermissions tools;
    tools.allowInstructions = tools.allowFields = true;
    Session s(Model::chi, tools, {});
    int checks = 0, failures = 0;
    auto expect = [&](const std::string& question, std::string_view expected, Evidence evidence) {
        const auto answer = s.resolve({question});
        ++checks;
        if (!answer.result || answer.result.text != expected || answer.evidence != evidence)
            ++failures;
    };
    for (int n = 0; n < 32; ++n) {
        for (int k = 1; k <= 32; ++k) {
            const auto a = std::to_string(n), b = std::to_string(k), product = std::to_string(n*k);
            expect("Was ist " + a + " mal " + b + "? Nur die Zahl.", product, Evidence::calculated);
            expect("What is " + product + " divided by " + b + "? Number only.", a, Evidence::calculated);
        }
        const auto word = "Süd_" + std::to_string(n);
        expect("Gib nur das letzte Wort aus der Liste aus: North, " + word, word, Evidence::derived);
        expect("Return only the first word of this list: " + word + ", East", word, Evidence::derived);
        expect("Data: Route=" + word + "; Time=7. Field: Route? If missing, reply only unknown.",
               word, Evidence::derived);
        expect("Daten: Weg=" + word + ". Feld: Ziel? Falls unbekannt, antworte nur unbekannt.",
               "unbekannt", Evidence::insufficient);
    }
    expect("Which day comes immediately after Saturday? One word only.", "Sunday", Evidence::derived);
    expect("Welcher Monat folgt direkt auf November? Nur der Monatsname.", "Dezember", Evidence::derived);
    expect("What is 999999999 times 999999999? Number only.", "999999998000000001", Evidence::calculated);
    for (auto q : {"What is 21 divided by 2? Number only.", "Was ist 1 geteilt durch 0? Nur die Zahl.",
                   "Was ist 1000000000 mal 2? Nur die Zahl.", "Reply with only the word Tree. Now continue.",
                   "Which day comes immediately after January? One word only."}) {
        ++checks;
        if (s.resolve({q}).result.status != Status::noMatch) ++failures;
    }
    Session denied(Model::ku, {true,true,true,false,true,true}, {});
    for (auto q : {" Data: A=B. Field: C? If missing, reply only unknown.", "Daten:X=Y"}) {
        ++checks;
        if (denied.resolve({q}).result.status != Status::toolDenied) ++failures;
    }
    std::cout << "checks,failures\n" << checks << ',' << failures << '\n';
    return failures ? 1 : 0;
}
