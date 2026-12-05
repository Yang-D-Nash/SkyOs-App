import SwiftUI

struct MerchRetailPriceProposalSection: View {
    let proposal: MerchRetailPriceProposal
    let variantCount: Int
    let onApply: () -> Void
    @State private var confirmsReplacement = false

    private var formattedPrice: String {
        (Decimal(proposal.grossMinor) / 100).formatted(.currency(code: proposal.currency))
    }

    var body: some View {
        Section(AppLocalized.text("shop.merch_retail_price_proposal_section.price_suggestion_collection", fallback: "Preisvorschlag · Kollektion")) {
            LabeledContent(AppLocalized.text("shop.merch_retail_price_proposal_section.item_price_incl_vat", fallback: "Artikelpreis inkl. MwSt."), value: formattedPrice)
            Text(proposal.isOwnerApproved ? "Preis vom Owner bestätigt." : "Neuer Planungsvorschlag – Kostenbasis und Varianten noch prüfen.")
                .font(.inter(.caption)).foregroundStyle(proposal.isOwnerApproved ? Color.secondary : Color.orange)
            Text(AppLocalized.format("shop.merch_retail_price_proposal_section.price_tier_from_shipping", fallback: "Preisstaffel vom %@. Versand wird im Checkout separat berechnet. Dieser Vorschlag ändert keine Versandtarife.", "\(proposal.plannedOn)"))
                .font(.inter(.caption)).foregroundStyle(.secondary)
            Button(AppLocalized.format("shop.merch_retail_price_proposal_section.apply_price_to_piece", fallback: "Preis auf Piece und %@ Varianten übernehmen", "\(variantCount)")) {
                confirmsReplacement = true
            }
            Text(AppLocalized.text("shop.merch_retail_price_proposal_section.replaces_the_previous_prices", fallback: "Ersetzt die bisherigen Preise im geöffneten Entwurf. Einkaufskosten, Mindest-Deckungsbeitrag und Verfügbarkeit bleiben unverändert. Anschließend oben speichern. Keine bestätigte Gewinnkalkulation oder Verkaufsfreigabe."))
                .font(.inter(.caption)).foregroundStyle(.secondary)
        }
        .confirmationDialog(AppLocalized.text("shop.merch_retail_price_proposal_section.replace_draft_prices", fallback: "Entwurfspreise ersetzen?"), isPresented: $confirmsReplacement, titleVisibility: .visible) {
            Button(AppLocalized.format("shop.merch_retail_price_proposal_section.apply_to_all", fallback: "%@ auf alle übernehmen", "\(formattedPrice)")) { onApply() }
            Button(AppLocalized.text("common.cancel", fallback: "Abbrechen"), role: .cancel) {}
        } message: {
            Text(AppLocalized.format("shop.merch_retail_price_proposal_section.the_base_price_and", fallback: "Basispreis und alle %@ Variantenpreise werden durch denselben EUR-Bruttopreis ersetzt. Größenaufschläge werden dabei überschrieben. Erst Speichern schreibt die Änderung in den Katalog.", "\(variantCount)"))
        }
    }
}
