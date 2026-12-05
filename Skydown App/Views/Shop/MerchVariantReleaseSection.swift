import SwiftUI

struct MerchVariantReleaseSection: View {
    let product: MerchandiseItem
    let onEnable: () -> Void
    let onDisable: () -> Void
    @State private var confirmsRelease = false

    var body: some View {
        Section(AppLocalized.text("shop.merch_variant_release_section.release_variants_together", fallback: "Varianten gemeinsam freigeben")) {
            Text(AppLocalized.format("shop.merch_variant_release_section.of_variants_released", fallback: "%1$@ von %2$@ Varianten freigegeben", "\(product.variants.filter(\.availableForSale).count)", "\(product.variants.count)"))
                .font(.inter(.subheadline).weight(.semibold))
            ForEach(product.adminVariantReleaseIssues, id: \.self) { issue in
                Label(issue, systemImage: "exclamationmark.circle").font(.inter(.caption))
            }
            Button(AppLocalized.text("shop.merch_variant_release_section.release_all_checked_variants", fallback: "Alle geprüften Varianten freigeben")) { confirmsRelease = true }
                .disabled(!product.adminVariantReleaseIssues.isEmpty)
            Button(AppLocalized.text("shop.merch_variant_release_section.lock_all_variants", fallback: "Alle Varianten sperren"), role: .destructive, action: onDisable)
                .disabled(product.variants.isEmpty)
            Text(AppLocalized.text("shop.merch_variant_release_section.only_changes_the_draft", fallback: "Ändert nur den Entwurf. Anschließend speichern. Piece-Sichtbarkeit, Verfügbarkeit, Kategorie und Hauptschalter werden nicht automatisch geändert."))
                .font(.inter(.caption)).foregroundStyle(.secondary)
        }
        .confirmationDialog(AppLocalized.text("shop.merch_variant_release_section.release_all_variants", fallback: "Alle Varianten freigeben?"), isPresented: $confirmsRelease, titleVisibility: .visible) {
            Button(AppLocalized.text("shop.merch_variant_release_section.deliverability_checked_release", fallback: "Lieferfähigkeit geprüft – freigeben")) {
                guard product.adminVariantReleaseIssues.isEmpty else { return }
                onEnable()
            }
            Button(AppLocalized.text("common.cancel", fallback: "Abbrechen"), role: .cancel) {}
        } message: {
            Text(AppLocalized.format("shop.merch_variant_release_section.confirm_that_you_can", fallback: "Bestätige, dass du alle %@ Größen-/Farbkombinationen liefern kannst und die Preise/Kosten geprüft hast. Das ist keine automatische Lieferanten-Bestandsprüfung.", "\(product.variants.count)"))
        }
    }
}
