import SwiftUI

/// Home-Hero-Karte für den Songwriting-Co-Writer. Gleiche Sprache wie die Kapitel-Plakate (schwarzer Grund,
/// Verlauf, Display-Titel, Karten-Ecke 22), aber typografisch statt fotografisch: zwei Zeilen mit markiertem Reim
/// zeigen in einer Sekunde, worum es geht. Reine Präsentation; Zugang entscheidet `CoWriterHomeEntry`.
/// Android: `HomeCoWriterCard.kt`.
enum HomeCoWriterCardTokens {
    static let height: CGFloat = 236
    static let titleSize: CGFloat = 36
    static let verseOpacity: Double = 0.34
}

struct HomeCoWriterCard: View {
    let entry: CoWriterHomeEntry
    let colorScheme: ColorScheme
    let action: () -> Void

    private var accent: Color { AppColors.accentMystic(for: .dark) }

    private var callToAction: String {
        switch entry {
        case .signIn: return AppLocalized.text("home.cowriter.cta.sign_in", fallback: "Sign in and start")
        case .unlock: return AppLocalized.text("home.cowriter.cta.unlock", fallback: "Unlock AI")
        case .open, .hidden: return AppLocalized.text("home.cowriter.cta.open", fallback: "Start writing")
        }
    }

    var body: some View {
        Button(action: action) {
            ZStack(alignment: .bottomLeading) {
                Color.black
                verse
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
                    .padding(18)
                    .accessibilityHidden(true)
                LinearGradient(stops: [.init(color: .clear, location: 0.25), .init(color: .black.opacity(0.9), location: 1)],
                               startPoint: .top, endPoint: .bottom)
                VStack(alignment: .leading, spacing: 6) {
                    Text(AppLocalized.text("home.cowriter.eyebrow", fallback: "AI · SONGWRITING"))
                        .font(AppTypography.sectionEyebrow).tracking(2.4)
                        .foregroundStyle(.white.opacity(0.7))
                    Text("Co-Writer")
                        .font(AppTypography.cinemaEntryTitle(size: HomeCoWriterCardTokens.titleSize)).skydownLineHeight(.display)
                        .foregroundStyle(.white)
                    Text(AppLocalized.text("home.cowriter.purpose",
                                           fallback: "You write the song. The AI brings rhymes, hooks and honest feedback."))
                        .font(AppTypography.bodyCaption)
                        .foregroundStyle(.white.opacity(0.78))
                        .fixedSize(horizontal: false, vertical: true)
                    HStack(spacing: 6) {
                        Text(callToAction).font(.inter(.subheadline).weight(.semibold))
                        Image(systemName: "arrow.up.right").font(.subheadline.weight(.semibold))
                            .accessibilityHidden(true)
                    }
                    .foregroundStyle(.white.opacity(0.92))
                    .padding(.top, 4)
                }
                .padding(18)
            }
            .frame(height: HomeCoWriterCardTokens.height)
            .clipShape(RoundedRectangle(cornerRadius: SkydownLayout.cardCornerRadius, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: SkydownLayout.cardCornerRadius, style: .continuous)
                    .stroke(.white.opacity(0.10), lineWidth: 1)
            }
            .contentShape(RoundedRectangle(cornerRadius: SkydownLayout.cardCornerRadius, style: .continuous))
        }
        .buttonStyle(SkydownTactileButtonStyle())
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
        .accessibilityIdentifier("home.cowriter")
    }

    /// Zwei eigene Beispielzeilen; nur der Reim leuchtet. Statisch, keine Schleife.
    private var verse: some View {
        VStack(alignment: .trailing, spacing: 4) {
            Text(verseLine("Stadt aus Licht, ich halt den ", rhyme: "Takt"))
            Text(verseLine("jede Zeile sitzt, jedes Wort ", rhyme: "exakt"))
        }
        .font(.inter(.callout).italic())
        .foregroundStyle(.white.opacity(HomeCoWriterCardTokens.verseOpacity))
        .multilineTextAlignment(.trailing)
    }

    /// Eine Zeile als ein Text: Leerzeichen bleiben erhalten, nur das Reimwort trägt den Akzent.
    private func verseLine(_ lead: String, rhyme: String) -> AttributedString {
        var tail = AttributedString(rhyme)
        tail.foregroundColor = accent
        return AttributedString(lead) + tail
    }
}

/// Was Home für die Co-Writer-Karte braucht: Zustand und eine Aktion, verdrahtet in `MainTabView`.
struct HomeCoWriterAccess {
    let entry: CoWriterHomeEntry
    let open: () -> Void
}
