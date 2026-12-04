import SwiftUI

struct MerchVariantReleaseSection: View {
    let product: MerchandiseItem
    let onEnable: () -> Void
    let onDisable: () -> Void
    @State private var confirmsRelease = false

    var body: some View {
        Section("Varianten gemeinsam freigeben") {
            Text("\(product.variants.filter(\.availableForSale).count) von \(product.variants.count) Varianten freigegeben")
                .font(.inter(.subheadline).weight(.semibold))
            ForEach(product.adminVariantReleaseIssues, id: \.self) { issue in
                Label(issue, systemImage: "exclamationmark.circle").font(.inter(.caption))
            }
            Button("Alle geprüften Varianten freigeben") { confirmsRelease = true }
                .disabled(!product.adminVariantReleaseIssues.isEmpty)
            Button("Alle Varianten sperren", role: .destructive, action: onDisable)
                .disabled(product.variants.isEmpty)
            Text("Ändert nur den Entwurf. Anschließend speichern. Piece-Sichtbarkeit, Verfügbarkeit, Kategorie und Hauptschalter werden nicht automatisch geändert.")
                .font(.inter(.caption)).foregroundStyle(.secondary)
        }
        .confirmationDialog("Alle Varianten freigeben?", isPresented: $confirmsRelease, titleVisibility: .visible) {
            Button("Lieferfähigkeit geprüft – freigeben") {
                guard product.adminVariantReleaseIssues.isEmpty else { return }
                onEnable()
            }
            Button("Abbrechen", role: .cancel) {}
        } message: {
            Text("Bestätige, dass du alle \(product.variants.count) Größen-/Farbkombinationen liefern kannst und die Preise/Kosten geprüft hast. Das ist keine automatische Lieferanten-Bestandsprüfung.")
        }
    }
}
