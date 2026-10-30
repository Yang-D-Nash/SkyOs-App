import SwiftUI

struct DirectChatMessageActions: View {
    let text: String
    let sentAt: Date
    @State private var copied = false
    var body: some View {
        HStack(spacing: 6) {
            if copied { Text("Kopiert").font(.caption2).accessibilityAddTraits(.updatesFrequently) }
            else { Text(sentAt, style: .time).font(.caption2.monospacedDigit()) }
            Menu {
                Button("Kopieren", systemImage: "doc.on.doc") { ChatMessageClipboard.copy(text); copied = true }
                ShareLink(item: text) { Label("Teilen", systemImage: "square.and.arrow.up") }
            } label: {
                Image(systemName: "ellipsis").frame(width: 44, height: 44).contentShape(Rectangle())
            }.accessibilityLabel("Nachrichtenaktionen")
        }.foregroundStyle(.secondary)
        .task(id: copied) {
            guard copied else { return }
            do { try await Task.sleep(for: .seconds(2)); copied = false } catch {}
        }
    }
}
