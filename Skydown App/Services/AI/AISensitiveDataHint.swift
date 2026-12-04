import Foundation

/// Erkennt im Entwurf grob, ob jemand Bank-/Kartendaten oder ein Passwort in den KI-Chat tippt (Owner 04.12.2026).
/// Nur ein Hinweis im Gerät, kein Blockieren und kein Versand: der Text verlässt das Gerät dafür nicht.
/// Gleiche Regeln wie Android `AiSensitiveDataHint`.
enum AISensitiveDataHint: Equatable {
    case bank
    case secret

    private static let iban = try! NSRegularExpression(
        pattern: #"\b[A-Z]{2}\d{2}(?:[ ]?[A-Z0-9]{4}){3,7}(?:[ ]?[A-Z0-9]{1,3})?\b"#, options: [.caseInsensitive])
    private static let cardCandidate = try! NSRegularExpression(pattern: #"(?<!\d)(?:\d[ -]?){12,18}\d(?!\d)"#)
    private static let secretPattern = try! NSRegularExpression(
        pattern: #"\b(passwort|password|kennwort|pin|tan|api[- ]?key|zugangscode)\b\s*(?::|=|ist|is)\s*\S{3,}"#,
        options: [.caseInsensitive])

    static func detect(in text: String) -> AISensitiveDataHint? {
        guard text.count >= 6 else { return nil }
        let range = NSRange(text.startIndex..., in: text)
        if secretPattern.firstMatch(in: text, range: range) != nil { return .secret }
        if iban.firstMatch(in: text, range: range) != nil { return .bank }
        for match in cardCandidate.matches(in: text, range: range) {
            guard let swiftRange = Range(match.range, in: text) else { continue }
            let digits = text[swiftRange].compactMap(\.wholeNumberValue)
            if (13...19).contains(digits.count), luhnValid(digits) { return .bank }
        }
        return nil
    }

    static func luhnValid(_ digits: [Int]) -> Bool {
        var sum = 0
        for (index, digit) in digits.reversed().enumerated() {
            if index % 2 == 1 {
                let doubled = digit * 2
                sum += doubled > 9 ? doubled - 9 : doubled
            } else {
                sum += digit
            }
        }
        return sum % 10 == 0
    }
}
