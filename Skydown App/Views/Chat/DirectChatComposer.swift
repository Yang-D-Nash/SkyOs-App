import SwiftUI

enum DirectChatComposerTokens {
    static let maxUnits = 2000
    static let countdownThreshold = 200
    static let visibleLines = 5
    static let actionSize: CGFloat = 48
    static let activitySize: CGFloat = 22
}

/// Draft presentation only. Sending and account/thread isolation remain in the feature store.
struct DirectChatComposer: View {
    @Binding var draft: String
    let busy: Bool
    let sending: Bool
    let onSend: () -> Void
    @Environment(\.colorScheme) private var scheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @FocusState private var focused: Bool
    private var remaining: Int { DirectChatComposerTokens.maxUnits - draft.utf16.count }
    private var canSend: Bool { !busy && !sending && remaining >= 0 && !draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }

    var body: some View {
        let material = SkydownBrandActionMaterial(accent: AppColors.accent(for: scheme),
            base: AppColors.secondaryBackground(for: scheme), colorScheme: scheme)
        VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .bottom, spacing: 10) {
                TextField(AppLocalized.text("chat.composer.message", fallback: "Message"), text: $draft, axis: .vertical)
                    .font(AppTypography.body).foregroundStyle(AppColors.text(for: scheme))
                    .lineLimit(1...DirectChatComposerTokens.visibleLines).padding(12)
                    .focused($focused)
                    .textInputAutocapitalization(.sentences)
                    .background(AppColors.secondaryBackground(for: scheme), in: RoundedRectangle(cornerRadius: SkydownLayout.sheetHeroRadius))
                    .overlay(RoundedRectangle(cornerRadius: SkydownLayout.sheetHeroRadius).stroke(
                        remaining < 0 ? AppColors.error(for: scheme) : AppColors.accent(for: scheme).opacity(focused ? 1 : 0.24),
                        lineWidth: focused || remaining < 0 ? 2 : 1).allowsHitTesting(false))
                    .animation(reduceMotion ? nil : SkydownMotion.microInteraction, value: focused)
                    .accessibilityIdentifier("chat.message.draft")
                    .accessibilityLabel(AppLocalized.text("chat.composer.message", fallback: "Message"))
                    .accessibilityHint(remaining < 0 ? AppLocalized.text("chat.composer.too_long", fallback: "Shorten the message before sending.") : "")
                Button(action: onSend) {
                    Group {
                        if sending && !reduceMotion {
                            ProgressView().tint(material.foreground)
                                .frame(width: DirectChatComposerTokens.activitySize, height: DirectChatComposerTokens.activitySize)
                        } else { Image(systemName: sending ? "hourglass" : "arrow.up").font(.title3.weight(.semibold)) }
                    }
                    .frame(width: DirectChatComposerTokens.actionSize, height: DirectChatComposerTokens.actionSize)
                    .foregroundStyle(canSend || sending ? material.foreground : AppColors.secondaryText(for: scheme))
                    .background(canSend || sending ? material.surface : AppColors.secondaryBackground(for: scheme), in: Circle())
                    .contentShape(Circle())
                }
                .buttonStyle(SkydownTactileButtonStyle()).disabled(!canSend)
                .accessibilityLabel(AppLocalized.text(sending ? "chat.composer.sending" : "chat.composer.send",
                    fallback: sending ? "Sending" : "Send message"))
                .accessibilityIdentifier("chat.message.send")
            }
            if remaining < 0 {
                Label(AppLocalized.text("chat.composer.too_long", fallback: "Maximum 2,000 characters. Shorten the message before sending."),
                      systemImage: "exclamationmark.circle")
                    .font(.caption).foregroundStyle(AppColors.error(for: scheme))
                    .fixedSize(horizontal: false, vertical: true)
            } else if remaining <= DirectChatComposerTokens.countdownThreshold {
                Text("\(draft.utf16.count) / \(DirectChatComposerTokens.maxUnits)").font(.caption.monospacedDigit())
                    .foregroundStyle(AppColors.secondaryText(for: scheme))
            }
            Text(AppLocalized.text(sending ? "chat.composer.sending_help" : busy ? "chat.composer.busy_help" : "chat.composer.ready_help",
                fallback: "Tap the arrow to send."))
                .font(.caption).foregroundStyle(AppColors.secondaryText(for: scheme))
                .frame(minHeight: 28, alignment: .topLeading)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.updatesFrequently)
        }
        .padding(12)
        .skydownPanelSurface(colorScheme: scheme, cornerRadius: SkydownLayout.sheetHeroRadius, appearance: .quiet)
        .padding(.horizontal, 16).padding(.vertical, 8)
    }
}
