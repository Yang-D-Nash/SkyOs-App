import SwiftUI

struct DirectOrderRecoveryCard: View {
    @EnvironmentObject private var cart: CartViewModel
    @EnvironmentObject private var auth: AuthManager
    let onOpenOrders: () -> Void
    @Environment(\.colorScheme) private var scheme
    @State private var confirming = false
    @State private var requestID: UUID?
    var body: some View {
        let epoch = auth.currentSessionIdentity
        if let summary = cart.directRecoverySummary {
            SkydownSectionCard(title: "Gesicherte Bestellanfrage", colorScheme: scheme) {
                Text(summary).fixedSize(horizontal: false, vertical: true)
                Text(cart.directRecoveryMessage ?? "Diese ursprüngliche Anfrage ist noch gesichert. Fortsetzen verwendet dieselbe Vorgangs-ID, nicht eine neue Bestellung.")
                    .font(AppTypography.bodyCaption)
                SkydownBrandActionButton(title: "Gesicherte Anfrage fortsetzen", systemImage: "arrow.clockwise",
                    accent: AppColors.accent(for: scheme), colorScheme: scheme,
                    isEnabled: cart.directRecoveryCanResume, isLoading: cart.directRecoveryBusy) {
                    requestID = cart.directRecoveryRequestID; confirming = true
                }
                Button("Sicherung erneut laden") { cart.refreshDirectOrderRecovery() }.disabled(cart.directRecoveryBusy)
                Button("Bestellungen ansehen", action: onOpenOrders)
            }
            .confirmationDialog("Ursprüngliche Bestellanfrage fortsetzen?", isPresented: $confirming, titleVisibility: .visible) {
                Button("Ursprüngliche Anfrage senden") {
                    if let requestID { Task { await cart.resumeDirectOrder(expectedRequestID: requestID, expectedEpoch: epoch) } }
                }
                Button("Abbrechen", role: .cancel) {}
            } message: {
                Text("Ist sie noch nicht angenommen, kann dadurch die oben gezeigte Bestellung angelegt werden. Es gelten die gesicherten Angaben oben, nicht zwischenzeitliche Formularänderungen. Das ist keine Zahlungsbestätigung. Deine aktuelle Auswahl wird nur bei eindeutiger Zuordnung abgeschlossen.")
            }
            .onChange(of: cart.directRecoveryRequestID) { _, _ in confirming = false }
        }
    }
}
