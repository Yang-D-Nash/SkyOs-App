import Foundation

/// Input convenience only; the server remains authoritative for identity and permissions.
enum DirectChatRecipient {
    static func normalized(_ input: String) -> String {
        let value = input.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        return value.hasPrefix("@") ? String(value.dropFirst()) : value
    }
    static func issue(_ input: String, ownHandle: String?) -> String? {
        let value = normalized(input)
        guard value.range(of: "^[a-z0-9][a-z0-9_]{3,23}$", options: .regularExpression) != nil else {
            return "4–24 Zeichen: a–z, 0–9 und Unterstrich. Beginne mit einem Buchstaben oder einer Zahl."
        }
        if let ownHandle, value == normalized(ownHandle) { return "Das ist dein eigener Chatname. Gib den Chatnamen deines Kontakts ein." }
        return nil
    }
}
