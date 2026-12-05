import SwiftUI

/// Disposable practice drafts, intentionally not connected to production stores.
/// Phase 9: übt den einen KI-Chat – der echte Absichts-Router zeigt live den Chip, gesendet wird nichts.
struct GuidedToolsPractice: View {
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @ObservedObject private var tour = GuidedToolsTour.shared
    @State private var drafts: [Int: String] = [:]
    private let titles = ["Eine Frage stellen", "Ein Bild erstellen", "Eine Aufgabe anlegen"]
    private let examples = [
        "Schreib drei kurze Captions für meinen neuen Song.",
        "Mach ein Bild von einem Konzertsaal im Nebel",
        "Erinnere mich morgen an den Release"
    ]
    private let mismatchHints = [
        "Das klingt nach einem anderen Weg. Für diese Übung reicht eine einfache Frage.",
        "Beginne mit „Mach ein Bild von“, dann erkennt die KI ein Bild.",
        "Beginne mit „Erinnere mich“ oder „Neue Aufgabe“, dann übernimmt der Agent."
    ]
    private let nextTitles = ["Weiter zu Bildern", "Weiter zu Aufgaben", "Übung abschließen"]

    var body: some View {
        let step = tour.step
        if (0..<GuidedToolsTour.practiceSteps).contains(step) {
            let draft = drafts[step, default: ""]
            let isEmpty = draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            let intent = AIIntentRouter.intent(for: draft, allowsAgent: true)
            let matches = !isEmpty && Self.matches(intent, step: step)
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text(titles[step]).font(AppTypography.workspaceTitle).foregroundStyle(AppColors.text(for: colorScheme))
                        .lineLimit(1).minimumScaleFactor(0.85)
                    Text(AppLocalized.text("support.guided_tools_practice.practice_field_discarded_when", fallback: "Übungsfeld – wird beim Beenden verworfen. Bitte keine vertraulichen Daten eingeben."))
                        .font(.inter(.footnote)).foregroundStyle(AppColors.secondaryText(for: colorScheme))
                    if !isEmpty {
                        AIIntentChip(intent: intent, colorScheme: colorScheme) {}
                            .allowsHitTesting(false)
                    }
                    SkydownTextEditor(title: "Deine Nachricht", text: Binding(get: { drafts[step, default: ""] }, set: { drafts[step] = String($0.prefix(1500)) }),
                        colorScheme: colorScheme, placeholder: "Frag, erstelle oder plane etwas …", minHeight: 96)
                        .guidedToolsTarget(step).accessibilityIdentifier("tour.practice.goal")
                    if isEmpty {
                        SkydownBrandActionButton(title: "Beispiel einsetzen", systemImage: "text.badge.plus",
                            accent: AppColors.accent(for: colorScheme), colorScheme: colorScheme, role: .muted,
                            font: .inter(.subheadline).weight(.semibold), expandToFullWidth: false) { drafts[step] = examples[step] }
                            .transition(.opacity)
                    }
                    Text(isEmpty ? "Schreib etwas oder setze das Beispiel ein."
                         : matches ? "Erkannt. Im echten Chat würde das jetzt diesen Weg nehmen – hier wird nichts gesendet."
                         : mismatchHints[step])
                        .font(.inter(.footnote)).foregroundStyle(AppColors.secondaryText(for: colorScheme))
                    SkydownBrandActionButton(title: nextTitles[step], systemImage: step == 2 ? "checkmark" : "arrow.right",
                        accent: AppColors.accent(for: colorScheme), colorScheme: colorScheme, role: .primary,
                        isEnabled: matches) { tour.tapped(step) }
                        .accessibilityIdentifier("tour.practice.next")
                }
                .animation(reduceMotion ? nil : .spring(response: 0.38, dampingFraction: 0.82), value: intent)
                .animation(reduceMotion ? nil : .spring(response: 0.38, dampingFraction: 0.82), value: isEmpty)
                .padding().frame(maxWidth: .infinity, alignment: .leading)
            }.id(step).scrollDismissesKeyboard(.interactively)
        } else if step == GuidedToolsTour.doneStep {
            Text(AppLocalized.text("support.guided_tools_practice.exercise_complete_after_done", fallback: "Übung abgeschlossen. Nach „Fertig“ bist du zurück im Chat. Dort gelten die tatsächlichen Freigaben und Kontingente."))
                .font(AppTypography.body).foregroundStyle(AppColors.secondaryText(for: colorScheme))
                .padding().frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private static func matches(_ intent: AIChatIntent, step: Int) -> Bool {
        switch (step, intent) {
        case (0, .text), (1, .image), (2, .agent): true
        default: false
        }
    }
}
