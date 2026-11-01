import SwiftUI

struct DirectChatMessageBubble: View {
    let message: DirectChatMessage
    let peerName: String
    let startsDay: Bool
    var highlighted = false
    @Environment(\.colorScheme) private var scheme
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let metadataLayout = typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .trailing, spacing: 4))
            : AnyLayout(HStackLayout(spacing: 8))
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
                    Text(message.text).font(AppTypography.body).foregroundStyle(AppColors.text(for: scheme)).textSelection(.enabled)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityLabel("\(message.own ? "Du" : peerName): \(message.text)")
                        .accessibilityValue("\(message.sentAt.formatted(date: .abbreviated, time: .shortened))\(highlighted ? ", Ausgewählter Suchtreffer" : "")")
                    metadataLayout {
                        if message.own {
                            Label("Gesendet", systemImage: "checkmark")
                                .font(.caption2).foregroundStyle(AppColors.secondaryText(for: scheme))
                                .accessibilityHint("Vom Server bestätigt. Keine Zustell- oder Lesebestätigung.")
                        }
                        DirectChatMessageActions(text: message.text, sentAt: message.sentAt)
                    }
                }
                .padding(12)
                .background {
                    ZStack {
                        RoundedRectangle(cornerRadius: 18).fill(AppColors.cardBackground(for: scheme))
                        if message.own {
                            RoundedRectangle(cornerRadius: 18).fill(AppColors.accent(for: scheme).opacity(0.14))
                        }
                    }
                }
                .overlay(RoundedRectangle(cornerRadius: 18).stroke(AppColors.accent(for: scheme), lineWidth: highlighted ? 2 : 0))
                .frame(maxWidth: 320, alignment: message.own ? .trailing : .leading)
                if !message.own { Spacer(minLength: typeSize.isAccessibilitySize ? 12 : 40) }
            }
        }
        .padding(.vertical, 2)
    }
}
