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
                        if sending {
                            SkydownLottieAccent(kind: .pending, tint: material.foreground)
                        } else { Image(systemName: "arrow.up").font(.title3.weight(.semibold)) }
                    }
                    .frame(width: DirectChatComposerTokens.activitySize, height: DirectChatComposerTokens.activitySize)
                    .transition(.identity).transaction { $0.animation = nil }
                    .frame(width: DirectChatComposerTokens.actionSize, height: DirectChatComposerTokens.actionSize)
                    .foregroundStyle(canSend || sending ? material.foreground : AppColors.secondaryText(for: scheme))
                    .background(canSend || sending ? material.surface : AppColors.secondaryBackground(for: scheme), in: Circle())
                    .overlay(Circle().stroke(AppColors.accent(for: scheme).opacity(canSend || sending ? 0.5 : 0.12), lineWidth: 1)
                        .allowsHitTesting(false).accessibilityHidden(true))
                    .contentShape(Circle())
                    .opacity(canSend || sending ? 1 : 0.5)
                }
                .buttonStyle(SkydownTactileButtonStyle()).disabled(!canSend)
                .animation(reduceMotion ? nil : SkydownMotion.microInteraction, value: canSend)
                .animation(reduceMotion ? nil : SkydownMotion.microInteraction, value: sending)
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
            if (busy || sending) && remaining >= 0 { Text(AppLocalized.text(sending ? "chat.composer.sending_help" : "chat.composer.busy_help",
                fallback: sending ? "Sending… Your draft is kept if sending fails." : "Please wait… You can keep editing."))
                .font(.caption).foregroundStyle(AppColors.secondaryText(for: scheme))
                .contentTransition(.opacity)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.updatesFrequently)
                .animation(reduceMotion ? nil : SkydownMotion.statusTransition, value: busy)
                .animation(reduceMotion ? nil : SkydownMotion.statusTransition, value: sending)
            }
        }
        .padding(.horizontal, 12).padding(.vertical, 8)
        // Leiste wie Systemleisten statt harter schwarzer Kante über dem Verlauf.
        .background(.bar)
    }
}
