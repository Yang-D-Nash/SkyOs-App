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

/// SKYDOWN Deep: kantenlos – Zeilen liegen auf der Welt, kein Material-Kasten.
struct TourPracticePreview: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label(AppLocalized.text("support.tour_visuals.questions_the_chip_shows", fallback: "Fragen · der Chip zeigt den erkannten Weg"), systemImage: "text.bubble")
            Label(AppLocalized.text("support.tour_visuals.images_make_a_picture", fallback: "Bilder · „Mach ein Bild von …“"), systemImage: "camera.aperture")
            Label(AppLocalized.text("support.tour_visuals.tasks_reminders_via_the", fallback: "Aufgaben · Erinnerungen über den Agent"), systemImage: "bolt.fill")
        }.font(.inter(.subheadline)).lineLimit(1).minimumScaleFactor(0.85).frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct TourReadingMode: View {
    var body: some View {
        Label(AppLocalized.text("support.tour_visuals.read_up_no_execution", fallback: "Nachlesen · keine Ausführung"), systemImage: "book")
            .font(.inter(.subheadline).weight(.semibold)).foregroundStyle(.secondary)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Lichtstrich statt System-Fortschritt: läuft an beiden Enden weich aus, der gefüllte Teil federt mit.
struct TourProgressLine: View {
    let value: CGFloat
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    var body: some View {
        let accent = AppColors.accent(for: colorScheme)
        GeometryReader { proxy in
            ZStack(alignment: .leading) {
                Capsule().fill(AppColors.secondaryText(for: colorScheme).opacity(0.14))
                Capsule().fill(LinearGradient(colors: [accent.opacity(0.35), accent], startPoint: .leading, endPoint: .trailing))
                    .frame(width: max(proxy.size.width * min(max(value, 0), 1), 6)).shadow(color: accent.opacity(0.45), radius: 4)
            }
        }
        .frame(height: 3)
        .mask(LinearGradient(stops: [.init(color: .clear, location: 0), .init(color: .black, location: 0.04),
                                     .init(color: .black, location: 0.96), .init(color: .clear, location: 1)],
                             startPoint: .leading, endPoint: .trailing))
        .animation(reduceMotion ? nil : .spring(response: 0.42, dampingFraction: 0.86), value: value)
        .accessibilityElement().accessibilityLabel(AppLocalized.text("support.tour_visuals.progress", fallback: "Fortschritt")).accessibilityValue("\(Int(value * 100)) Prozent")
    }
}
