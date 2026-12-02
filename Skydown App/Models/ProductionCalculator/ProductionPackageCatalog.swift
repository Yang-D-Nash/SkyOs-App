import Foundation

struct ProductionPackageCatalog: Decodable {
    let stand: String
    let hinweis: String
    let bereiche: [Group]
    let inJedemPaket: [Condition]
    let anfrage: Inquiry

    struct Group: Decodable {
        let bereich: String
        let gruppe: String
        let pakete: [Package]
    }

    struct Condition: Decodable {
        let titel: String
        let text: String
    }

    struct Inquiry: Decodable {
        let immer: [String]
        let vorOrt: [String]
        let aufDistanz: [String]
    }

    struct Package: Decodable, Identifiable {
        let id: String
        let name: String
        let ab: Bool
        let preis: Int?
        let steuer: String
        let umfang: String
        let lieferung: String
        let korrekturen: String
        let hinweis: String

        var amount: String {
            guard let preis else { return "auf Anfrage" }
            return preis.formatted(.number.locale(Locale(identifier: "de_DE"))) + " €"
        }
    }

    static func load() -> Self? {
        guard let url = Bundle.main.url(forResource: "production-packages", withExtension: "json"),
              let data = try? Data(contentsOf: url) else { return nil }
        return try? JSONDecoder().decode(Self.self, from: data)
    }
}
