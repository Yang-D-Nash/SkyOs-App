import SwiftUI

struct MerchFinancialSummaryCard: View {
    let financials: [MerchCatalogAdminStore.OrderFinancialSummary]
    private var paid: [MerchCatalogAdminStore.OrderFinancialSummary] {
        financials.filter { $0.status == "calculated" && $0.paymentStatus == "confirmed" }
    }
    private var currencies: [String] { Array(Set(paid.map(\.currency))).sorted() }

    var body: some View {
        Section("Gesamtübersicht · ohne Suchfilter") {
            ForEach(currencies, id: \.self) { currency in
                let orders = paid.filter { $0.currency == currency }
                LabeledContent("Umsatz brutto (\(currency))", value: orders.reduce(0) { $0 + $1.grossRevenue }.formatted(.currency(code: currency)))
                LabeledContent("Enthaltene MwSt. (\(currency))", value: orders.reduce(0) { $0 + $1.includedTax }.formatted(.currency(code: currency)))
                LabeledContent("Geschätzter Deckungsbeitrag (\(currency))", value: orders.reduce(0) { $0 + $1.contributionMargin }.formatted(.currency(code: currency)))
            }
            if paid.isEmpty { Text("Noch keine kalkulierten, bezahlten Bestellungen.").foregroundStyle(.secondary) }
            if financials.contains(where: { $0.paymentStatus == "confirmed" && $0.status != "calculated" }) {
                Label("Mindestens eine Bestellung hat unvollständige Kostendaten.", systemImage: "exclamationmark.triangle.fill")
                    .font(.inter(.caption)).foregroundStyle(.orange)
            }
            Text("Nur vollständige, kalkulierte und bestätigte Zahlungssnapshots. Gebühren und Lieferantenversand sind Schätzwerte, keine endgültige Abrechnung. Erstattungen, tatsächliche Lieferantenbelege und weitere Betriebskosten müssen separat abgeglichen werden. Keine Steuererklärung oder Gewinnermittlung.")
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
            Text("Brutto \(financial.grossRevenue.formatted(.currency(code: financial.currency))) · MwSt. \(financial.includedTax.formatted(.currency(code: financial.currency))) · Ware \(financial.productCost.formatted(.currency(code: financial.currency))) · Payment geschätzt \(financial.paymentFee.formatted(.currency(code: financial.currency))) · Versand geschätzt \(financial.fulfillmentShippingCost.formatted(.currency(code: financial.currency)))")
                .font(.inter(.caption)).foregroundStyle(.secondary)
            } else {
                Text("Kostendaten fehlen oder sind noch nicht vollständig kalkuliert. Kein belastbarer Deckungsbeitrag.")
                    .font(.inter(.caption)).foregroundStyle(.secondary)
            }
        }
    }
}
