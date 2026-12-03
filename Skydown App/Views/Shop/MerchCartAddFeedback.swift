import SwiftUI
import UIKit

/// Post-add feedback, never an extra purchase or pre-add confirmation step.
struct MerchCartAddFeedback: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var confirmationPolicy = MerchCartConfirmationPolicy()
    @State private var addedPop = false
    let state: MerchCartAddState
    let colorScheme: ColorScheme
    let onContinueShopping: () -> Void
    let onGoToCart: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
        switch state {
        case .idle, .adding:
            EmptyView()
        case .added:
            VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingPill) {
                HStack(spacing: SkydownLayout.stackSpacingMicro) {
                    SkydownLottieAccent(kind: .confirmation, tint: AppColors.accent(for: colorScheme),
                        active: confirmationPolicy.allowsAnimation(isAdded: true))
                        .frame(width: 20, height: 20)
                    Text(AppLocalized.text("shop.cart.add.success.title", fallback: "Im Warenkorb"))
                        .font(AppTypography.listTitle)
                        .foregroundStyle(AppColors.accent(for: colorScheme))
                }
                Text(AppLocalized.text("shop.cart.add.success.detail",
                     fallback: "Deine Auswahl ist gespeichert. Bezahlt wird erst im Checkout."))
                    .font(AppTypography.bodyCaption)
                    .foregroundStyle(AppColors.secondaryText(for: colorScheme))
                    .fixedSize(horizontal: false, vertical: true)
                VStack(spacing: SkydownLayout.stackSpacingPill) {
                    SkydownBrandActionButton(
                        title: AppLocalized.text("shop.cart.add.action.open_cart", fallback: "Zum Warenkorb"),
                        systemImage: "cart", accent: AppColors.accent(for: colorScheme),
                        colorScheme: colorScheme, verticalPadding: 12, action: onGoToCart)
                    SkydownBrandActionButton(
                        title: AppLocalized.text("shop.cart.add.action.continue", fallback: "Weiter stöbern"),
                        accent: AppColors.accent(for: colorScheme), colorScheme: colorScheme,
                        role: .muted, verticalPadding: 12, action: onContinueShopping)
                }
            }
            .accessibilityElement(children: .contain)
            .accessibilityIdentifier("shop.cart.add.success")
            // Phase 4: der Erfolg ist ein eigener Moment – kurzes Auftauchen mit Feder, nur nach echtem Hinzufügen.
            .scaleEffect(addedPop && !reduceMotion ? 1 : (reduceMotion ? 1 : 0.94), anchor: .top)
            .opacity(addedPop || reduceMotion ? 1 : 0)
            .onAppear {
                withAnimation(reduceMotion ? nil : .spring(response: 0.38, dampingFraction: 0.68)) { addedPop = true }
            }
            .onDisappear { addedPop = false }
            .transition(.identity)
        case .failed(let message):
            VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingMicro) {
                HStack(spacing: SkydownLayout.stackSpacingMicro) {
                    SkydownLottieAccent(kind: .attention, tint: AppColors.error(for: colorScheme))
                        .frame(width: 20, height: 20)
                    Text(AppLocalized.text("shop.cart.add.failure.title", fallback: "Nicht hinzugefügt"))
                        .font(AppTypography.listTitle)
                }
                Text(message).font(AppTypography.bodyCaption).fixedSize(horizontal: false, vertical: true)
                SkydownBrandActionButton(
                    title: AppLocalized.text("shop.cart.add.action.open_cart", fallback: "Zum Warenkorb"),
                    systemImage: "cart", accent: AppColors.accent(for: colorScheme),
                    colorScheme: colorScheme, role: .muted, verticalPadding: 12, action: onGoToCart)
            }
            .foregroundStyle(AppColors.error(for: colorScheme))
            .accessibilityElement(children: .contain)
            .accessibilityIdentifier("shop.cart.add.failure")
            .transition(.identity)
        }
        }
        .animation(reduceMotion ? nil : SkydownMotion.statusTransition, value: state)
        .transition(.identity)
        .onAppear { confirmationPolicy.appear(isAdded: state == .added) }
        .onDisappear { confirmationPolicy.disappear() }
        .onChange(of: state) { _, next in
            confirmationPolicy.observe(isAdded: next == .added)
            if next == .added { SkydownHaptics.notification(.success) }
            guard UIAccessibility.isVoiceOverRunning else { return }
            switch next {
            case .added:
                UIAccessibility.post(notification: .announcement, argument:
                    AppLocalized.text("shop.cart.add.success.detail", fallback: "Im Warenkorb. Noch keine Zahlung."))
            case .failed(let message):
                UIAccessibility.post(notification: .announcement, argument: message)
            case .idle, .adding: break
            }
        }
    }
}

extension MerchCartAddFailure {
    var userMessage: String {
        switch self {
        case .stateChanged:
            AppLocalized.text("shop.cart.add.state_changed",
                fallback: "Shop oder Konto wurde aktualisiert. Deine Auswahl bleibt erhalten. Bitte prüfe den Status.")
        case .unavailable:
            AppLocalized.text("shop.selection.add_failed",
                fallback: "Nicht hinzugefügt. Bitte prüfe deine Auswahl und die Menge im Warenkorb.")
        case .quantityLimit:
            AppLocalized.text("shop.cart.add.quantity_limit",
                fallback: "Maximal 10 Stück je Variante. Deine bisherige Auswahl bleibt erhalten.")
        case .capacityLimit:
            AppLocalized.text("shop.cart.add.capacity_limit",
                fallback: "Maximal 100 Varianten im Warenkorb. Bitte prüfe deine bisherige Auswahl.")
        case .storage:
            AppLocalized.text("shop.cart.add.storage_error",
                fallback: "Die Auswahl konnte nicht sicher gespeichert werden. Dein bisheriger Warenkorb bleibt erhalten. Bitte erneut versuchen.")
        case .priceChanged:
            AppLocalized.text("shop.cart.add.price_changed",
                fallback: "Der Preis dieser Variante hat sich geändert. Öffne den Warenkorb und entferne den alten Eintrag, bevor du die Variante zum aktuellen Preis neu hinzufügst. Nichts wurde geändert.")
        case .selection(let message): message
        }
    }
}
