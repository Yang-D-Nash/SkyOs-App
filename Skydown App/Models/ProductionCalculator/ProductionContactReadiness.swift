import Foundation

/// Contact guidance only. A ready draft is neither a server receipt nor a booking.
enum ProductionContactReadiness: Equatable {
    case name, email, consent, ready

    static func evaluate(name: String, email: String, acceptsContact: Bool) -> Self {
        if name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { return .name }
        if !isEmailValid(email) { return .email }
        return acceptsContact ? .ready : .consent
    }

    // ECMAScript WhiteSpace + LineTerminator, not ICU's broader/different \s class.
    // https://tc39.es/ecma262/multipage/ecmascript-language-lexical-grammar.html#sec-white-space
    private static let serverWhitespace = CharacterSet(charactersIn:
        "\u{0009}\u{000A}\u{000B}\u{000C}\u{000D}\u{0020}\u{00A0}\u{1680}" +
        "\u{2000}\u{2001}\u{2002}\u{2003}\u{2004}\u{2005}\u{2006}\u{2007}\u{2008}\u{2009}\u{200A}" +
        "\u{2028}\u{2029}\u{202F}\u{205F}\u{3000}\u{FEFF}")
    private static let atom = #"[^\u0009-\u000D\u0020\u00A0\u1680\u2000-\u200A\u2028\u2029\u202F\u205F\u3000\uFEFF@]"#

    /// Mirrors the existing ordinary-address server pattern; it does not verify delivery or ownership.
    static func isEmailValid(_ email: String) -> Bool {
        email.trimmingCharacters(in: serverWhitespace)
            .range(of: "^\(atom)+@\(atom)+\\.\(atom)+$", options: .regularExpression) != nil
    }
}
