import SwiftUI

/// KI-Seite, ein Chat (Phase 9): zeigt über dem Eingabefeld, welchen Weg der Router erkannt hat.
/// Antippen schaltet für diesen Entwurf auf normalen Text zurück – nichts geschieht ungefragt.
struct AIIntentChip: View {
    let intent: AIChatIntent
    let colorScheme: ColorScheme
    let onRevertToText: () -> Void
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        Button(action: onRevertToText) {
            HStack(spacing: SkydownLayout.stackSpacingMicro) {
                Image(systemName: intent.symbol).font(.caption.weight(.bold)).accessibilityHidden(true)
                Text(intent.label).font(.inter(.caption).weight(.semibold))
                Image(systemName: "xmark").font(.caption2.weight(.bold)).opacity(0.7).accessibilityHidden(true)
            }
            .foregroundStyle(intent.accent(for: colorScheme))
            .padding(.horizontal, 12).padding(.vertical, 7)
            .skydownGlass(in: Capsule(), tint: intent.accent(for: colorScheme).opacity(0.22)) {
                Capsule().fill(intent.accent(for: colorScheme).opacity(0.14))
            }
        }
        .buttonStyle(SkydownTactileButtonStyle())
        .transition(reduceMotion ? .opacity : .scale(scale: 0.86).combined(with: .opacity))
        .accessibilityLabel(intent.label)
        .accessibilityHint(AppLocalized.text("ai.intent.revert_hint", fallback: "Tippen, um stattdessen als Text zu senden"))
        .accessibilityIdentifier("ai.intent.chip")
    }
}

extension AIChatIntent {
    var label: String {
        switch self {
        case .text: AppLocalized.text("ai.intent.text", fallback: "Text")
        case .image: AppLocalized.text("ai.intent.image", fallback: "Bild erstellen")
        case .agent(.task): AppLocalized.text("ai.intent.agent.task", fallback: "Agent · Aufgabe")
        case .agent(.note): AppLocalized.text("ai.intent.agent.note", fallback: "Agent · Notiz")
        case .agent(.reminder): AppLocalized.text("ai.intent.agent.reminder", fallback: "Agent · Erinnerung")
        case .agent(.briefing): AppLocalized.text("ai.intent.agent.briefing", fallback: "Agent · Briefing")
        }
    }

    var symbol: String {
        switch self {
        case .text: "text.bubble"
        case .image: "camera.aperture"
        case .agent: "bolt.fill"
        }
    }

    func accent(for colorScheme: ColorScheme) -> Color {
        switch self {
        case .agent: AppColors.accentMystic(for: colorScheme)
        default: AppColors.accent(for: colorScheme)
        }
    }
}
