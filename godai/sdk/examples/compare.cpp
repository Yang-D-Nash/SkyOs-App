#include <godai/sdk.hpp>
#include <iostream>

int main() {
    using namespace godai::sdk;
    Session session(Model::chi, /*allowOrder=*/true);
    const auto answer = session.compare({"A > B, B > C. A > C?"});
    session.close();
    if (!answer) return 1;
    std::cout << answer.text << '\n';
}
