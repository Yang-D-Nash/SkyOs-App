import SwiftUI

/// Eine ruhige Zeile unter dem Eingabefeld, wie bei ChatGPT, Claude und Gemini (Owner 04.12.2026).
/// Normal: „KI kann Fehler machen“ plus Datenschutz. Erkennt der Entwurf Bankdaten oder ein Passwort,
/// wird daraus eine sichtbare Warnung. Antippen erklärt, was mit den Daten passiert.
struct AIPrivacyHintLine: View {
    let draft: String
    let colorScheme: ColorScheme
    @State private var showingInfo = false

    private var hint: AISensitiveDataHint? { AISensitiveDataHint.detect(in: draft) }

    private var message: String {
        switch hint {
        case .bank: AppLocalized.text("ai.privacy.hint.bank", fallback: "Looks like bank or card details. Better not share them.")
        case .secret: AppLocalized.text("ai.privacy.hint.secret", fallback: "Looks like a password. Better not share it.")
        case nil: AppLocalized.text("ai.privacy.hint.default", fallback: "AI can make mistakes. Don't share sensitive data.")
        }
    }

    var body: some View {
        Button { showingInfo = true } label: {
            HStack(spacing: 5) {
                Image(systemName: hint == nil ? "lock" : "exclamationmark.triangle.fill")
                    .font(.inter(.caption2).weight(.semibold))
                Text(message)
                    .font(.inter(.caption2))
                    .lineLimit(1)
                    .minimumScaleFactor(0.85)
            }
            .foregroundStyle(hint == nil ? AppColors.secondaryText(for: colorScheme) : AppColors.accentHighlight(for: colorScheme))
            .frame(maxWidth: .infinity)
            .frame(minHeight: 22)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .animation(.easeOut(duration: 0.2), value: hint)
        .accessibilityHint(AppLocalized.text("ai.privacy.info.open", fallback: "Shows what happens to your data"))
        .sheet(isPresented: $showingInfo) {
            AIPrivacyInfoSheet(colorScheme: colorScheme).skydownSheet(.browse)
        }
    }
}

/// Klartext statt Rechtsdeutsch: was gesendet, was gespeichert, was nie – passend zu docs/legal/privacy.md.
struct AIPrivacyInfoSheet: View {
    let colorScheme: ColorScheme
    @Environment(\.dismiss) private var dismiss

    private struct Point: Identifiable {
        let id: String
        let icon: String
        let title: String
        let body: String
    }

    private var points: [Point] {
        [
            Point(id: "sent", icon: "arrow.up.right.circle",
                  title: AppLocalized.text("ai.privacy.info.sent.title", fallback: "What is sent"),
                  body: AppLocalized.text("ai.privacy.info.sent.body", fallback: "Your message, the recent chat, attachments and the instructions of your project or assistant go through the Skydown AI gateway to changing AI providers (such as Google Gemini, Mistral or Groq), only after you turned on AI.")),
            Point(id: "stored", icon: "clock.arrow.circlepath",
                  title: AppLocalized.text("ai.privacy.info.stored.title", fallback: "What is stored"),
                  body: AppLocalized.text("ai.privacy.info.stored.body", fallback: "Your chat history for as long as you chose (1 to 30 days), then it is deleted automatically. Projects, assistants and your Co-Writer memory stay until you delete them.")),
            Point(id: "never", icon: "hand.raised",
                  title: AppLocalized.text("ai.privacy.info.never.title", fallback: "Please never share"),
                  body: AppLocalized.text("ai.privacy.info.never.body", fallback: "Passwords, PINs, full bank or card details, ID or tax numbers. The AI never asks for them. Health and other very personal details only if you really need to.")),
            Point(id: "control", icon: "trash",
                  title: AppLocalized.text("ai.privacy.info.control.title", fallback: "You stay in control"),
                  body: AppLocalized.text("ai.privacy.info.control.body", fallback: "Delete single chats, your whole history or your memory at any time. Deleting your account removes everything.")),
            Point(id: "mistakes", icon: "checkmark.seal",
                  title: AppLocalized.text("ai.privacy.info.mistakes.title", fallback: "AI can make mistakes"),
                  body: AppLocalized.text("ai.privacy.info.mistakes.body", fallback: "Check important facts, numbers and advice before you rely on them.")),
        ]
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    ForEach(points) { point in
                        HStack(alignment: .top, spacing: 14) {
                            Image(systemName: point.icon)
                                .font(.inter(.title3))
                                .foregroundStyle(AppColors.accent(for: colorScheme))
                                .frame(width: 28)
                            VStack(alignment: .leading, spacing: 4) {
                                Text(point.title)
                                    .font(.inter(.headline))
                                    .foregroundStyle(AppColors.text(for: colorScheme))
                                Text(point.body)
                                    .font(.inter(.subheadline))
                                    .foregroundStyle(AppColors.secondaryText(for: colorScheme))
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                        }
                    }
                }
                .padding(20)
            }
            .navigationTitle(AppLocalized.text("ai.privacy.info.title", fallback: "Your data in the AI chat"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(AppLocalized.text("common.close", fallback: "Close"), systemImage: "xmark") { dismiss() }
                        .labelStyle(.iconOnly)
                }
            }
        }
    }
}
