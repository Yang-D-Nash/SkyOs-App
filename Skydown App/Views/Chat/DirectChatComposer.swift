import SwiftUI

enum DirectChatComposerTokens {
    static let maxUnits = 2000
    static let countdownThreshold = 200
    static let visibleLines = 5
    static let actionSize: CGFloat = 36
    static let hitSize: CGFloat = 44
    static let activitySize: CGFloat = 18
    static let capsuleRadius: CGFloat = 24
}

/// Draft presentation only. Sending and account/thread isolation remain in the feature store.
struct DirectChatComposer: View {
    @Binding var draft: String
    let busy: Bool
    let sending: Bool
    var unconfirmedText: String? = nil
    var onRetry: () -> Void = {}
    let onSend: () -> Void
    @Environment(\.colorScheme) private var scheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @FocusState private var focused: Bool
    private var remaining: Int { DirectChatComposerTokens.maxUnits - draft.utf16.count }
    private var canSend: Bool { !busy && !sending && unconfirmedText == nil && remaining >= 0 && !draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }

    var body: some View {
        let material = SkydownBrandActionMaterial(accent: AppColors.accent(for: scheme),
            base: AppColors.secondaryBackground(for: scheme), colorScheme: scheme)
        let fieldShape = RoundedRectangle(cornerRadius: DirectChatComposerTokens.capsuleRadius, style: .continuous)
        VStack(alignment: .leading, spacing: 6) {
            if let unconfirmedText, !sending {
                VStack(alignment: .leading, spacing: 3) {
                    Text(AppLocalized.text("chat.composer.unconfirmed", fallback: "Delivery not confirmed"))
                        .font(.subheadline.weight(.semibold))
                    Text(unconfirmedText).font(.caption).lineLimit(2)
                    Button(AppLocalized.text("chat.composer.retry_delivery", fallback: "Retry delivery"),
                           systemImage: "arrow.clockwise", action: onRetry)
                        .frame(minHeight: DirectChatComposerTokens.hitSize)
                        .disabled(busy)
                        .accessibilityIdentifier("chat.message.retry")
                }
                .padding(.horizontal, 12)
            }
            HStack(alignment: .bottom, spacing: 4) {
                TextField(AppLocalized.text("chat.composer.message", fallback: "Message"), text: $draft, axis: .vertical)
                    .font(AppTypography.body).foregroundStyle(AppColors.text(for: scheme))
                    .lineLimit(1...DirectChatComposerTokens.visibleLines)
                    .padding(.leading, 18).padding(.vertical, 13)
                    .focused($focused)
                    .textInputAutocapitalization(.sentences)
                    .accessibilityIdentifier("chat.message.draft")
                    .accessibilityLabel(AppLocalized.text("chat.composer.message", fallback: "Message"))
                    .accessibilityHint(remaining < 0 ? AppLocalized.text("chat.composer.too_long", fallback: "Shorten the message before sending.") : "")
                Button(action: onSend) {
                    Group {
                        if sending {
                            SkydownLottieAccent(kind: .pending, tint: material.foreground)
                        } else { Image(systemName: "arrow.up").font(.body.weight(.bold)) }
                    }
                    .frame(width: DirectChatComposerTokens.activitySize, height: DirectChatComposerTokens.activitySize)
                    .transition(.identity).transaction { $0.animation = nil }
                    .frame(width: DirectChatComposerTokens.actionSize, height: DirectChatComposerTokens.actionSize)
                    .foregroundStyle(canSend || sending ? material.foreground : AppColors.secondaryText(for: scheme))
                    .background(canSend || sending ? material.surface : AppColors.secondaryText(for: scheme).opacity(0.14), in: Circle())
                    .scaleEffect(canSend || sending ? 1 : 0.88)
                    // Visual disc stays compact; the tap target keeps the 44 pt minimum.
                    .frame(width: DirectChatComposerTokens.hitSize, height: DirectChatComposerTokens.hitSize)
                    .contentShape(Circle())
                }
                .buttonStyle(SkydownTactileButtonStyle()).disabled(!canSend)
                .padding(.trailing, 2).padding(.bottom, 2)
                .animation(reduceMotion ? nil : SkydownMotion.microInteraction, value: canSend)
                .animation(reduceMotion ? nil : SkydownMotion.microInteraction, value: sending)
                .accessibilityLabel(AppLocalized.text(sending ? "chat.composer.sending" : "chat.composer.send",
                    fallback: sending ? "Sending" : "Send message"))
                .accessibilityIdentifier("chat.message.send")
            }
            // Floating capsule over the timeline instead of a full-width bar.
            .skydownGlass(in: fieldShape, interactive: false)
            .overlay(fieldShape.strokeBorder(
                remaining < 0 ? AppColors.error(for: scheme) : AppColors.accent(for: scheme).opacity(focused ? 0.45 : 0.14),
                lineWidth: remaining < 0 ? 1.5 : 0.75).allowsHitTesting(false))
            .shadow(color: .black.opacity(scheme == .dark ? 0.35 : 0.1), radius: 18, y: 6)
            .animation(reduceMotion ? nil : SkydownMotion.microInteraction, value: focused)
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
        .padding(.horizontal, 12).padding(.top, 6).padding(.bottom, 8)
    }
}
