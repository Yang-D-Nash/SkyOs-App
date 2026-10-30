import SwiftUI

struct DirectChatMessageBubble: View {
    let message: DirectChatMessage
    let peerName: String
    let startsDay: Bool
    var highlighted = false
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        VStack(spacing: 14) {
            if startsDay {
                Text(message.sentAt, format: .dateTime.day().month(.wide).year())
                    .font(.caption.weight(.medium)).foregroundStyle(.secondary)
                    .padding(.horizontal, 12).padding(.vertical, 6)
                    .background(.quaternary, in: Capsule())
                    .frame(maxWidth: .infinity)
            }
            HStack {
                if message.own { Spacer(minLength: 40) }
                VStack(alignment: .trailing, spacing: 6) {
                    Text(message.text).font(.body).textSelection(.enabled)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityLabel("\(message.own ? "Du" : peerName): \(message.text)")
                        .accessibilityValue("\(message.sentAt.formatted(date: .abbreviated, time: .shortened))\(highlighted ? ", Ausgewählter Suchtreffer" : "")")
                    DirectChatMessageActions(text: message.text, sentAt: message.sentAt)
                }
                .padding(12)
                .background(message.own ? AppColors.accent(for: scheme).opacity(0.18) : Color.secondary.opacity(0.1),
                            in: RoundedRectangle(cornerRadius: 18))
                .overlay(RoundedRectangle(cornerRadius: 18).stroke(AppColors.accent(for: scheme), lineWidth: highlighted ? 2 : 0))
                .frame(maxWidth: 320, alignment: message.own ? .trailing : .leading)
                if !message.own { Spacer(minLength: 40) }
            }
        }
        .padding(.vertical, 2)
    }
}
