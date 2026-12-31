#include <godai/sdk.hpp>

godai::sdk::Resolution exampleReasoning() {
    using namespace godai::sdk;
    PrivatePermissions tools;
    tools.allowCategories = true;
    PrivateSession session(Model::chi, tools, {});
    auto result = session.resolve({"Alle Eulen sind Tiere. Sind alle Tiere Eulen?"});
    session.close();
    return result; // Expected: Status::ok, Evidence::insufficient, "unbekannt".
}
