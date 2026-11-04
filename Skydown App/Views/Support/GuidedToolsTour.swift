import SwiftUI
import Combine

/// Presentation state only. Never sends prompts or executes a workflow.
@MainActor
final class GuidedToolsTour: ObservableObject {
    static let shared = GuidedToolsTour()
    static let requested = Notification.Name("skydown.guidedToolsTour")
    @Published var step = -1
    @Published var session = 0
    func start() { session += 1; step = 0; NotificationCenter.default.post(name: Self.requested, object: nil) }
    func tapped(_ target: Int) { if step == target { step += 1 } }
}

struct GuidedToolsCoach: View {
    @ObservedObject private var tour = GuidedToolsTour.shared
    @Environment(\.colorScheme) private var colorScheme
    private let instructions = [
        "Tippe auf das umrandete Core AI. Hier stellst du Fragen.",
        "Tippe auf den umrandeten Agent. Hier planst du Aufgaben mit mehreren Schritten.",
        "Tippe auf den umrandeten Workflow-Einstieg. Hier organisierst du Abläufe.",
        "Fülle Frage und Antwortformat aus. Du kannst auch ein Beispiel einsetzen.",
        "Beschreibe dein Ziel und was der Agent beachten soll.",
        "Gib dem Ablauf einen Namen. Schreibe mindestens zwei Schritte untereinander.",
        "Es wurde nichts gesendet oder ausgeführt. Deine Übungsdaten werden beim Verlassen verworfen."
    ]
    private let titles = ["KI entdecken", "Agent entdecken", "Workflows entdecken", "KI ausprobieren", "Agent ausprobieren", "Workflow ausprobieren", "Tour abgeschlossen"]
    var body: some View {
        if (0...6).contains(tour.step) {
            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 8) {
                    SkydownLottieAccent(kind: tour.step == 6 ? .confirmation : .guidance,
                        tint: AppColors.accent(for: colorScheme))
                        .frame(width: 24, height: 24).id("\(tour.session):\(tour.step)")
                    Text(tour.step == 6 ? titles[6] : "\(tour.step + 1)/6 · \(titles[tour.step])")
                        .font(.headline).accessibilityAddTraits(.isHeader)
                    Spacer(minLength: 4)
                    Button { tour.step = -1 } label: { Image(systemName: "xmark") }
                        .frame(minWidth: 44, minHeight: 44).accessibilityLabel("Tour beenden")
                }
                ProgressView(value: Double(min(tour.step + 1, 6)), total: 6)
                ScrollView {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(instructions[tour.step])
                        Text(tour.step < 3 ? "Gesperrt? Überspringen ist möglich und schaltet nichts frei." : "Nur eine Übung – kein Senden und keine Ausführung.")
                            .font(.caption).foregroundStyle(.secondary)
                    }.frame(maxWidth: .infinity, alignment: .leading)
                }.id(tour.step).frame(maxHeight: 84)
                HStack {
                    if (4...6).contains(tour.step) {
                        Button { tour.step -= 1 } label: { Image(systemName: "chevron.backward") }
                            .frame(minWidth: 44, minHeight: 44).accessibilityLabel("Vorherige Übung")
                    }
                    Spacer(minLength: 4)
                    if tour.step < 6 {
                        Button("Überspringen") { tour.step += 1 }.frame(minHeight: 44)
                    } else {
                        Button("Fertig") { tour.step = -1 }.frame(minHeight: 44)
                    }
                }
            }.padding(12).frame(maxWidth: .infinity, alignment: .leading)
                .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16))
        } else {
            Button { tour.start() } label: { Label("Tour & Eingaben üben", systemImage: "questionmark.circle") }
                .frame(minHeight: 44)
        }
    }
}

private struct GuidedToolsTarget: ViewModifier {
    let target: Int
    @ObservedObject private var tour = GuidedToolsTour.shared
    func body(content: Content) -> some View {
        content.overlay {
            RoundedRectangle(cornerRadius: 12)
                .stroke(tour.step == target ? Color.accentColor : .clear, lineWidth: 3)
                .allowsHitTesting(false).accessibilityHidden(true)
        }
    }
}

extension View {
    func guidedToolsTarget(_ step: Int) -> some View { modifier(GuidedToolsTarget(target: step)) }
}
