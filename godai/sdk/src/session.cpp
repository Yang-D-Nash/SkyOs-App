#include <godai/sdk.hpp>
#include <utility>

namespace godai::sdk {
// Reject embedded NUL, overlong sequences, surrogates and values above U+10FFFF.
bool Session::validText(std::string_view s) noexcept {
    while (!s.empty()) {
        const auto first = static_cast<unsigned char>(s.front());
        s.remove_prefix(1);
        if (!first) return false;
        if (first < 0x80) continue;
        if (first < 0xc2 || first > 0xf4) return false;
        const unsigned count = first < 0xe0 ? 1 : first < 0xf0 ? 2 : 3;
        if (s.size() < count) return false;
        const auto next = static_cast<unsigned char>(s.front());
        if ((first == 0xe0 && next < 0xa0) || (first == 0xed && next >= 0xa0) ||
            (first == 0xf0 && next < 0x90) || (first == 0xf4 && next >= 0x90)) return false;
        for (unsigned i = 0; i < count; ++i)
            if ((s[i] & 0xc0) != 0x80) return false;
        s.remove_prefix(count);
    }
    return true;
}

Status Session::validate(Request request) const noexcept {
    if (closed()) return Status::closed;
    if (model_ != Model::chi && model_ != Model::ka && model_ != Model::ku)
        return Status::invalidModel;
    const auto text = request.text;
    if (text.size() > maxInputBytes) return Status::inputLimit;
    const auto start = text.find_first_not_of(" \r\n\t\v\f");
    if (start == text.npos || text[start] == '#' || !validText(text)) return Status::invalidInput;
    return Status::ok;
}

Response Session::compare(Request request) const {
    auto result = run(Operation::compare, request);
    return {result.status, std::move(result.text)};
}
} // namespace godai::sdk
