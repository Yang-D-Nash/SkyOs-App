import SwiftUI

/// Catalog changes between launches must not restore an out-of-range reading position.
func quickStartReadingPage(_ proposed: Int, count: Int) -> Int {
    count > 0 ? min(max(proposed, 0), count - 1) : 0
}

/// Local vector cues; no media downloads or execution.
struct TourTopicIcon: View {
    let topic: String
    private var symbol: String {
        switch topic {
        case "music": return "music.note"
        case "ai_start", "ai_practice": return "sparkles"
        case "agent_practice": return "person.crop.circle"
        case "workflow_practice": return "arrow.triangle.branch"
        case "planning": return "calendar"
        case "chat": return "bubble.left.and.bubble.right"
        case "push": return "bell"
        case "shop": return "bag"
        case "tracking": return "shippingbox"
        default: return "globe"
        }
    }
    var body: some View {
        Image(systemName: symbol).font(.title3).foregroundStyle(.tint)
            .frame(width: 44, height: 44)
            .background(Color.accentColor.opacity(0.12), in: RoundedRectangle(cornerRadius: 12))
            .accessibilityHidden(true)
    }
}

struct TourPracticePreview: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Orientieren · markierte Bereiche finden", systemImage: "scope")
            Label("Ausprobieren · eigene Beispiele eingeben", systemImage: "square.and.pencil")
            Label("Abschließen · ohne etwas zu senden", systemImage: "checkmark.circle")
        }.font(.subheadline).frame(maxWidth: .infinity, alignment: .leading)
            .padding(16).background(.thinMaterial, in: RoundedRectangle(cornerRadius: 16))
    }
}

struct TourReadingMode: View {
    var body: some View {
        Label("Nachlesen · keine Ausführung", systemImage: "book")
            .font(.subheadline.weight(.semibold)).padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 12))
    }
}
