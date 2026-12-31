import Foundation

/// SKYDOWN is a host of the local guide, not a dependency of the Godai module.
enum GodaiPublicGuide {
    private struct Resource: Decodable {
        struct Film: Decodable { let title, credits: String; let aliases: [String] }
        struct Topic: Decodable { let label, facts: String; let aliases: [String] }
        let brand: String
        let films: [Film]
        let topics: [Topic]
        let groupAliases: [String: [String]]
        let sectionAliases: [String: [String]]
    }
    private typealias Fact = GodaiGuideIndex.Fact
    private static let unavailable = NSLocalizedString("godai.local.unavailable", comment: "")
    private static let index: GodaiGuideIndex? = {
        guard let url = Bundle.main.url(forResource: "godai-public-works", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let resource = try? JSONDecoder().decode(Resource.self, from: data),
              let brand = resource.topics.first(where: { $0.label == resource.brand }) else { return nil }

        let films = resource.films.map { Fact(aliases: [$0.title] + $0.aliases, answer: $0.title + " · " + $0.credits) }
        let topics = resource.topics.map { topic in
            let aliases = topic.label == resource.brand ? topic.aliases : [topic.label] + topic.aliases
            return Fact(aliases: aliases, answer: topic.facts)
        }
        var shortcuts = ["#skydown": brand.facts, "#films": films.map(\.answer).joined(separator: "\n\n"),
                         "#music_video": unavailable, "#services": unavailable, "#prices": unavailable]
        var groups: [Fact] = []
        var packages: [Fact] = []
        let copy = ProductionPackageCopy(locale: .current)
        if let catalog = ProductionPackageCatalog.load(), catalog.stand == copy.version {
            var prices: [String] = []
            var services: [String] = []
            let footer = "\n\n" + copy["notice"] + " · " + catalog.stand
            for group in catalog.bereiche {
                guard let id = group.pakete.first?.id else { continue }
                let title = copy["group." + id]
                services.append("• " + title)
                var details: [String] = []
                for item in group.pakete {
                    let key = "package." + item.id
                    let name = copy[key + ".name"]
                    let headline = "\(name) · \(price(item, copy))"
                    prices.append(headline)
                    let text = [headline, copy[key + ".delivery"], copy[key + ".scope"], copy[key + ".note"]]
                        .filter { !$0.isEmpty }.joined(separator: "\n")
                    packages.append(Fact(aliases: [name, item.name, item.id], answer: text + footer))
                    details.append(text)
                }
                let result = title + "\n\n" + details.joined(separator: "\n\n") + footer
                if id == "mv-essentials" { shortcuts["#music_video"] = result }
                let aliases = [title, group.gruppe] + (resource.groupAliases[id] ?? [])
                groups.append(Fact(aliases: aliases, answer: result))
            }
            shortcuts["#prices"] = prices.joined(separator: "\n") + footer
            shortcuts["#services"] = copy["heroBody"] + "\n\n" + services.joined(separator: "\n")
        }
        return GodaiGuideIndex(shortcuts: shortcuts, sections: resource.sectionAliases,
                               packages: packages, groups: groups, films: films, topics: topics, unknown: unavailable)
    }()

    static func answer(_ question: String) -> String? {
        guard let index else { return unavailable }
        return index.answer(question)
    }

    private static func price(_ item: ProductionPackageCatalog.Package, _ copy: ProductionPackageCopy) -> String {
        guard let amount = item.preis else { return copy["onRequest"] }
        let value = amount.formatted(.number.locale(copy.locale)) + "\u{00a0}€"
        return (item.ab ? copy["from"] + " " : "") + value + " " + copy[item.steuer == "brutto" ? "gross" : "net"]
    }
}
