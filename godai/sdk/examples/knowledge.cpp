#include <godai/sdk.hpp>
#include <utility>

// Synthetic public glossary and a fictional delivery rule. No model or disk access.
godai::sdk::ToolResult exampleKnowledge() {
    using namespace godai::sdk;
    PrivatePermissions tools;
    tools.allowGlossary = true;
    tools.allowQuantity = true;
    tools.allowCatalog = true;
    Catalog catalog{
        {"film", "2026-12-30", {{"FPS", "Bilder pro Sekunde"}}},
        {"delivery", "demo-1", {{"preview", "Vorschau mit Wasserzeichen"}}}
    };
    PrivateSession session(Model::chi, tools, std::move(catalog));
    auto city = session.run(Operation::glossary, {"Hauptstadt von Frankreich?"});
    if (!city) return city;
    auto stock = session.run(Operation::quantity,
        {"Es gibt 4 Kisten mit je 3 Flaschen. 5 Flaschen werden entnommen. Wie viele bleiben?"});
    if (!stock) return stock;
    auto rule = session.run(Operation::lookup, {"preview"}, "delivery");
    session.close();
    return rule;
}
