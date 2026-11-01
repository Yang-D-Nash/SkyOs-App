import SwiftUI
import UIKit

/// Post-add feedback, never an extra purchase or pre-add confirmation step.
struct MerchCartAddFeedback: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let state: MerchCartAddState
    let colorScheme: ColorScheme
    let onContinueShopping: () -> Void
    let onGoToCart: () -> Void

    var body: some View {
        Group {
        switch state {
        case .idle, .adding:
            EmptyView()
        case .added:
            VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingPill) {
                Label(AppLocalized.text("shop.cart.add.success.title", fallback: "Im Warenkorb"),
                      systemImage: "checkmark.circle.fill")
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(AppColors.accent(for: colorScheme))
                Text(AppLocalized.text("shop.cart.add.success.detail",
                     fallback: "Deine Auswahl ist gespeichert. Bezahlt wird erst im Checkout."))
                    .font(.caption)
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
            .transition(.identity)
        case .failed(let message):
            VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingMicro) {
                Label(AppLocalized.text("shop.cart.add.failure.title", fallback: "Nicht hinzugefügt"),
                      systemImage: "exclamationmark.circle")
                    .font(.subheadline.weight(.bold))
                Text(message).font(.caption).fixedSize(horizontal: false, vertical: true)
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
        .onChange(of: state) { _, next in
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
        case .selection(let message): message
        }
    }
}
