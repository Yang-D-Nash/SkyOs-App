import SwiftUI

struct MerchFinancialSummaryCard: View {
    let financials: [MerchCatalogAdminStore.OrderFinancialSummary]
    private var paid: [MerchCatalogAdminStore.OrderFinancialSummary] {
        financials.filter { $0.status == "calculated" && $0.paymentStatus == "confirmed" }
    }
    private var currencies: [String] { Array(Set(paid.map(\.currency))).sorted() }

    var body: some View {
        Section(AppLocalized.text("shop.merch_financial_views.full_overview_without_search", fallback: "Gesamtübersicht · ohne Suchfilter")) {
            ForEach(currencies, id: \.self) { currency in
                let orders = paid.filter { $0.currency == currency }
                LabeledContent(AppLocalized.format("shop.merch_financial_views.gross_revenue", fallback: "Umsatz brutto (%@)", "\(currency)"), value: orders.reduce(0) { $0 + $1.grossRevenue }.formatted(.currency(code: currency)))
                LabeledContent(AppLocalized.format("shop.merch_financial_views.included_vat", fallback: "Enthaltene MwSt. (%@)", "\(currency)"), value: orders.reduce(0) { $0 + $1.includedTax }.formatted(.currency(code: currency)))
                LabeledContent(AppLocalized.format("shop.merch_financial_views.estimated_contribution_margin", fallback: "Geschätzter Deckungsbeitrag (%@)", "\(currency)"), value: orders.reduce(0) { $0 + $1.contributionMargin }.formatted(.currency(code: currency)))
            }
            if paid.isEmpty { Text(AppLocalized.text("shop.merch_financial_views.no_calculated_paid_orders", fallback: "Noch keine kalkulierten, bezahlten Bestellungen.")).foregroundStyle(.secondary) }
            if financials.contains(where: { $0.paymentStatus == "confirmed" && $0.status != "calculated" }) {
                Label(AppLocalized.text("shop.merch_financial_views.at_least_one_order", fallback: "Mindestens eine Bestellung hat unvollständige Kostendaten."), systemImage: "exclamationmark.triangle.fill")
                    .font(.inter(.caption)).foregroundStyle(.orange)
            }
            Text(AppLocalized.text("shop.merch_financial_views.only_complete_calculated_and", fallback: "Nur vollständige, kalkulierte und bestätigte Zahlungssnapshots. Gebühren und Lieferantenversand sind Schätzwerte, keine endgültige Abrechnung. Erstattungen, tatsächliche Lieferantenbelege und weitere Betriebskosten müssen separat abgeglichen werden. Keine Steuererklärung oder Gewinnermittlung."))
                .font(.inter(.caption)).foregroundStyle(.secondary)
        }
    }
}

struct MerchFinancialRow: View {
    let financial: MerchCatalogAdminStore.OrderFinancialSummary
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(financial.id).font(.inter(.caption).monospaced()).lineLimit(1)
                Spacer()
                Text(financial.paymentStatus == "confirmed" ? "bezahlt" : financial.paymentStatus)
                    .font(.inter(.caption2).weight(.semibold)).foregroundStyle(.secondary)
                Text(financial.status == "calculated" ? financial.contributionMargin.formatted(.currency(code: financial.currency)) : "Kalkulation offen")
                    .font(.inter(.headline)).foregroundStyle(financial.contributionMargin >= 0 ? .green : .red)
            }
            Text(financial.createdAt, format: .dateTime.day().month().year().hour().minute())
                .font(.inter(.caption2)).foregroundStyle(.secondary)
            if financial.status == "calculated" {
            Text(AppLocalized.format("shop.merch_financial_views.gross_vat_goods_payment", fallback: "Brutto %1$@ · MwSt. %2$@ · Ware %3$@ · Payment geschätzt %4$@ · Versand geschätzt %5$@", "\(financial.grossRevenue.formatted(.currency(code: financial.currency)))", "\(financial.includedTax.formatted(.currency(code: financial.currency)))", "\(financial.productCost.formatted(.currency(code: financial.currency)))", "\(financial.paymentFee.formatted(.currency(code: financial.currency)))", "\(financial.fulfillmentShippingCost.formatted(.currency(code: financial.currency)))"))
                .font(.inter(.caption)).foregroundStyle(.secondary)
            } else {
                Text(AppLocalized.text("shop.merch_financial_views.cost_data_is_missing", fallback: "Kostendaten fehlen oder sind noch nicht vollständig kalkuliert. Kein belastbarer Deckungsbeitrag."))
                    .font(.inter(.caption)).foregroundStyle(.secondary)
            }
        }
    }
}
