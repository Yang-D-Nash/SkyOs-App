#include <godai/sdk.hpp>
#include "order.hpp"
#include "instructions.hpp"
#include "inference.hpp"
#include "knowledge.hpp"
#include <utility>

namespace godai::sdk {
namespace {
bool identifier(std::string_view name) {
    return !name.empty() && name.size() <= 64 &&
        name.find_first_not_of("abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789._-") == name.npos;
}
}

bool Session::validCatalog(const Catalog& catalog) {
    if (catalog.size() > 16) return false;
    for (const auto& table : catalog) {
        if (!identifier(table.name) || !identifier(table.revision) ||
            table.entries.empty() || table.entries.size() > 128) return false;
        for (const auto& other : catalog) {
            if (&other == &table) break;
            if (other.name == table.name) return false;
        }
        for (const auto& entry : table.entries) {
            const auto start = entry.key.find_first_not_of(" \r\n\t\v\f");
            if (entry.key.size() > 128 || start == entry.key.npos || entry.key[start] == '#' ||
                entry.value.size() > maxInputBytes || entry.value.find_first_not_of(" \r\n\t\v\f") == entry.value.npos ||
                !validText(entry.key) || !validText(entry.value)) return false;
            for (const auto& other : table.entries) {
                if (&other == &entry) break;
                if (other.key == entry.key) return false;
            }
        }
    }
    return true;
}

Session::Session(Model model, PrivatePermissions permissions, Catalog catalog)
    : model_(model), permissions_(permissions),
      catalog_(permissions.allowCatalog && validCatalog(catalog) ? std::move(catalog) : Catalog{}),
      catalogValid_(!permissions.allowCatalog || !catalog_.empty()) {}

ToolResult Session::run(Operation op, Request request, std::string_view table) const {
    if (closed()) return {Status::closed};
    Source source;
    switch (op) {
        case Operation::compare:
        case Operation::categories:
        case Operation::instructions:
        case Operation::fields:
        case Operation::quantity: source = Source::privateInput; break;
        case Operation::glossary: source = Source::bundledGlossary; break;
        case Operation::lookup: source = Source::localCatalog; break;
        default: return {Status::toolDenied};
    }
    if (!permissions_.permits(op, source)) return {Status::toolDenied};
    const auto status = validate(request);
    if (status != Status::ok) return {status};
    auto result = runValidated(op, request, table);
    if (op == Operation::compare && result.status == Status::noMatch)
        result.status = Status::invalidInput; // Preserve direct compare behavior.
    return result;
}

ToolResult Session::runValidated(Operation op, Request request, std::string_view table) const {
    if (closed()) return {Status::closed};
    if (op != Operation::lookup && !table.empty()) return {Status::invalidInput};

    ToolResult result{Status::ok};
    result.revision = version;
    switch (op) {
        case Operation::fields:
            result = local::fields(request.text);
            break;
        case Operation::instructions:
            result.text = local::instruction(request.text);
            result.source = "sdk/instructions";
            if (result.text.empty()) {
                result.text = local::arithmetic(request.text);
                result.source = "sdk/arithmetic";
            }
            break;
        case Operation::compare:
            result.text = godai::order(request.text);
            result.source = "native/order.hpp";
            break;
        case Operation::categories:
            result.text = godai::categories(request.text);
            result.source = "native/inference.hpp";
            break;
        case Operation::quantity:
            result.text = godai::quantity(request.text);
            result.source = "native/quantities.hpp";
            break;
        case Operation::glossary:
            result = knowledge::referenceAnswer(request.text);
            break;
        case Operation::lookup:
            if (!catalogValid_) return {Status::invalidCatalog};
            if (!identifier(table)) return {Status::invalidInput};
            for (const auto& item : catalog_) {
                if (item.name != table) continue;
                for (const auto& entry : item.entries) {
                    if (entry.key != request.text) continue;
                    result = {Status::ok, entry.value, "local/" + item.name, item.revision};
                    break;
                }
                break;
            }
            break;
        default: return {Status::toolDenied};
    }
    if (closed()) return {Status::cancelled};
    if (!result) return result;
    if (result.text.empty()) return {Status::noMatch};
    return result;
}
} // namespace godai::sdk
