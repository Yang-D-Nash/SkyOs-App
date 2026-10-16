import Foundation

/// Private owner planning data. Never encode this into a customer product document.
struct MerchPricingPlan: Codable, Equatable {
    enum Field: String, CaseIterable, Identifiable {
        case production, branding, procurement, digitization, supplierShipping
        case reserve, operatingAllowance, paymentPercent, paymentFixed, customerShipping
        case targetPercent, minimumContribution
        var id: String { rawValue }
        var title: String {
            switch self {
            case .production: "Produktion inkl. Druck/Stick · €"
            case .branding: "Zusätzliches Branding · €"
            case .procurement: "Nicht abziehbare Abgaben / FX / Beschaffung · €"
            case .digitization: "Anteil einmaliger Digitalisierung · €"
            case .supplierShipping: "POD-Versand für ein Stück · €"
            case .reserve: "Retouren-/Ersatzreserve · €"
            case .operatingAllowance: "Betriebskostenanteil / Handling · €"
            case .paymentPercent: "Payment-Kosten · % vom Gesamtbrutto"
            case .paymentFixed: "Payment-Fixgebühr je Bestellung · €"
            case .customerShipping: "Kundenversand brutto · €"
            case .targetPercent: "Ziel-Deckungsbeitrag · % vom Nettoerlös"
            case .minimumContribution: "Mindestens Deckungsbeitrag · €"
            }
        }
    }

    var inputs: [String: String] = [Field.targetPercent.rawValue: "30", Field.minimumContribution.rawValue: "0"]
    var assumptionsReviewed = false
    var notes = ""

    subscript(_ field: Field) -> String {
        get { inputs[field.rawValue] ?? "" }
        set { inputs[field.rawValue] = newValue; assumptionsReviewed = false }
    }

    var missingFields: [Field] { Field.allCases.filter { minorUnits(self[$0]) == nil } }
    var canCalculate: Bool {
        missingFields.isEmpty && (minorUnits(self[.targetPercent]) ?? 10_000) < 10_000
            && (minorUnits(self[.paymentPercent]) ?? 10_000) < 10_000
    }
    var isSafeToStore: Bool {
        inputs.count <= Field.allCases.count && notes.count <= 2000 &&
            inputs.allSatisfy { Field(rawValue: $0.key) != nil && $0.value.count <= 40 }
    }

    var unitCostMinor: Int64 { sum([.production, .branding, .procurement, .digitization]) }
    var reservesMinor: Int64 { sum([.reserve, .operatingAllowance]) }
    var economicCostMinor: Int64 { unitCostMinor + reservesMinor + amount(.supplierShipping) }
    func amount(_ field: Field) -> Int64 { minorUnits(self[field]) ?? 0 }
    private func sum(_ fields: [Field]) -> Int64 { fields.reduce(0) { $0 + amount($1) } }

    static func text(minor: Int64) -> String {
        "\(minor / 100).\(String(format: "%02lld", minor % 100))"
    }

    private func minorUnits(_ text: String) -> Int64? {
        let value = text.trimmingCharacters(in: .whitespacesAndNewlines).replacingOccurrences(of: ",", with: ".")
        guard value.range(of: #"^[0-9]{1,6}(\.[0-9]{1,2})?$"#, options: .regularExpression) != nil,
              let decimal = Decimal(string: value, locale: Locale(identifier: "en_US_POSIX")),
              decimal >= 0, decimal <= 100_000 else { return nil }
        return NSDecimalNumber(decimal: decimal * 100).int64Value
    }
}
