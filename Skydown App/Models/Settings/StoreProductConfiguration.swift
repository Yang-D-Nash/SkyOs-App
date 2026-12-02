import Foundation
import CoreFoundation

/// Editable public references only. No secrets, prices, entitlements or store verification.
struct StoreProductConfiguration: Equatable {
    static let fields = ["creatorPriceId", "studioPriceId", "iosCreatorProductId", "iosStudioProductId", "iosAppAppleId", "androidCreatorProductId", "androidStudioProductId", "iosCreatorYearlyProductId", "iosStudioYearlyProductId", "androidCreatorYearlyProductId", "androidStudioYearlyProductId"]
    static let labels = ["Creator Price ID", "Studio Price ID", "iOS Creator · monatlich", "iOS Studio · monatlich", "Apple App ID", "Android Creator · monatlich", "Android Studio · monatlich", "iOS Creator · jährlich (optional)", "iOS Studio · jährlich (optional)", "Android Creator · jährlich (optional)", "Android Studio · jährlich (optional)"]
    var enabled = false
    var values: [String: String] = [:]
    static func decode(_ data: [String: Any]) throws -> Self {
        func invalid() -> NSError { NSError(domain: "StoreProductConfiguration", code: 422, userInfo: [NSLocalizedDescriptionKey: "Unbekanntes Abo-Konfigurationsformat. Nicht überschreiben."]) }
        if let value = data["enabled"] {
            guard let number = value as? NSNumber, CFGetTypeID(number) == CFBooleanGetTypeID() else { throw invalid() }
        }
        var values: [String: String] = [:]
        for key in fields {
            if let text = data[key] as? String { values[key] = text }
            else if key == "iosAppAppleId", let number = data[key] as? NSNumber, CFGetTypeID(number) != CFBooleanGetTypeID() { values[key] = number.stringValue }
            else if data[key] != nil { throw invalid() }
            else { values[key] = "" }
        }
        return .init(enabled: data["enabled"] as? Bool ?? false, values: values)
    }
    var normalized: Self { Self(enabled: enabled, values: Dictionary(uniqueKeysWithValues: Self.fields.map { ($0, (values[$0] ?? "").trimmingCharacters(in: .whitespacesAndNewlines)) })) }
    var issue: String? {
        let draft = normalized
        for key in Self.fields {
            let value = draft.values[key] ?? ""
            if value.isEmpty { continue }
            let allowed = value.utf8.allSatisfy { (48...57).contains($0) || (65...90).contains($0) || (97...122).contains($0) || [45, 46, 95].contains($0) }
            if value.utf8.count > 200 || !allowed { return "Kennungen: höchstens 200 ASCII-Zeichen, ohne Leerzeichen oder URLs." }
            if key == "iosAppAppleId", !value.utf8.allSatisfy({ (48...57).contains($0) }) || value.allSatisfy({ $0 == "0" }) { return "Apple App ID muss eine positive Ziffernfolge sein." }
            if key.hasSuffix("PriceId"), !value.hasPrefix("price_") || value.count <= 6 { return "Stripe-Preiskennungen müssen mit price_ beginnen." }
        }
        if draft.enabled && Self.fields.prefix(5).contains(where: { (draft.values[$0] ?? "").isEmpty }) {
            return "Vor Freigabe Stripe-Price-IDs, iOS-Produkt-IDs und Apple App ID eintragen."
        }
        for pair in [["creatorPriceId", "studioPriceId"], ["iosCreatorProductId", "iosStudioProductId"], ["androidCreatorProductId", "androidStudioProductId"], ["iosCreatorYearlyProductId", "iosStudioYearlyProductId"], ["androidCreatorYearlyProductId", "androidStudioYearlyProductId"]] {
            if let value = draft.values[pair[0]], !value.isEmpty, value == draft.values[pair[1]] { return "Creator und Studio benötigen unterschiedliche Kennungen." }
        }
        let iosIDs = Self.fields.filter { $0.hasPrefix("ios") && $0 != "iosAppAppleId" }.compactMap { draft.values[$0] }.filter { !$0.isEmpty }
        if Set(iosIDs).count != iosIDs.count { return "Jede iOS-Laufzeit benötigt eine eigene Produktkennung." }
        let creatorIDs = Set(["androidCreatorProductId", "androidCreatorYearlyProductId"].compactMap { draft.values[$0] }.filter { !$0.isEmpty })
        let studioIDs = Set(["androidStudioProductId", "androidStudioYearlyProductId"].compactMap { draft.values[$0] }.filter { !$0.isEmpty })
        if !creatorIDs.isDisjoint(with: studioIDs) { return "Eine Android-Kennung darf nicht zu zwei Plänen gehören." }
        return nil
    }
}

struct StoreProductConfigurationSnapshot { let draft: StoreProductConfiguration; let token: String }
@MainActor protocol StoreProductConfigurationServing {
    func load() async throws -> StoreProductConfigurationSnapshot
    func save(_ draft: StoreProductConfiguration, expectedToken: String) async throws
}
