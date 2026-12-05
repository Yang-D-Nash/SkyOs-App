import Foundation

enum AppLocalized {
    static func text(_ key: String, fallback: String) -> String {
        NSLocalizedString(key, tableName: nil, bundle: .main, value: fallback, comment: "")
    }

    /// Localized format string with %@ / %1$@ placeholders; arguments are already rendered text.
    static func format(_ key: String, fallback: String, _ arguments: String...) -> String {
        String(format: text(key, fallback: fallback), arguments: arguments)
    }
}
