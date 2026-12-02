import SwiftUI

/// Values and callbacks only. The cart owner retains review validation and submission.
struct CartCheckoutConfirmSheet: View {
    @State private var submittedDisplay: CartReviewDisplay?
    let colorScheme: ColorScheme
    let items: [CartItem]
    let totalPrice: Double
    let customer: String
    let address: String
    let payment: String
    let isHostedCheckout: Bool
    let isZeroCostOrder: Bool
    let isSubmitting: Bool
    let requiresReview: Bool
    let onCancel: () -> Void
    let onConfirm: () -> Void

    private var display: CartReviewDisplay {
        submittedDisplay ?? CartReviewDisplay(items: items, totalPrice: totalPrice, customer: customer,
            address: address, payment: payment, hosted: isHostedCheckout, zeroCost: isZeroCostOrder)
    }
    private var continuesToPayment: Bool { display.hosted && !display.zeroCost }
    private var confirmTitle: String {
        AppLocalized.text(continuesToPayment ? "cart.review.proceed" : "cart.review.submit",
            fallback: continuesToPayment ? "Continue to payment" : "Confirm order")
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingComfortable) {
                    SkydownCinemaHorizon(colorScheme: colorScheme, world: .shop)
                    Text(AppLocalized.text(continuesToPayment ? "cart.review.hint.hosted" : "cart.review.hint.direct",
                        fallback: "Check your selection and details before continuing."))
                        .font(AppTypography.bodyCaption).foregroundStyle(AppColors.secondaryText(for: colorScheme))
                        .fixedSize(horizontal: false, vertical: true)
                    SkydownSectionCard(title: AppLocalized.text("cart.review.selection", fallback: "Your selection"), colorScheme: colorScheme) {
                        CartCheckoutReviewItems(items: display.items, colorScheme: colorScheme)
                    }
                    reviewDetail("cart.review.contact", fallback: "Contact details", value: display.customer)
                    reviewDetail("cart.review.address", fallback: "Delivery address", value: display.address)
                    reviewDetail("cart.review.payment", fallback: "Payment method", value: display.payment)
                    VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingPill) {
                        Text(AppLocalized.text("cart.review.total", fallback: "Total")).font(AppTypography.bodyCaption)
                        Text(display.totalPrice.formatted(.currency(code: "EUR")))
                            .font(AppTypography.primaryAction).monospacedDigit()
                            .foregroundStyle(AppColors.accent(for: colorScheme))
                        Text(AppLocalized.text("cart.review.safety", fallback: "Payment status appears in your orders."))
                            .font(AppTypography.bodyCaption).foregroundStyle(AppColors.secondaryText(for: colorScheme))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    CartReviewSubmissionFeedback(isSubmitting: isSubmitting, requiresReview: requiresReview, colorScheme: colorScheme)
                    if !requiresReview {
                    SkydownBrandActionButton(
                        title: isSubmitting ? AppLocalized.text("cart.review.preparing", fallback: "Preparing…") : confirmTitle,
                        accent: AppColors.accent(for: colorScheme), colorScheme: colorScheme,
                        isEnabled: !isSubmitting, isLoading: isSubmitting,
                        font: AppTypography.primaryAction, verticalPadding: 14, action: {
                            guard !isSubmitting, !requiresReview else { return }
                            submittedDisplay = display
                            onConfirm()
                        })
                        .accessibilityIdentifier("cart.checkout.review.confirm")
                    }
                    SkydownBrandActionButton(
                        title: AppLocalized.text("cart.review.back", fallback: "Back to cart"),
                        accent: AppColors.accent(for: colorScheme), colorScheme: colorScheme,
                        role: .muted, isEnabled: !isSubmitting,
                        font: AppTypography.buttonLabel, verticalPadding: 12, action: onCancel)
                        .accessibilityIdentifier("cart.checkout.review.back")
                }
                .padding(20)
                .accessibilityIdentifier("cart.checkout.review")
            }
            .background {
                AppColors.primaryBackground(for: colorScheme)
                    .overlay { SkydownAtmosphereBackdrop(colorScheme: colorScheme, world: .shop) }
                    .ignoresSafeArea()
            }
            .navigationTitle(AppLocalized.text("cart.review.title", fallback: "Review order"))
            .navigationBarTitleDisplayMode(.inline)
            .skydownNavigationChrome(colorScheme: colorScheme)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    SkydownToolbarAction(title: AppLocalized.text("cart.review.back", fallback: "Back to cart"),
                        systemImage: "xmark", isEnabled: !isSubmitting, prefersIconOnly: true, action: onCancel)
                }
            }
        }
    }

    private func reviewDetail(_ key: String, fallback: String, value: String) -> some View {
        SkydownSectionCard(title: AppLocalized.text(key, fallback: fallback), colorScheme: colorScheme) {
            Text(value).font(AppTypography.body).foregroundStyle(AppColors.text(for: colorScheme))
                .fixedSize(horizontal: false, vertical: true).textSelection(.enabled)
        }
    }
}

/// Stabilizes only visible values during reservation. Never authorizes submission.
private struct CartReviewDisplay {
    let items: [CartItem]
    let totalPrice: Double
    let customer: String
    let address: String
    let payment: String
    let hosted: Bool
    let zeroCost: Bool
}
