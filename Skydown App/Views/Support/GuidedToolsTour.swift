import SwiftUI
import Combine

/// Presentation state only. Never sends prompts or executes a workflow.
@MainActor
final class GuidedToolsTour: ObservableObject {
    static let shared = GuidedToolsTour()
    static let requested = Notification.Name("skydown.guidedToolsTour")
    /// Phase 9: drei Übungen im einen KI-Chat (Fragen, Bilder, Aufgaben), danach der Abschluss.
    static let practiceSteps = 3
    static let doneStep = practiceSteps
    @Published var step = -1
    @Published var session = 0
    func start() { session += 1; step = 0; NotificationCenter.default.post(name: Self.requested, object: nil) }
    func tapped(_ target: Int) { if step == target { step += 1 } }
}

/// SKYDOWN Deep: kantenlos – kein Kasten, Text liegt auf der Welt; Fortschritt als federnder Lichtstrich.
struct GuidedToolsCoach: View {
    /// Mit KI-Zugang liegt der Einstieg im Hilfe-Menü des Chats; hier nur noch die laufende Übung.
    var showsEntry = true
    @ObservedObject private var tour = GuidedToolsTour.shared
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    private let instructions = [
        "Schreib einfach, was du wissen willst. Der Chip über dem Feld zeigt, was die KI daraus macht.",
        "Beginne mit „Mach ein Bild von …“. Der Chip wechselt dann auf „Bild erstellen“.",
        "Schreib „Erinnere mich …“ oder „Neue Aufgabe …“. Im echten Chat öffnet sich dann der Agent.",
        "Alles läuft in einem Chat. Automationen findest du unter „Ideen zum Start“, sobald der Chat leer ist."
    ]
    private let titles = ["Fragen", "Bilder", "Aufgaben", "Tour abgeschlossen"]
    private var accent: Color { AppColors.accent(for: colorScheme) }

    var body: some View {
        let done = GuidedToolsTour.doneStep
        if (0...done).contains(tour.step) {
            VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingCompact) {
                HStack(spacing: SkydownLayout.stackSpacingSnug) {
                    SkydownLottieAccent(kind: tour.step == GuidedToolsTour.doneStep ? .confirmation : .guidance,
                        tint: accent)
                        .frame(width: 24, height: 24).id("\(tour.session):\(tour.step)")
                    VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingHairline) {
                        Text(tour.step == done ? "App-Tour" : "App-Tour · \(tour.step + 1) von \(done)")
                            .font(AppTypography.sectionEyebrow).textCase(.uppercase)
                            .foregroundStyle(AppColors.secondaryText(for: colorScheme)).lineLimit(1)
                        Text(titles[tour.step])
                            .font(AppTypography.sectionHeadline).foregroundStyle(AppColors.text(for: colorScheme))
                            .lineLimit(1).minimumScaleFactor(0.85).accessibilityAddTraits(.isHeader)
                    }
                    Spacer(minLength: 4)
                    Button { tour.step = -1 } label: {
                        Image(systemName: "xmark").font(.subheadline.weight(.semibold))
                            .foregroundStyle(AppColors.secondaryText(for: colorScheme))
                            .frame(width: 44, height: 44).contentShape(Circle())
                    }
                    .buttonStyle(SkydownTactileButtonStyle()).accessibilityLabel(AppLocalized.text("support.guided_tools_tour.end_tour", fallback: "Tour beenden"))
                }
                TourProgressLine(value: CGFloat(min(tour.step + 1, done)) / CGFloat(done))
                Text(instructions[tour.step])
                    .font(AppTypography.body).foregroundStyle(AppColors.text(for: colorScheme))
                    .fixedSize(horizontal: false, vertical: true)
                    .id(tour.step).transition(.opacity)
                Text(AppLocalized.text("support.guided_tools_tour.just_an_exercise_nothing", fallback: "Nur eine Übung – nichts wird gesendet oder ausgeführt."))
                    .font(.inter(.caption)).foregroundStyle(AppColors.secondaryText(for: colorScheme)).lineLimit(1).minimumScaleFactor(0.85)
                HStack(spacing: SkydownLayout.stackSpacingCompact) {
                    if tour.step > 0 {
                        SkydownBrandActionButton(title: "", systemImage: "chevron.backward", accent: accent,
                            colorScheme: colorScheme, role: .muted, expandToFullWidth: false) { tour.step -= 1 }
                            .accessibilityLabel(AppLocalized.text("support.guided_tools_tour.previous_exercise", fallback: "Vorherige Übung"))
                    }
                    Spacer(minLength: 4)
                    SkydownBrandActionButton(title: tour.step < done ? "Überspringen" : "Fertig", accent: accent,
                        colorScheme: colorScheme, role: tour.step < done ? .muted : .primary,
                        font: .inter(.subheadline).weight(.semibold), expandToFullWidth: false) {
                        if tour.step < done { tour.step += 1 } else { tour.step = -1 }
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .animation(reduceMotion ? nil : .spring(response: 0.42, dampingFraction: 0.86), value: tour.step)
            .accessibilityIdentifier("tour.coach")
        } else if showsEntry {
            // Premium-Audit 04.12.: ruhiger Textlink statt dunklem Kasten – liegt kantenlos auf der Welt.
            Button { tour.start() } label: {
                Label(AppLocalized.text("ai.ai.practice_the_ai_chat", fallback: "Den KI-Chat üben"), systemImage: "questionmark.circle")
                    .font(.inter(.subheadline).weight(.semibold)).lineLimit(1)
                    .foregroundStyle(AppColors.secondaryText(for: colorScheme))
                    .padding(.vertical, 10).padding(.horizontal, 4).contentShape(Rectangle())
            }
            .skydownTactileAction()
            .accessibilityIdentifier("tour.start")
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
