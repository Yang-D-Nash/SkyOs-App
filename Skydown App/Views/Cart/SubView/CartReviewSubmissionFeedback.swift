import SwiftUI
import UIKit

/// Honest pending/unknown feedback. Never asserts payment or starts a retry.
struct CartReviewSubmissionFeedback: View {
    let isSubmitting: Bool
    let requiresReview: Bool
    let colorScheme: ColorScheme

    var body: some View {
        if isSubmitting || requiresReview {
            HStack(alignment: .top, spacing: SkydownLayout.stackSpacingCompact) {
                SkydownLottieAccent(kind: isSubmitting ? .pending : .attention,
                    tint: AppColors.accent(for: colorScheme), active: isSubmitting)
                    .frame(width: 20, height: 20).accessibilityHidden(true)
                VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingMicro) {
                    Text(AppLocalized.text(isSubmitting ? "cart.review.preparing" : "cart.review.status_check",
                        fallback: isSubmitting ? "Preparing…" : "Check the current status"))
                        .font(AppTypography.listTitle)
                    Text(AppLocalized.text(isSubmitting ? "cart.review.pending_detail" : "cart.review.incomplete_detail",
                        fallback: "Return to the cart and check the status before confirming again."))
                        .font(AppTypography.bodyCaption).foregroundStyle(AppColors.secondaryText(for: colorScheme))
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .accessibilityElement(children: .combine)
            .accessibilityIdentifier("cart.checkout.review.status")
            .onAppear { if requiresReview { announceStatusCheck() } }
            .onChange(of: requiresReview) { _, value in if value { announceStatusCheck() } }
        }
    }

    private func announceStatusCheck() {
        guard UIAccessibility.isVoiceOverRunning else { return }
        UIAccessibility.post(notification: .announcement, argument:
            AppLocalized.text("cart.review.incomplete_detail", fallback: "Check your orders before confirming again."))
    }
}
