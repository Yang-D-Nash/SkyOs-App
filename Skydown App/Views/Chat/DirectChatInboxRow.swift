import SwiftUI

/// Real activity time and explicit relationship state, never a fabricated unread/online signal.
struct DirectChatInboxRow: View {
    let chat: DirectChatSummary
    let hasDraft: Bool
    @Environment(\.colorScheme) private var scheme
    @Environment(\.dynamicTypeSize) private var typeSize

    private var activityText: String {
        let calendar = Calendar.current
        if calendar.isDateInToday(chat.updatedAt) { return chat.updatedAt.formatted(date: .omitted, time: .shortened) }
        if calendar.isDateInYesterday(chat.updatedAt) { return AppLocalized.text("chat.inbox.yesterday", fallback: "Yesterday") }
        if calendar.component(.year, from: chat.updatedAt) != calendar.component(.year, from: Date()) {
            return chat.updatedAt.formatted(.dateTime.day().month(.abbreviated).year())
        }
        return chat.updatedAt.formatted(.dateTime.day().month(.abbreviated))
    }

    private var status: String {
        if chat.status == "blocked" { return AppLocalized.text("chat.inbox.blocked", fallback: "Blocked") }
        if chat.status == "pending" {
            return chat.incoming ? AppLocalized.text("chat.inbox.request_incoming", fallback: "Wants to chat with you")
                : AppLocalized.text("chat.inbox.request_outgoing", fallback: "Waiting for acceptance")
        }
        return chat.status == "active" ? (hasDraft ? AppLocalized.text("chat.inbox.draft", fallback: "Draft") : "")
            : AppLocalized.text("chat.inbox.status_unknown", fallback: "Status unknown")
    }
    private var activityAccessibilityLabel: String {
        String(format: AppLocalized.text("chat.inbox.last_activity", fallback: "Last activity: %@"),
            chat.updatedAt.formatted(date: .abbreviated, time: .shortened))
    }
    private var detail: String { status.isEmpty ? "@\(chat.peer.handle)" : "\(status) · @\(chat.peer.handle)" }
    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle().fill(AppColors.accent(for: scheme).opacity(0.08))
                if chat.status == "blocked" {
                    Image(systemName: "hand.raised.fill").foregroundStyle(.secondary)
                } else {
                    Text(String(chat.peer.name.prefix(1)).uppercased()).font(.headline)
                        .foregroundStyle(AppColors.accent(for: scheme))
                }
            }
            .frame(width: 48, height: 48).accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 5) {
                if typeSize >= .xxxLarge {
                    Text(chat.peer.name).font(.headline).fixedSize(horizontal: false, vertical: true)
                    Text(activityText).font(.caption2).foregroundStyle(.secondary)
                        .accessibilityLabel(activityAccessibilityLabel)
                } else { HStack(alignment: .firstTextBaseline) {
                    Text(chat.peer.name).font(.headline).lineLimit(2).layoutPriority(1)
                    Spacer(minLength: 8)
                    Text(activityText).fixedSize(horizontal: true, vertical: false)
                        .font(.caption2).foregroundStyle(.secondary)
                        .accessibilityLabel(activityAccessibilityLabel)
                } }
                Text(detail).font(.subheadline).lineLimit(typeSize.isAccessibilitySize ? nil : 2)
                    .foregroundStyle(hasDraft && chat.status == "active" ? AppColors.accent(for: scheme) : .secondary)
            }
        }
        .padding(.vertical, 6)
        .accessibilityElement(children: .combine)
    }
}
