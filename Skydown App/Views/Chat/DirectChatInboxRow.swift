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
        if calendar.isDateInYesterday(chat.updatedAt) { return "Gestern" }
        if calendar.component(.year, from: chat.updatedAt) != calendar.component(.year, from: Date()) {
            return chat.updatedAt.formatted(.dateTime.day().month(.abbreviated).year())
        }
        return chat.updatedAt.formatted(.dateTime.day().month(.abbreviated))
    }

    private var status: String {
        if chat.status == "blocked" { return "Blockiert" }
        if chat.status == "pending" { return chat.incoming ? "Möchte mit dir schreiben" : "Wartet auf Annahme" }
        return chat.status == "active" ? (hasDraft ? "Entwurf" : "Gespräch öffnen") : "Status unbekannt"
    }
    private var statusIcon: String {
        if chat.status == "blocked" { return "hand.raised" }
        if chat.status == "pending" { return chat.incoming ? "envelope" : "clock" }
        return chat.status == "active" ? (hasDraft ? "pencil" : "bubble.left") : "questionmark.circle"
    }
    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle().fill(AppColors.accent(for: scheme).opacity(0.14))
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
                        .accessibilityLabel("Letzte Aktivität \(chat.updatedAt.formatted(date: .abbreviated, time: .shortened))")
                } else { HStack(alignment: .firstTextBaseline) {
                    Text(chat.peer.name).font(.headline).lineLimit(2).layoutPriority(1)
                    Spacer(minLength: 8)
                    Text(activityText).fixedSize(horizontal: true, vertical: false)
                        .font(.caption2).foregroundStyle(.secondary)
                        .accessibilityLabel("Letzte Aktivität \(chat.updatedAt.formatted(date: .abbreviated, time: .shortened))")
                } }
                Label(status, systemImage: statusIcon).font(.subheadline)
                    .foregroundStyle(hasDraft && chat.status == "active" ? AppColors.accent(for: scheme) : .secondary)
                Text("@\(chat.peer.handle)").font(.caption).foregroundStyle(.secondary).lineLimit(1)
            }
        }
        .padding(.vertical, 12)
        .accessibilityElement(children: .combine)
    }
}
