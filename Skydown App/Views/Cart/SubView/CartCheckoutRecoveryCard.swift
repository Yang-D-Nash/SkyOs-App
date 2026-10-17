import SwiftUI

struct CartCheckoutRecoveryCard: View {
    let colorScheme: ColorScheme
    @ObservedObject var store: CheckoutResumeStore
    let onRestore: () -> Void
    let onOpenOrders: () -> Void
    @Environment(\.openURL) private var openURL

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            SkydownStatusCard(
                title: AppLocalized.text("cart.resume.title", fallback: "Checkout sicher fortsetzen"),
                message: store.message ?? AppLocalized.text("cart.resume.message", fallback: "Prüfe zuerst den Status deiner früheren Bestellung."),
                systemImage: "arrow.uturn.backward.circle", accent: AppColors.accent(for: colorScheme),
                colorScheme: colorScheme)
            if store.pending {
                Button { Task { await store.refresh() } } label: {
                    Label(store.checking ? "Status wird geprüft …" : "Zahlungsstatus prüfen", systemImage: "arrow.clockwise")
                }
                .frame(minHeight: SkydownLayout.minimumTouchTarget).disabled(store.checking)
            }
            if store.canRestore {
                Button(AppLocalized.text("cart.recovery.restore", fallback: "Auswahl zurückholen"), action: onRestore)
                    .frame(minHeight: SkydownLayout.minimumTouchTarget)
                    .accessibilityIdentifier("cart.checkout.recover")
            }
            if let url = store.resumeURL, !store.storageBlocked {
                Button("Bestehenden Checkout öffnen", systemImage: "arrow.up.forward.square") { openURL(url) }
                    .frame(minHeight: SkydownLayout.minimumTouchTarget)
            }
            Button("Bestellungen ansehen", systemImage: "shippingbox", action: onOpenOrders)
                .frame(minHeight: SkydownLayout.minimumTouchTarget)
        }
    }
}
