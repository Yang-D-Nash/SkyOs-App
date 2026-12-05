import SwiftUI

/// Kurzanleitung beim ersten Öffnen (Owner 04.12.: „Sinn geben … so einfach wie möglich“). Drei Schritte, ein
/// Beispiel zum Ausprobieren, danach weg; über das Fragezeichen in der Leiste jederzeit wieder da.
/// Nur lokal gespeichert (`coWriterGuideSeen`), kein Konto, kein Netz. Android: `SongwritingCoWriterGuide.kt`.
enum SongwritingCoWriterGuideContent {
    static let storageKey = "cowriter.guide.seen"
    static let title = AppLocalized.text("ai.songwriting_co_writer.how_it_works", fallback: "So funktioniert’s")
    static let steps: [(symbol: String, title: String, detail: String)] = [
        ("hand.tap", "Wähl, was du brauchst", "Reime, Hook, Strophe, Punchline oder ehrliches Feedback."),
        ("pencil.line", "Gib deine Idee ein", "Ein Wort, eine Zeile oder ein Gedanke. Fotos, Sprachmemos und Notizen gehen auch."),
        ("checkmark.circle", "Nimm, was passt", "Du bist der Autor. Mit „In meinem Stil“ lernt der Co-Writer, wie du schreibst."),
    ]
    static let exampleTitle = "Mit Beispiel starten"
    static let dismissTitle = "Verstanden"
    /// Beispiel: Reime auf „Nacht“ – das schnellste Ergebnis, um zu sehen, was passiert.
    static let exampleInput = "Nacht"
}

struct SongwritingCoWriterGuide: View {
    let colorScheme: ColorScheme
    let onTryExample: () -> Void
    let onDismiss: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingSnug) {
            Text(SongwritingCoWriterGuideContent.title)
                .font(.inter(.headline))
                .foregroundStyle(AppColors.text(for: colorScheme))
            ForEach(Array(SongwritingCoWriterGuideContent.steps.enumerated()), id: \.offset) { index, step in
                HStack(alignment: .top, spacing: 12) {
                    Text("\(index + 1)")
                        .font(.inter(.subheadline).weight(.bold))
                        .frame(width: 28, height: 28)
                        .background(AppColors.accent(for: colorScheme).opacity(0.18), in: Circle())
                        .foregroundStyle(AppColors.text(for: colorScheme))
                        .accessibilityHidden(true)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(step.title).font(.inter(.subheadline).weight(.semibold))
                            .foregroundStyle(AppColors.text(for: colorScheme))
                        Text(step.detail).font(.inter(.footnote))
                            .foregroundStyle(AppColors.secondaryText(for: colorScheme))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .accessibilityElement(children: .combine)
            }
            HStack(spacing: SkydownLayout.stackSpacingSnug) {
                Button(SongwritingCoWriterGuideContent.exampleTitle, action: onTryExample)
                    .font(.inter(.subheadline).weight(.semibold))
                    .foregroundStyle(AppColors.accent(for: colorScheme))
                    .frame(minHeight: SkydownLayout.minimumTouchTarget)
                Spacer(minLength: 8)
                Button(SongwritingCoWriterGuideContent.dismissTitle, action: onDismiss)
                    .font(.inter(.subheadline))
                    .foregroundStyle(AppColors.secondaryText(for: colorScheme))
                    .frame(minHeight: SkydownLayout.minimumTouchTarget)
            }
            .buttonStyle(SkydownTactileButtonStyle())
        }
        .padding(16)
        .background(AppColors.secondaryBackground(for: colorScheme).opacity(0.8),
                    in: RoundedRectangle(cornerRadius: SkydownLayout.cardCornerRadius, style: .continuous))
        .accessibilityIdentifier("ai.cowriter.guide")
    }
}
