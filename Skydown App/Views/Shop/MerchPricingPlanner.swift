import SwiftUI

struct MerchPricingPlanner: View {
    @Binding var plan: MerchPricingPlan?
    let isEuro: Bool
    let onApply: (Int64, Int64, Int64) -> Void
    private var current: MerchPricingPlan { plan ?? MerchPricingPlan() }

    var body: some View {
        Section(AppLocalized.text("shop.merch_pricing_planner.price_structure_private_de", fallback: "Preisstruktur · privat · DE / EUR / 19 %")) {
            Text(AppLocalized.text("shop.merch_pricing_planner.one_piece_per_order", fallback: "Ein Stück je Bestellung. Wirtschaftliche EUR-Kosten eintragen: abziehbare Vorsteuer nicht als Kosten zählen. Bereits im Produktionspreis enthaltenes Branding nicht doppelt addieren. Unbekannt bleibt leer; bestätigte Nullkosten als 0 eingeben."))
                .font(.inter(.caption)).foregroundStyle(.secondary)
            ForEach(MerchPricingPlan.Field.allCases) { field in
                TextField(field.title, text: Binding(
                    get: { current[field] },
                    set: { value in var copy = current; copy[field] = value; plan = copy }
                ))
                .keyboardType(.decimalPad)
                .accessibilityLabel(field.title)
            }
            Text(AppLocalized.text("shop.merch_pricing_planner.30_is_an_adjustable", fallback: "30 % sind ein veränderbares Planungsziel, keine marktübliche oder garantierte Marge. 0 € Mindestbeitrag bedeutet kein zusätzliches festes Beitragsziel. Gebühren des teuersten angebotenen Zahlungsfalls einplanen; Kundenversand ist selbst Einnahme und Teil der Payment-Basis. USD-Kosten vorher mit tatsächlichen Umrechnungs-/Beschaffungskosten in EUR erfassen."))
                .font(.inter(.caption)).foregroundStyle(.secondary)
            TextField(AppLocalized.text("shop.merch_pricing_planner.sources_assumptions_checked_on", fallback: "Quellen, Annahmen, geprüft am"), text: Binding(
                get: { current.notes }, set: { value in
                    var copy = current; copy.notes = value; copy.assumptionsReviewed = false; plan = copy
                }
            ), axis: .vertical)
            if !current.missingFields.isEmpty {
                Text(AppLocalized.text("shop.merch_pricing_planner.still_open", fallback: "Noch offen: ") + current.missingFields.map(\.title).joined(separator: ", "))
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
                Text(AppLocalized.format("shop.merch_pricing_planner.of_net_revenue_not", fallback: "%@ %% vom Nettoerlös. Kein endgültiger Gewinn; keine Steuer-/Belegabrechnung.", "\(NSDecimalNumber(decimal: q.contributionPercent).stringValue.prefix(5))"))
                    .font(.inter(.caption)).foregroundStyle(.secondary)
                Toggle(AppLocalized.text("shop.merch_pricing_planner.cost_assumptions_most_expensive", fallback: "Kostenansätze, teuerste Variante und Gebühren geprüft"), isOn: Binding(
                    get: { current.assumptionsReviewed },
                    set: { var copy = current; copy.assumptionsReviewed = $0; plan = copy }
                ))
                Button(AppLocalized.text("shop.merch_pricing_planner.apply_planned_price_and", fallback: "Planpreis und Kosten auf Piece / Varianten übernehmen")) {
                    onApply(suggested, current.unitCostMinor, q.requiredBeforeReservesMinor)
                }
                .disabled(!current.assumptionsReviewed || !isEuro)
                Text(AppLocalized.text("shop.merch_pricing_planner.changes_draft_values_not", fallback: "Ändert Entwurfswerte, keine Verkaufsfreigabe. Ein Preis für alle Varianten ist nur mit der teuersten Kostenkonfiguration belastbar. Lieferfähigkeit bleibt separat zu prüfen. Zahlungstarife und Versandannahmen müssen zusätzlich mit der serverseitigen Checkout-Konfiguration übereinstimmen. Die finale Speicherung erfolgt mit ‚Speichern‘."))
                    .font(.inter(.caption)).foregroundStyle(.secondary)
            } else {
                Text(AppLocalized.text("shop.merch_pricing_planner.please_check_percentages_and", fallback: "Bitte Prozentsätze und Kosten prüfen. Kein sinnvoller Preisvorschlag berechenbar."))
                    .foregroundStyle(.orange)
            }
            if !isEuro { Text(AppLocalized.text("shop.merch_pricing_planner.this_planning_only_applies", fallback: "Diese Planung gilt nur für EUR. Keine automatische Währungsumrechnung.")) }
        }
    }

    private func line(_ title: String, _ minor: Int64) -> some View {
        LabeledContent(title, value: (Decimal(minor) / 100).formatted(.currency(code: "EUR")))
    }
}
