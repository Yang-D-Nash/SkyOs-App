import SwiftUI

/// Home-Kapitel: Film, Pieces und Studio als fotografische Plakate statt Icon-Zeilen.
/// Wischbar mit Einrasten, leichtes Parallax im Bild, Karten am Rand treten zurück.
/// Reine Präsentation: die Aktionen kommen unverändert von Home. Android: `HomeChapterRail.kt`.
enum HomeChapterTokens {
    static let widthFraction: CGFloat = 0.72
    static let height: CGFloat = 340
    static let spacing: CGFloat = 14
    static let titleSize: CGFloat = 36
    static let parallax: CGFloat = 0.12
    static let imageOverscan: CGFloat = 1.18
    static let restingScale: CGFloat = 0.94
    static let restingOpacity: Double = 0.72
}

struct HomeChapter: Identifiable {
    let id: String
    let index: String
    let title: String
    let detail: String
    let imageName: String
    let action: () -> Void
}

struct HomeChapterRail: View {
    let chapters: [HomeChapter]
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        let calm = reduceMotion // Wert vorab lesen: die Scroll-Closures laufen außerhalb des Main Actors.
        return ScrollView(.horizontal, showsIndicators: false) {
            LazyHStack(spacing: HomeChapterTokens.spacing) {
                ForEach(chapters) { chapter in
                    HomeChapterCard(chapter: chapter)
                        .containerRelativeFrame(.horizontal) { width, _ in width * HomeChapterTokens.widthFraction }
                        .scrollTransition(.interactive, axis: .horizontal) { content, phase in
                            content
                                .scaleEffect(phase.isIdentity || calm ? 1 : HomeChapterTokens.restingScale)
                                .opacity(phase.isIdentity ? 1 : HomeChapterTokens.restingOpacity)
                        }
                }
            }
            .scrollTargetLayout()
        }
        .scrollTargetBehavior(.viewAligned)
        .scrollClipDisabled()
        .accessibilityIdentifier("home.chapters")
    }
}

private struct HomeChapterCard: View {
    let chapter: HomeChapter
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        let calm = reduceMotion
        return Button(action: chapter.action) {
            ZStack(alignment: .bottomLeading) {
                Color.black
                    .overlay {
                        Image(chapter.imageName)
                            .resizable()
                            .scaledToFill()
                            .scaleEffect(HomeChapterTokens.imageOverscan)
                            .visualEffect { effect, proxy in
                                // Parallax: das Bild wandert langsamer als die Karte.
                                let viewport = proxy.bounds(of: .scrollView(axis: .horizontal))
                                let shift = viewport.map { ($0.midX - proxy.size.width / 2) * HomeChapterTokens.parallax } ?? 0
                                return effect.offset(x: calm ? 0 : shift)
                            }
                    }
                    .clipped()
                    .accessibilityHidden(true)
                LinearGradient(stops: [.init(color: .clear, location: 0.35), .init(color: .black.opacity(0.88), location: 1)],
                               startPoint: .top, endPoint: .bottom)
                VStack(alignment: .leading, spacing: 6) {
                    Text(chapter.index)
                        .font(AppTypography.sectionEyebrow).tracking(2.4)
                        .foregroundStyle(.white.opacity(0.7))
                    Text(chapter.title)
                        .font(AppTypography.cinemaEntryTitle(size: HomeChapterTokens.titleSize)).skydownLineHeight(.display)
                        .foregroundStyle(.white)
                        .fixedSize(horizontal: false, vertical: true)
                    HStack(alignment: .firstTextBaseline) {
                        Text(chapter.detail)
                            .font(AppTypography.bodyCaption)
                            .foregroundStyle(.white.opacity(0.78))
                            .fixedSize(horizontal: false, vertical: true)
                        Spacer(minLength: 8)
                        Image(systemName: "arrow.up.right")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(.white.opacity(0.85))
                            .accessibilityHidden(true)
                    }
                }
                .padding(18)
            }
            .frame(height: HomeChapterTokens.height)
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
        .accessibilityIdentifier("home.destination.\(chapter.id)")
    }
}
