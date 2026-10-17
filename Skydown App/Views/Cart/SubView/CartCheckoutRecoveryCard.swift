import SwiftUI

struct CartCheckoutRecoveryCard: View {
    let colorScheme: ColorScheme
    let onRestore: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            SkydownStatusCard(
                title: AppLocalized.text("cart.recovery.title", fallback: "Frühere Auswahl behalten"),
                message: AppLocalized.text("cart.recovery.message",
                    fallback: "Deine frühere Auswahl ist noch vorhanden. Prüfe Mengen und Varianten im aktuellen Warenkorb und hole die Auswahl dann zurück. Es wurde nichts zusammengeführt oder gelöscht."),
                systemImage: "arrow.uturn.backward.circle", accent: AppColors.accent(for: colorScheme),
                colorScheme: colorScheme)
            Button(AppLocalized.text("cart.recovery.restore", fallback: "Auswahl zurückholen"), action: onRestore)
                .frame(minHeight: SkydownLayout.minimumTouchTarget)
                .accessibilityIdentifier("cart.checkout.recover")
        }
    }
}
