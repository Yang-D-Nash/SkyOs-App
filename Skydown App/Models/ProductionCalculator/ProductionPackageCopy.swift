import Foundation

/// Display-only copy. The unlocalized catalog owns prices, routes, IDs and request payloads.
struct ProductionPackageCopy {
    private struct Resource: Decodable {
        let version: String
        let locales: [String: [String: String]]
    }

    private static let resource: Resource? = {
        guard let url = Bundle.main.url(forResource: "production-package-copy", withExtension: "json"),
              let data = try? Data(contentsOf: url) else { return nil }
        return try? JSONDecoder().decode(Resource.self, from: data)
    }()

    private let words: [String: String]
    let version: String?
    let locale: Locale

    init(locale: Locale, languageCode: String = AppLocalized.languageCode) {
        let language = Locale(identifier: languageCode).language.languageCode?.identifier ?? "en"
        self.locale = locale.language.languageCode?.identifier == language ? locale : Locale(identifier: language)
        let resource = Self.resource
        version = resource?.version
        words = resource?.locales[language] ?? resource?.locales["en"] ?? [
            "loadError": "Could not load packages",
            "loadBody": "Nothing was sent. Close and reopen this screen.",
            "close": "Close",
        ]
    }

    subscript(key: String) -> String { words[key] ?? "" }

    func format(_ key: String, _ value: String) -> String {
        self[key].replacingOccurrences(of: "{value}", with: value)
    }
}
