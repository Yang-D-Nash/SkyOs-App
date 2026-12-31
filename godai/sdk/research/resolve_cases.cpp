// Fixed synthetic inputs only. No local weights or model linkage required.
#include <godai/sdk.hpp>
#include <iostream>

int main() {
    using namespace godai::sdk;
    struct Case {
        std::string_view question, table, expected;
        Status status;
        Evidence evidence;
        std::string_view source;
    };
    constexpr Case cases[] = {
        {"A > B, B > C. A > C?", "", "yes", Status::ok, Evidence::derived, "native/order.hpp"},
        {"A > B. A > C?", "", "unknown", Status::ok, Evidence::insufficient, "native/order.hpp"},
        {"A > B, B > A. A > B?", "", "contradiction", Status::ok, Evidence::contradiction, "native/order.hpp"},
        {"Alle Eulen sind Vögel. Alle Vögel sind Tiere. Sind alle Eulen Tiere?", "", "ja",
         Status::ok, Evidence::derived, "native/inference.hpp"},
        {"Alle Eulen sind Tiere. Sind alle Tiere Eulen?", "", "unbekannt",
         Status::ok, Evidence::insufficient, "native/inference.hpp"},
        {"Not all birds are owls. Are all birds owls?", "", "no",
         Status::ok, Evidence::derived, "native/inference.hpp"},
        {"Es gibt 4 Kisten mit je 3 Flaschen. 5 Flaschen werden entnommen. Wie viele bleiben? Nur die Zahl.",
         "", "7", Status::ok, Evidence::calculated, "native/quantities.hpp"},
        {"There are 2 pens. 3 pens are removed. How many remain?", "", "More removed than available.",
         Status::ok, Evidence::contradiction, "native/quantities.hpp"},
        {"Hauptstadt von Frankreich?", "", "Paris", Status::ok, Evidence::reference, "native/reference.hpp"},
        {"FPS", "film", "Bilder pro Sekunde", Status::ok, Evidence::reference, "local/film"},
        {"Hauptstadt von Frankreich?", "film", "", Status::noMatch, Evidence::none, ""},
        {"FPS", "", "", Status::noMatch, Evidence::none, ""},
        {"", "", "", Status::invalidInput, Evidence::none, ""}
    };
    PrivatePermissions tools{true, true, true, true, true};
    Session session(Model::chi, tools, {{"film", "demo", {{"FPS", "Bilder pro Sekunde"}}}});
    unsigned index = 0, failures = 0;
    for (const auto& c : cases) {
        const auto answer = session.resolve({c.question}, c.table);
        const auto& r = answer.result;
        const bool ok = r.status == c.status && r.text == c.expected && answer.evidence == c.evidence &&
            r.source == c.source && r.revision == (c.source.empty() ? "" : c.source == "native/reference.hpp" ? "2026-12-30.1" : c.table.empty() ? version : "demo");
        std::cout << index++ << ',' << ok << '\n';
        failures += !ok;
    }
    session.close();
    return failures || session.resolve({"A > B. A > B?"}).result.status != Status::closed;
}
