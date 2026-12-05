import SwiftUI

struct DirectChatMessageBubble: View {
    let message: DirectChatMessage
    let peerName: String
    let startsDay: Bool
    var highlighted = false
    @Environment(\.colorScheme) private var scheme
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var copyFeedbackID: UUID?

    var body: some View {
        VStack(spacing: 14) {
            if startsDay {
                Text(message.sentAt, format: .dateTime.day().month(.wide).year())
                    .font(.caption.weight(.medium)).foregroundStyle(AppColors.secondaryText(for: scheme))
                    .padding(.horizontal, 12).padding(.vertical, 6)
                    .background(AppColors.secondaryBackground(for: scheme), in: Capsule())
                    .frame(maxWidth: .infinity)
            }
            HStack {
                if message.own { Spacer(minLength: typeSize.isAccessibilitySize ? 12 : 40) }
                VStack(alignment: .trailing, spacing: 6) {
                    Text(message.text).font(AppTypography.body).foregroundStyle(AppColors.text(for: scheme))
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityLabel("\(message.own ? "Du" : peerName): \(message.text)")
                        .accessibilityValue("\(message.sentAt.formatted(date: .abbreviated, time: .shortened))\(highlighted ? ", Ausgewählter Suchtreffer" : "")")
                    HStack(spacing: 4) {
                        if copyFeedbackID != nil {
                            Label(AppLocalized.text("share.text_copied", fallback: "Text copied"), systemImage: "doc.on.doc")
                                .font(.caption2.weight(.semibold))
                                .accessibilityHidden(true)
                        } else {
                            Text(message.sentAt, format: .dateTime.hour().minute())
                                .font(.caption2.monospacedDigit())
                        }
                        if message.own {
                            Image(systemName: "checkmark").font(.caption2.weight(.semibold))
                                .accessibilityLabel(AppLocalized.text("chat.direct_chat_message_bubble.confirmed_by_server", fallback: "Vom Server bestätigt"))
                                .accessibilityHint(AppLocalized.text("chat.direct_chat_message_bubble.confirmed_by_server_no", fallback: "Vom Server bestätigt. Keine Zustell- oder Lesebestätigung."))
                        }
                    }
                    .foregroundStyle(AppColors.secondaryText(for: scheme))
                }
                .padding(.horizontal, 12).padding(.vertical, 8)
                .background(message.own ? AppColors.accent(for: scheme).opacity(0.12)
                    : AppColors.secondaryBackground(for: scheme), in: RoundedRectangle(cornerRadius: 18))
                .overlay(RoundedRectangle(cornerRadius: 18).stroke(highlighted ? AppColors.accent(for: scheme) : .clear, lineWidth: 2)
                    .allowsHitTesting(false).accessibilityHidden(true))
                .contextMenu { DirectChatMessageActions(text: message.text, onCopy: copyMessage) }
                .accessibilityAction(named: Text(AppLocalized.text("share.copy_text", fallback: "Copy text"))) {
                    copyMessage()
                }
                .animation(reduceMotion ? nil : SkydownMotion.microInteraction, value: highlighted)
                .animation(reduceMotion ? nil : SkydownMotion.microInteraction, value: copyFeedbackID != nil)
                .task(id: copyFeedbackID) {
                    guard copyFeedbackID != nil else { return }
                    do {
                        try await Task.sleep(for: .milliseconds(1400))
                        try Task.checkCancellation()
                        copyFeedbackID = nil
                    } catch { return }
                }
                .onDisappear { copyFeedbackID = nil }
                .frame(maxWidth: 320, alignment: message.own ? .trailing : .leading)
                if !message.own { Spacer(minLength: typeSize.isAccessibilitySize ? 12 : 40) }
            }
        }
        .padding(.vertical, 2)
    }

    private func copyMessage() {
        DirectChatMessageActions.copy(message.text)
        copyFeedbackID = UUID()
    }
}
