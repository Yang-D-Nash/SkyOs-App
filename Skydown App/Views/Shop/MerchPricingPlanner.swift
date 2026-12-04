import SwiftUI

struct MerchPricingPlanner: View {
    @Binding var plan: MerchPricingPlan?
    let isEuro: Bool
    let onApply: (Int64, Int64, Int64) -> Void
    private var current: MerchPricingPlan { plan ?? MerchPricingPlan() }

    var body: some View {
        Section("Preisstruktur · privat · DE / EUR / 19 %") {
            Text("Ein Stück je Bestellung. Wirtschaftliche EUR-Kosten eintragen: abziehbare Vorsteuer nicht als Kosten zählen. Bereits im Produktionspreis enthaltenes Branding nicht doppelt addieren. Unbekannt bleibt leer; bestätigte Nullkosten als 0 eingeben.")
                .font(.inter(.caption)).foregroundStyle(.secondary)
            ForEach(MerchPricingPlan.Field.allCases) { field in
                TextField(field.title, text: Binding(
                    get: { current[field] },
                    set: { value in var copy = current; copy[field] = value; plan = copy }
                ))
                .keyboardType(.decimalPad)
                .accessibilityLabel(field.title)
            }
            Text("30 % sind ein veränderbares Planungsziel, keine marktübliche oder garantierte Marge. 0 € Mindestbeitrag bedeutet kein zusätzliches festes Beitragsziel. Gebühren des teuersten angebotenen Zahlungsfalls einplanen; Kundenversand ist selbst Einnahme und Teil der Payment-Basis. USD-Kosten vorher mit tatsächlichen Umrechnungs-/Beschaffungskosten in EUR erfassen.")
                .font(.inter(.caption)).foregroundStyle(.secondary)
            TextField("Quellen, Annahmen, geprüft am", text: Binding(
                get: { current.notes }, set: { value in
                    var copy = current; copy.notes = value; copy.assumptionsReviewed = false; plan = copy
                }
            ), axis: .vertical)
            if !current.missingFields.isEmpty {
                Text("Noch offen: " + current.missingFields.map(\.title).joined(separator: ", "))
                    .font(.inter(.caption)).foregroundStyle(.secondary)
            } else if let suggested = MerchPriceCalculation.suggestedProductPrice(plan: current),
                      let q = MerchPriceCalculation.quote(productGrossMinor: suggested, plan: current) {
                if let minimum = MerchPriceCalculation.minimumProductPrice(plan: current, target: false) {
                    line("Konservative Kostendeckung Artikel brutto", minimum)
                }
                line("Preisvorschlag Artikel brutto", suggested)
                line("Kundenversand brutto", q.customerShippingMinor)
                line("Kunde zahlt insgesamt", q.totalGrossMinor)
                line("Enthaltene Umsatzsteuer · Planung", q.includedTaxMinor)
                line("Erlös netto", q.netRevenueMinor)
                line("Wirtschaftliche Kosten inkl. Versand/Reserven", q.economicCostMinor)
                line("Payment geschätzt · konservativ gerundet", q.paymentFeeMinor)
                line("Deckungsbeitrag nach Planansätzen", q.contributionMinor)
                Text("\(NSDecimalNumber(decimal: q.contributionPercent).stringValue.prefix(5)) % vom Nettoerlös. Kein endgültiger Gewinn; keine Steuer-/Belegabrechnung.")
                    .font(.inter(.caption)).foregroundStyle(.secondary)
                Toggle("Kostenansätze, teuerste Variante und Gebühren geprüft", isOn: Binding(
                    get: { current.assumptionsReviewed },
                    set: { var copy = current; copy.assumptionsReviewed = $0; plan = copy }
                ))
                Button("Planpreis und Kosten auf Piece / Varianten übernehmen") {
                    onApply(suggested, current.unitCostMinor, q.requiredBeforeReservesMinor)
                }
                .disabled(!current.assumptionsReviewed || !isEuro)
                Text("Ändert Entwurfswerte, keine Verkaufsfreigabe. Ein Preis für alle Varianten ist nur mit der teuersten Kostenkonfiguration belastbar. Lieferfähigkeit bleibt separat zu prüfen. Zahlungstarife und Versandannahmen müssen zusätzlich mit der serverseitigen Checkout-Konfiguration übereinstimmen. Die finale Speicherung erfolgt mit ‚Speichern‘.")
                    .font(.inter(.caption)).foregroundStyle(.secondary)
            } else {
                Text("Bitte Prozentsätze und Kosten prüfen. Kein sinnvoller Preisvorschlag berechenbar.")
                    .foregroundStyle(.orange)
            }
            if !isEuro { Text("Diese Planung gilt nur für EUR. Keine automatische Währungsumrechnung.") }
        }
    }

    private func line(_ title: String, _ minor: Int64) -> some View {
        LabeledContent(title, value: (Decimal(minor) / 100).formatted(.currency(code: "EUR")))
    }
}
