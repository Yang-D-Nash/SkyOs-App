import SwiftUI

/// A bounded status row, not a blocking screen or a fabricated loading percentage.
struct DirectChatConnectionStatus: View {
    let loading: Bool
    var detail: String? = nil
    var onRetry: (() -> Void)? = nil
    @Environment(\.colorScheme) private var scheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 10) {
                SkydownLottieAccent(kind: loading ? .pending : .attention,
                    tint: loading ? AppColors.accent(for: scheme) : AppColors.error(for: scheme))
                    .frame(width: 20, height: 20).transition(.identity).accessibilityHidden(true)
                    .transaction { $0.animation = nil }
                Text(AppLocalized.text(loading ? "chat.connection.connecting" : "chat.connection.unavailable",
                    fallback: loading ? "Connecting…" : "Check connection"))
                    .font(.subheadline.weight(.medium)).contentTransition(.opacity).fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
            }
            if let detail, !detail.isEmpty {
                Text(detail).font(.footnote).foregroundStyle(AppColors.secondaryText(for: scheme))
                    .fixedSize(horizontal: false, vertical: true)
            }
            if !loading, let onRetry {
                Button(AppLocalized.text("common.retry", fallback: "Retry"), action: onRetry)
                    .frame(minHeight: SkydownLayout.minimumTouchTarget)
            }
        }
        .frame(maxWidth: .infinity, minHeight: SkydownLayout.minimumTouchTarget, alignment: .leading)
        .foregroundStyle(AppColors.text(for: scheme))
        .animation(reduceMotion ? nil : SkydownMotion.statusTransition, value: loading)
        .animation(reduceMotion ? nil : SkydownMotion.statusTransition, value: detail)
        .accessibilityIdentifier("chat.connection.status")
    }
}
