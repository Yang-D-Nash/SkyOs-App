import SwiftUI

struct DirectOrderRecoveryCard: View {
    @EnvironmentObject private var cart: CartViewModel
    @EnvironmentObject private var auth: AuthManager
    let onOpenOrders: () -> Void
    @Environment(\.colorScheme) private var scheme
    @State private var confirming = false
    @State private var requestID: UUID?
    private func text(_ key: String, _ fallback: String) -> String { AppLocalized.text(key, fallback: fallback) }
    var body: some View {
        let epoch = auth.currentSessionIdentity
        if let summary = cart.directRecoverySummary {
            VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingCompact) {
                CartRecoveryHeader(title: text("cart.direct_recovery.title", "Saved order request"), message: summary,
                    hint: cart.directRecoveryMessage ?? text("cart.direct_recovery.hint", "Continuing reuses the original request ID, not a new order."),
                    busy: cart.directRecoveryBusy, colorScheme: scheme)
                SkydownBrandActionButton(title: text(cart.directRecoveryBusy ? "cart.recovery.busy" : "cart.direct_recovery.resume", "Continue saved request"), systemImage: "arrow.clockwise",
                    accent: AppColors.accent(for: scheme), colorScheme: scheme,
                    isEnabled: cart.directRecoveryCanResume, isLoading: cart.directRecoveryBusy) {
                    requestID = cart.directRecoveryRequestID; confirming = true
                }
                SkydownBrandActionButton(title: text("cart.resume.orders", "View orders"), systemImage: "shippingbox",
                    accent: AppColors.accent(for: scheme), colorScheme: scheme, role: .muted, action: onOpenOrders)
                Button(text("cart.direct_recovery.reload", "Reload saved request")) { cart.refreshDirectOrderRecovery() }
                    .font(AppTypography.buttonLabel).frame(minHeight: SkydownActionTokens.minimumTarget).disabled(cart.directRecoveryBusy)
            }
            .padding(14).skydownPanelSurface(colorScheme: scheme, appearance: .quiet)
            .accessibilityIdentifier("cart.direct.recovery")
            .confirmationDialog(text("cart.direct_recovery.confirm.title", "Continue the original order request?"), isPresented: $confirming, titleVisibility: .visible) {
                Button(text("cart.direct_recovery.confirm.action", "Send original request")) {
                    if let requestID { Task { await cart.resumeDirectOrder(expectedRequestID: requestID, expectedEpoch: epoch) } }
                }.disabled(cart.directRecoveryBusy || !cart.directRecoveryCanResume)
                Button(text("common.cancel", "Cancel"), role: .cancel) {}
            } message: {
                Text(text("cart.direct_recovery.confirm.body", "This can create the shown order if it has not been accepted yet. The saved details and original request ID are used. This is not payment confirmation."))
            }
            .onChange(of: cart.directRecoveryRequestID) { _, _ in confirming = false }
        }
    }
}
