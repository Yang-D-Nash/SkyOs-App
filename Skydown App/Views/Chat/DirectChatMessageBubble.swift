import SwiftUI

/// Presentation-only grouping: consecutive messages of one sender within a short window read as one thought.
enum DirectChatBubbleGrouping {
    static let window: TimeInterval = 180

    static func joins(_ earlier: DirectChatMessage?, _ later: DirectChatMessage?) -> Bool {
        guard let earlier, let later else { return false }
        return earlier.own == later.own
            && later.sentAt.timeIntervalSince(earlier.sentAt) < window
            && Calendar.current.isDate(earlier.sentAt, inSameDayAs: later.sentAt)
    }
}

enum DirectChatBubbleTokens {
    static let radius: CGFloat = 22
    static let tightRadius: CGFloat = 7
    static let maxWidth: CGFloat = 300
}

struct DirectChatMessageBubble: View {
    let message: DirectChatMessage
    let peerName: String
    let startsDay: Bool
    var highlighted = false
    /// Neighbouring messages of the same sender soften into one stack instead of separate boxes.
    var joinsPrevious = false
    var joinsNext = false
    @Environment(\.colorScheme) private var scheme
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var copyFeedbackID: UUID?

    private var shape: UnevenRoundedRectangle {
        let r = DirectChatBubbleTokens.radius, t = DirectChatBubbleTokens.tightRadius
        let top: CGFloat = joinsPrevious ? t : r
        let bottom: CGFloat = joinsNext ? t : r
        return message.own
            ? UnevenRoundedRectangle(topLeadingRadius: r, bottomLeadingRadius: r, bottomTrailingRadius: bottom, topTrailingRadius: top, style: .continuous)
            : UnevenRoundedRectangle(topLeadingRadius: top, bottomLeadingRadius: bottom, bottomTrailingRadius: r, topTrailingRadius: r, style: .continuous)
    }

    var body: some View {
        let material = SkydownBrandActionMaterial(accent: AppColors.accent(for: scheme),
            base: AppColors.secondaryBackground(for: scheme), colorScheme: scheme)
        VStack(spacing: 0) {
            if startsDay {
                Text(message.sentAt, format: .dateTime.weekday(.wide).day().month(.wide))
                    .font(.caption2.weight(.semibold)).textCase(.uppercase).tracking(0.8)
                    .foregroundStyle(AppColors.secondaryText(for: scheme).opacity(0.8))
                    .lineLimit(1)
                    .frame(maxWidth: .infinity)
                    .padding(.top, 18).padding(.bottom, 10)
                    .accessibilityAddTraits(.isHeader)
            }
            HStack(spacing: 0) {
                if message.own { Spacer(minLength: typeSize.isAccessibilitySize ? 12 : 56) }
                VStack(alignment: message.own ? .trailing : .leading, spacing: 4) {
                    Text(message.text).font(AppTypography.body)
                        .foregroundStyle(message.own ? material.foreground : AppColors.text(for: scheme))
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.horizontal, 15).padding(.vertical, 10)
                        .background { bubbleFill(material) }
                        .overlay(shape.strokeBorder(highlighted ? AppColors.accent(for: scheme) : .clear, lineWidth: 2)
                            .allowsHitTesting(false).accessibilityHidden(true))
                        .contentShape(.contextMenuPreview, shape)
                        .contextMenu { DirectChatMessageActions(text: message.text, onCopy: copyMessage) }
                        .accessibilityLabel("\(message.own ? "Du" : peerName): \(message.text)")
                        .accessibilityValue("\(message.sentAt.formatted(date: .abbreviated, time: .shortened))\(highlighted ? ", Ausgewählter Suchtreffer" : "")")
                        .accessibilityAction(named: Text(AppLocalized.text("share.copy_text", fallback: "Copy text"))) {
                            copyMessage()
                        }
                    if !joinsNext || copyFeedbackID != nil { meta.padding(.horizontal, 6) }
                }
                .frame(maxWidth: DirectChatBubbleTokens.maxWidth, alignment: message.own ? .trailing : .leading)
                if !message.own { Spacer(minLength: typeSize.isAccessibilitySize ? 12 : 56) }
            }
            .animation(reduceMotion ? nil : SkydownMotion.microInteraction, value: highlighted)
            .animation(reduceMotion ? nil : SkydownMotion.microInteraction, value: copyFeedbackID != nil)
        }
        .padding(.top, joinsPrevious ? 0 : 6)
        .task(id: copyFeedbackID) {
            guard copyFeedbackID != nil else { return }
            do {
                try await Task.sleep(for: .milliseconds(1400))
                try Task.checkCancellation()
                copyFeedbackID = nil
            } catch { return }
        }
        .onDisappear { copyFeedbackID = nil }
    }

    @ViewBuilder private func bubbleFill(_ material: SkydownBrandActionMaterial) -> some View {
        if message.own {
            shape.fill(material.surface)
                // Soft top light gives the own bubble depth without a border box.
                .overlay(shape.fill(LinearGradient(colors: [.white.opacity(scheme == .dark ? 0.14 : 0.22), .clear],
                    startPoint: .top, endPoint: .center)))
                .shadow(color: AppColors.accent(for: scheme).opacity(scheme == .dark ? 0.28 : 0.18), radius: 10, y: 4)
        } else {
            shape.fill(AppColors.cardBackground(for: scheme).opacity(scheme == .dark ? 0.86 : 0.95))
                .overlay(shape.strokeBorder(AppColors.hairline(for: scheme), lineWidth: 0.5))
                .shadow(color: .black.opacity(scheme == .dark ? 0.22 : 0.06), radius: 8, y: 3)
        }
    }

    private var meta: some View {
        HStack(spacing: 4) {
            if copyFeedbackID != nil {
                Label(AppLocalized.text("share.text_copied", fallback: "Text copied"), systemImage: "doc.on.doc")
                    .accessibilityHidden(true)
            } else {
                Text(message.sentAt, format: .dateTime.hour().minute()).monospacedDigit()
            }
            if message.own {
                Image(systemName: "checkmark")
                    .accessibilityLabel(AppLocalized.text("chat.direct_chat_message_bubble.confirmed_by_server", fallback: "Vom Server bestätigt"))
                    .accessibilityHint(AppLocalized.text("chat.direct_chat_message_bubble.confirmed_by_server_no", fallback: "Vom Server bestätigt. Keine Zustell- oder Lesebestätigung."))
            }
        }
        .font(.caption2.weight(.medium)).lineLimit(1)
        .foregroundStyle(AppColors.secondaryText(for: scheme).opacity(0.75))
        .transition(.opacity)
    }

    private func copyMessage() {
        DirectChatMessageActions.copy(message.text)
        copyFeedbackID = UUID()
    }
}
