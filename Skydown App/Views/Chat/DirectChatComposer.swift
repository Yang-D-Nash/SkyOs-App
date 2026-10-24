import SwiftUI

/// Draft presentation only. Sending and account/thread isolation remain in the feature store.
struct DirectChatComposer: View {
    @Binding var draft: String
    let busy: Bool
    let onSend: () -> Void
    @Environment(\.colorScheme) private var scheme
    private var remaining: Int { 2000 - draft.count }
    private var canSend: Bool { !busy && remaining >= 0 && !draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .bottom, spacing: 10) {
                TextField(AppLocalized.text("chat.composer.message", fallback: "Message"), text: $draft, axis: .vertical)
                    .lineLimit(1...5).padding(12)
                    .background(AppColors.secondaryBackground(for: scheme), in: RoundedRectangle(cornerRadius: 18))
                    .overlay(RoundedRectangle(cornerRadius: 18).stroke(
                        remaining < 0 ? AppColors.error(for: scheme) : AppColors.accent(for: scheme).opacity(0.15), lineWidth: 1))
                    .accessibilityIdentifier("chat.message.draft")
                Button(action: onSend) {
                    Group {
                        if busy { ProgressView() }
                        else { Image(systemName: "arrow.up.circle.fill").font(.title) }
                    }
                    .frame(minWidth: SkydownLayout.minimumTouchTarget, minHeight: SkydownLayout.minimumTouchTarget)
                    .contentShape(Rectangle())
                }
                .buttonStyle(SkydownTactileButtonStyle()).disabled(!canSend)
                .accessibilityLabel(AppLocalized.text(busy ? "chat.composer.sending" : "chat.composer.send",
                    fallback: busy ? "Sending" : "Send message"))
                .accessibilityIdentifier("chat.message.send")
            }
            if remaining < 0 {
                Label(AppLocalized.text("chat.composer.too_long", fallback: "Maximum 2,000 characters. Shorten the message before sending."),
                      systemImage: "exclamationmark.circle")
                    .font(.caption).foregroundStyle(AppColors.error(for: scheme))
                    .fixedSize(horizontal: false, vertical: true)
            } else if remaining <= 200 {
                Text("\(draft.count) / 2000").font(.caption.monospacedDigit())
                    .foregroundStyle(AppColors.secondaryText(for: scheme))
            }
        }
        .padding().background(.regularMaterial)
    }
}
