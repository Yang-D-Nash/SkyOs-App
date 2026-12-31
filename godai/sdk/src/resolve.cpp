#include <godai/sdk.hpp>
#include <utility>

namespace godai::sdk {
namespace {
Evidence classify(Operation op, const ToolResult& hit) {
    if (op == Operation::fields) return hit.source == "sdk/missing" ? Evidence::insufficient : Evidence::derived;
    if (op == Operation::instructions) return hit.source == "sdk/arithmetic" ? Evidence::calculated : Evidence::derived;
    const auto& text = hit.text;
    if (op == Operation::lookup || op == Operation::glossary) return Evidence::reference;
    if (op == Operation::quantity) {
        if (text == "Es wird mehr entnommen, als vorhanden ist." || text == "More removed than available.")
            return Evidence::contradiction;
        return Evidence::calculated;
    }
    if (text == "unknown" || text == "unbekannt") return Evidence::insufficient;
    if (text == "contradiction" || text == "Widerspruch") return Evidence::contradiction;
    return Evidence::derived;
}
}

Resolution Session::ground(Request request) const {
    auto hit = run(Operation::glossary, request);
    const auto evidence = hit ? Evidence::reference :
        hit.status == Status::noMatch ? Evidence::insufficient : Evidence::none;
    return {std::move(hit), evidence};
}

Finding Session::groundFrom(Request request, const std::vector<SourcePin>& selected) const {
    if (closed()) return {Status::closed};
    if (!permissions_.permits(Operation::lookup, Source::localCatalog)) return {Status::toolDenied};
    const auto status = validate(request);
    if (status != Status::ok) return {status};
    if (!catalogValid_) return {Status::invalidCatalog};
    if (selected.empty() || selected.size() > 16 || request.text.size() > 128)
        return {Status::invalidInput};

    Finding answer{Status::noMatch, Evidence::insufficient};
    for (size_t i = 0; i < selected.size(); ++i) {
        const auto& pin = selected[i];
        if (pin.name.empty() || pin.revision.empty() || pin.name.size() > 64 || pin.revision.size() > 64)
            return {Status::invalidInput};
        for (size_t j = 0; j < i; ++j)
            if (selected[j].name == pin.name) return {Status::invalidInput};
        const Table* source = nullptr;
        for (const auto& table : catalog_)
            if (table.name == pin.name && table.revision == pin.revision) { source = &table; break; }
        if (!source) return {Status::sourceUnavailable}; // Never release a partial answer.
        for (const auto& entry : source->entries) {
            if (entry.key != request.text) continue;
            answer.citations.push_back(pin);
            if (answer.status == Status::noMatch) {
                answer.status = Status::ok;
                answer.evidence = Evidence::reference;
                answer.text = entry.value;
            } else if (answer.status == Status::ok && answer.text != entry.value) {
                answer.status = Status::conflict;
                answer.evidence = Evidence::contradiction;
                answer.text.clear();
            }
            break;
        }
    }
    if (closed()) return {Status::cancelled};
    return answer;
}

Resolution Session::resolve(Request request, std::string_view table) const {
    const auto status = validate(request);
    if (status != Status::ok) return {{status}};
    if (!table.empty()) {
        if (!permissions_.permits(Operation::lookup, Source::localCatalog)) return {{Status::toolDenied}};
        auto hit = runValidated(Operation::lookup, request, table);
        const auto evidence = hit ? Evidence::reference : Evidence::none;
        return {std::move(hit), evidence};
    }

    // A structured data request cannot fall through to inference without permission.
    auto record = request.text;
    record.remove_prefix(record.find_first_not_of(" \r\n\t\v\f"));
    if (record.substr(0, 6) == "Daten:" || record.substr(0, 5) == "Data:") {
        if (!permissions_.permits(Operation::fields, Source::privateInput)) return {{Status::toolDenied}};
        auto hit = runValidated(Operation::fields, {record}, {});
        if (hit.status == Status::noMatch) return {{Status::invalidInput}};
        const auto evidence = hit ? classify(Operation::fields, hit) : Evidence::none;
        return {std::move(hit), evidence};
    }
    // Direct tasks precede the native rules. A logical unknown or conflict is a final result.
    bool enabled = permissions_.allowFields;
    for (auto op : {Operation::instructions, Operation::compare, Operation::categories, Operation::quantity, Operation::glossary}) {
        const auto source = op == Operation::glossary ? Source::bundledGlossary : Source::privateInput;
        if (!permissions_.permits(op, source)) continue;
        enabled = true;
        auto hit = runValidated(op, request, {});
        if (hit.status == Status::noMatch) continue;
        const auto evidence = hit ? classify(op, hit) : Evidence::none;
        return {std::move(hit), evidence};
    }
    if (closed()) return {{Status::cancelled}};
    return {{enabled ? Status::noMatch : Status::toolDenied}};
}
} // namespace godai::sdk
