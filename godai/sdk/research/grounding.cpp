#include <godai/sdk.hpp>
#include <algorithm>
#include <fstream>
#include <iostream>
#include <sstream>
using namespace godai::sdk;

int main() {
    PrivatePermissions access;
    access.allowCatalog = true;
    const std::vector<SourcePin> pins{{"north","1"},{"west","2"},{"east","3"}};
    std::ifstream file("research/heldout.tsv");
    if (!file) return 2;
    std::string line;
    unsigned count = 0, failures = 0;
    std::cout << "id,case,pass\n";
    auto check = [&](const std::string& kind, bool ok) {
        failures += !ok;
        std::cout << count++ << ',' << kind << ',' << ok << '\n';
    };
    while (std::getline(file, line)) {
        std::istringstream row(line);
        std::string kind, key, values[3], wanted;
        if (!(row >> kind >> key >> values[0] >> values[1] >> values[2] >> wanted)) return 2;
        Catalog data;
        for (size_t i = 0; i < 3; ++i) {
            data.push_back({pins[i].name,pins[i].revision,{{"other","distractor"}}});
            if (values[i] != "-") data.back().entries.push_back({key,values[i]});
        }
        Session session(Model::chi, access, std::move(data));
        auto sources = pins;
        bool pass = true;
        do {
            auto finding = session.groundFrom({key}, sources);
            auto status = kind == "absent" ? Status::noMatch :
                          kind == "conflict" ? Status::conflict : Status::ok;
            auto evidence = kind == "absent" ? Evidence::insufficient :
                            kind == "conflict" ? Evidence::contradiction : Evidence::reference;
            pass &= finding.status == status && finding.evidence == evidence &&
                    finding.text == (wanted == "-" ? "" : wanted);
            for (size_t i = 0; i < 3; ++i) {
                const auto hits = std::count_if(finding.citations.begin(), finding.citations.end(),
                    [&](auto& p) { return p.name == pins[i].name && p.revision == pins[i].revision; });
                pass &= hits == (values[i] == "-" ? 0 : 1);
            }
        } while (std::next_permutation(sources.begin(),sources.end(),
                  [](auto& a, auto& b) { return a.revision < b.revision; }));
        check(kind,pass);
    }
    if (count != 64) return 2;
    Session session(Model::ka, access, {{"a","r1",{{"key","value"}}},{"b","r1",{{"key","hidden"}}}});
    auto stale = session.groundFrom({"key"}, {{"a","r1"},{"b","r0"}});
    check("stale", stale.status == Status::sourceUnavailable && stale.text.empty() && stale.citations.empty());
    check("scope", session.groundFrom({"key"}, {{"a","r1"}}).text == "value");
    check("empty", session.groundFrom({"key"}, {}).status == Status::invalidInput);
    check("duplicate", session.groundFrom({"key"}, {{"a","r1"},{"a","r1"}}).status == Status::invalidInput);
    check("no_glossary", session.ground({"Hauptstadt von Italien?"}).result.status == Status::toolDenied);
    Session denied(Model::ku);
    check("denied", denied.groundFrom({"key"}, {{"a","r1"}}).status == Status::toolDenied);
    session.close();
    check("closed", session.groundFrom({"key"}, {{"a","r1"}}).status == Status::closed);
    Session malformed(Model::chi, access, {{"a","r1",{{"key","value"},{"key","other"}}}});
    check("ambiguous", malformed.groundFrom({"key"}, {{"a","r1"}}).status == Status::invalidCatalog);
    return failures ? 1 : 0;
}
