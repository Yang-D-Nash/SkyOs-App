import SwiftUI
struct CartCheckoutRecoveryCard: View {
    let colorScheme: ColorScheme
    @ObservedObject var store: CheckoutResumeStore
    let onRestore: () -> Void
    let onOpenOrders: () -> Void
    @Environment(\.openURL) private var openURL
    @State private var confirmationContext: String?
    @State private var closing = true
    @State private var localError: String?
    private var busy: Bool { store.checking || store.starting }
    private func text(_ key: String, _ fallback: String) -> String { AppLocalized.text(key, fallback: fallback) }
    var body: some View {
        let context = store.actionContext
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingComfortable) {
            CartRecoveryHeader(title: text("cart.resume.title", "Checkout sicher fortsetzen"),
                message: store.message ?? text("cart.resume.message", "Prüfe zuerst den Status deines gespeicherten Checkouts."),
                hint: text("cart.resume.return_hint", "Die Rückkehr aus dem Zahlungsfenster bestätigt weder Zahlung noch Stornierung."),
                busy: busy, colorScheme: colorScheme)
            if let localError { Text(localError).font(AppTypography.bodyCaption).foregroundStyle(AppColors.error(for: colorScheme)) }
            if store.pending {
                SkydownBrandActionButton(title: text(busy ? "cart.recovery.busy" : "cart.resume.check",
                    busy ? "Bitte kurz warten …" : "Zahlungsstatus prüfen"), systemImage: "arrow.clockwise",
                    accent: AppColors.accent(for: colorScheme), colorScheme: colorScheme, role: store.canRestore ? .muted : .primary,
                    isEnabled: !busy, isLoading: busy) {
                    Task { guard store.actionContext == context else { return }; await store.refresh() }
                }
            }
            if store.canRestore {
                SkydownBrandActionButton(title: text("cart.recovery.restore", "Auswahl zurückholen"), systemImage: "cart.badge.plus",
                    accent: AppColors.accent(for: colorScheme), colorScheme: colorScheme, isEnabled: !busy && !store.storageBlocked) {
                    guard store.actionContext == context else { return }; onRestore()
                }.accessibilityIdentifier("cart.checkout.recover")
            }
            if let url = store.resumeURL, !store.storageBlocked {
                SkydownBrandActionButton(title: text("cart.resume.open", "Bestehenden Checkout öffnen"), systemImage: "arrow.up.forward.square",
                    accent: AppColors.accent(for: colorScheme), colorScheme: colorScheme, role: .muted, isEnabled: !busy) {
                    guard store.actionContext == context, store.resumeURL == url else { return }
                    localError = nil
                    openURL(url) { accepted in
                        guard !accepted, store.actionContext == context, store.resumeURL == url else { return }
                        localError = text("cart.browser.open_failed", "Could not open checkout link.")
                    }
                }.accessibilityIdentifier("cart.checkout.resume")
            }
            SkydownBrandActionButton(title: text("cart.resume.orders", "Bestellungen ansehen"), systemImage: "shippingbox",
                accent: AppColors.accent(for: colorScheme), colorScheme: colorScheme,
                role: !store.pending && !store.canRestore && !busy ? .primary : .muted) {
                guard store.actionContext == context else { return }; onOpenOrders()
            }.accessibilityIdentifier("cart.checkout.orders")
            if store.canCloseUnknownRequest {
                Button(text("cart.resume.close", "Vorgang sicher schließen")) { closing = true; confirmationContext = context }
                    .font(AppTypography.buttonLabel)
                    .frame(minHeight: SkydownActionTokens.minimumTarget).disabled(busy)
            }
            if store.canRestore {
                Button(text("cart.resume.discard", "Gesicherte Auswahl verwerfen")) { closing = false; confirmationContext = context }
                    .font(AppTypography.buttonLabel)
                    .frame(minHeight: SkydownActionTokens.minimumTarget).disabled(busy || store.storageBlocked)
            }
        }
        .padding(14).skydownPanelSurface(colorScheme: colorScheme, appearance: .quiet)
        .accessibilityIdentifier("cart.checkout.recovery")
        .onChange(of: store.actionContext) { _, _ in confirmationContext = nil; localError = nil }
        .confirmationDialog(text(closing ? "cart.resume.close.title" : "cart.resume.discard.title", "Gesicherten Vorgang prüfen?"),
            isPresented: Binding(get: { confirmationContext != nil }, set: { if !$0 { confirmationContext = nil } }), titleVisibility: .visible) {
            Button(text(closing ? "cart.resume.close.confirm" : "cart.resume.discard.confirm", "Bestätigen")) {
                guard confirmationContext == store.actionContext, !busy, !store.storageBlocked else { return }
                confirmationContext = nil
                if closing { Task { guard store.actionContext == context else { return }; await store.closeUnknownRequest() } }
                else {
                    do { try store.discardRestorableSelection() }
                    catch { if store.actionContext == context { localError = text("cart.resume.discard.failed", "Nicht entfernt. Die gesicherte Auswahl bleibt erhalten. Bitte erneut prüfen.") } }
                }
            }.disabled(busy)
            Button(text("common.cancel", "Abbrechen"), role: .cancel) {}
        } message: { Text(text(closing ? "cart.resume.close.body" : "cart.resume.discard.body", "Bestehende Bestellungen und Zahlungen werden nicht storniert.")) }
    }
}
