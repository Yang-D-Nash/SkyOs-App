import SwiftUI

/// Native supplied-value review. The cart owner retains submission and current-account checks.
struct CartCheckoutConfirmSheet: View {
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    let colorScheme: ColorScheme
    let items: [CartItem]
    let totalPrice: Double
    let isHostedCheckout: Bool
    let isZeroCostOrder: Bool
    let isSubmitting: Bool
    let onCancel: () -> Void
    let onConfirm: () -> Void

    private var totalQuantity: Int {
        items.reduce(0) { $0 + $1.quantity }
    }

    private var summaryItems: [CartItem] {
        Array(items.prefix(3))
    }

    var body: some View {
        NavigationStack {
            ScrollView {
            VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingComfortable) {
            VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingDense) {
                Text(
                    isZeroCostOrder
                        ? "Fuer diesen 0-EUR-Testartikel wird die Bestellung direkt bestaetigt."
                        : (isHostedCheckout ? "Du wirst danach sicher zum Checkout weitergeleitet." : "Danach uebermitteln wir deine Bestellung sicher an das Team.")
                )
                    .font(.footnote)
                    .foregroundColor(AppColors.secondaryText(for: colorScheme))
            }

            VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingPill) {
                HStack {
                    Text("\(items.count) Artikel")
                    Spacer()
                    Text("\(totalQuantity)x Gesamtmenge")
                }
                .font(.caption.weight(.semibold))
                .foregroundColor(AppColors.secondaryText(for: colorScheme))

                ForEach(summaryItems) { item in
                    let itemLayout = dynamicTypeSize.isAccessibilitySize
                        ? AnyLayout(VStackLayout(alignment: .leading, spacing: 6))
                        : AnyLayout(HStackLayout(alignment: .top, spacing: 8))
                    itemLayout {
                        Text(item.item.name)
                            .font(.subheadline.weight(.semibold))
                            .foregroundColor(AppColors.text(for: colorScheme))
                            .lineLimit(dynamicTypeSize.isAccessibilitySize ? nil : 2)
                            .fixedSize(horizontal: false, vertical: true)
                        if !dynamicTypeSize.isAccessibilitySize { Spacer(minLength: 8) }
                        Text("x\(item.quantity) · \(String(format: "EUR %.2f", item.effectiveUnitPrice * Double(item.quantity)))")
                            .font(.caption.weight(.semibold))
                            .foregroundColor(AppColors.secondaryText(for: colorScheme))
                    }
                }

                if items.count > summaryItems.count {
                    Text("+\(items.count - summaryItems.count) weitere Artikel")
                        .font(.caption)
                        .foregroundColor(AppColors.secondaryText(for: colorScheme))
                }

                Divider()
                    .overlay(AppColors.accent(for: colorScheme).opacity(0.12))

                HStack {
                    Text("Gesamt")
                        .font(.subheadline.weight(.bold))
                        .foregroundColor(AppColors.text(for: colorScheme))
                    Spacer()
                    Text(String(format: "EUR %.2f", totalPrice))
                        .font(.headline.weight(.bold))
                        .foregroundColor(AppColors.accent(for: colorScheme))
                }
            }
            .padding(14)
            .background(AppColors.secondaryBackground(for: colorScheme))
            .overlay(
                RoundedRectangle(cornerRadius: SkydownLayout.denseRadius, style: .continuous)
                    .stroke(AppColors.accent(for: colorScheme).opacity(0.12), lineWidth: 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: SkydownLayout.denseRadius, style: .continuous))

            Text(AppLocalized.text("cart.confirm.safety_hint", fallback: "Secure flow, clear feedback, and support when needed."))
                .font(.caption.weight(.medium))
                .foregroundColor(AppColors.secondaryText(for: colorScheme))

            let actionLayout = dynamicTypeSize.isAccessibilitySize
                ? AnyLayout(VStackLayout(spacing: 12))
                : AnyLayout(HStackLayout(spacing: 12))
            actionLayout {
                SkydownBrandActionButton(
                    title: AppLocalized.text("common.cancel", fallback: "Cancel"),
                    accent: AppColors.accent(for: colorScheme),
                    colorScheme: colorScheme,
                    role: .muted,
                    isEnabled: !isSubmitting,
                    font: .subheadline.weight(.semibold),
                    cornerRadius: SkydownLayout.denseRadius,
                    verticalPadding: 14,
                    expandToFullWidth: true,
                    action: onCancel
                )
                .frame(maxWidth: .infinity, alignment: .leading)

                SkydownBrandActionButton(
                    title: isZeroCostOrder
                        ? "Bestellung bestaetigen"
                        : (isHostedCheckout ? "Sicher fortfahren" : "Bestellung senden"),
                    accent: AppColors.accent(for: colorScheme),
                    colorScheme: colorScheme,
                    isLoading: isSubmitting,
                    font: .subheadline.weight(.bold),
                    cornerRadius: SkydownLayout.denseRadius,
                    verticalPadding: 14,
                    expandToFullWidth: true,
                    action: onConfirm
                )
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            }
            .padding(.horizontal, 20)
            .padding(.top, 20)
            .padding(.bottom, SkydownLayout.cardPadding)
            }
            .background(AppColors.cardBackground(for: colorScheme))
            .navigationTitle(AppLocalized.text("cart.confirm.title", fallback: "Confirm order"))
            .navigationBarTitleDisplayMode(.inline)
            .skydownNavigationChrome(colorScheme: colorScheme)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    SkydownBrandActionButton(
                        title: AppLocalized.text("common.done", fallback: "Done"),
                        accent: AppColors.accent(for: colorScheme),
                        colorScheme: colorScheme,
                        role: .muted,
                        isEnabled: !isSubmitting,
                        font: .subheadline.weight(.semibold),
                        cornerRadius: SkydownLayout.denseRadius,
                        verticalPadding: 8,
                        expandToFullWidth: false,
                        action: onCancel
                    )
                }
            }
        }
    }
}
