import SwiftUI

struct DirectChatDeliveryNotice: View {
    let text: String
    let busy: Bool
    let onRetry: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(AppLocalized.text("chat.composer.unconfirmed", fallback: "Delivery not confirmed"))
                .font(.subheadline.weight(.semibold))
            Text(text).font(.caption).lineLimit(2)
            Button(AppLocalized.text("chat.composer.retry_delivery", fallback: "Retry delivery"),
                   systemImage: "arrow.clockwise", action: onRetry)
                .frame(minHeight: DirectChatComposerTokens.hitSize)
                .disabled(busy)
                .accessibilityIdentifier("chat.message.retry")
        }
        .padding(.horizontal, 12)
    }
}
