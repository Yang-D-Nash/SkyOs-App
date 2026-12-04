import SwiftUI

/// Native implementation of the approved photographic "Filmischer Eintritt".
enum HomeOpeningSceneTokens {
    static let photoHeight: CGFloat = 580
    /// Höhe, um die das Foto unter Statusleiste und obere Leiste reicht (iPhone mit Dynamic Island ≈ 116 pt). Mehr
    /// zoomt das Querformatfoto unnötig auf und schneidet Gesichter ab.
    static let topBleed: CGFloat = 120
    static let accessiblePhotoHeight: CGFloat = 320
    static let sceneWidthScale: CGFloat = 1.5
    static let readingInset: CGFloat = 56
    static let accessibleReadingInset: CGFloat = 24
    static let markWidth: CGFloat = 32
    static let markHeight: CGFloat = 40
    static let scenePadding: CGFloat = 24
    static let brandSpacing: CGFloat = 12
    static let contentSpacing: CGFloat = 12
    static let headlineMinimum: CGFloat = 30
    static let headlineMaximum: CGFloat = 60
    static let headlineWidthScale: CGFloat = 0.15
    /// Ab hier blendet das Foto aus (Anteil der Höhe); Android: `dissolveStart`.
    static let dissolveStart: CGFloat = 0.86
    static var dissolveMask: LinearGradient {
        LinearGradient(stops: [.init(color: .black, location: 0), .init(color: .black, location: dissolveStart),
                               .init(color: .clear, location: 1)], startPoint: .top, endPoint: .bottom)
    }
}

struct HomeOpeningScene<Actions: View>: View {
    let colorScheme: ColorScheme
    let eyebrow: String
    let title: String
    let subtitle: String
    let detail: String
    let imageURL: String?
    let onOpenWork: (() -> Void)?
    let actions: Actions
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var availableWidth: CGFloat = 320

    init(colorScheme: ColorScheme, eyebrow: String, title: String, subtitle: String,
         detail: String, imageURL: String?, onOpenWork: (() -> Void)? = nil,
         @ViewBuilder actions: () -> Actions) {
        self.colorScheme = colorScheme
        self.eyebrow = eyebrow
        self.title = title
        self.subtitle = subtitle
        self.detail = detail
        self.imageURL = imageURL
        self.onOpenWork = onOpenWork
        self.actions = actions()
    }

    private var headlineSize: CGFloat {
        min(HomeOpeningSceneTokens.headlineMaximum,
            max(HomeOpeningSceneTokens.headlineMinimum, availableWidth * HomeOpeningSceneTokens.headlineWidthScale))
    }

    private var sceneHeight: CGFloat {
        typeSize.isAccessibilitySize ? HomeOpeningSceneTokens.accessiblePhotoHeight
            : min(HomeOpeningSceneTokens.photoHeight, max(HomeOpeningSceneTokens.accessiblePhotoHeight,
                availableWidth * HomeOpeningSceneTokens.sceneWidthScale))
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if let onOpenWork {
                Button(action: onOpenWork) { poster }
                    .buttonStyle(HomeCinemaPosterStyle())
                    .accessibilityElement(children: .combine)
                    .accessibilityHint(AppLocalized.text("home.music.explore", fallback: "Explore music"))
                    .accessibilityIdentifier("home.work.open")
            } else { poster }
            actions.padding(.horizontal, HomeOpeningSceneTokens.scenePadding)
                .padding(.bottom, HomeOpeningSceneTokens.scenePadding)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { availableWidth = $0 }
        .accessibilityIdentifier("home.opening.editorial")
    }

    private var poster: some View {
        VStack(alignment: .leading, spacing: 0) {
            HomeBrandSignature()
            Spacer(minLength: typeSize.isAccessibilitySize
                ? HomeOpeningSceneTokens.accessibleReadingInset : HomeOpeningSceneTokens.readingInset)
            VStack(alignment: .leading, spacing: HomeOpeningSceneTokens.contentSpacing) {
                SkydownCinemaHorizon(colorScheme: .dark)
                Text(eyebrow).font(AppTypography.sectionEyebrow)
                    .fixedSize(horizontal: false, vertical: true)
                Text(title).font(AppTypography.cinemaEntryTitle(size: headlineSize)).skydownLineHeight(.display)
                    .tracking(-headlineSize * 0.01).lineSpacing(-4)
                    .shadow(color: .black.opacity(0.48), radius: HomeCinemaFinishTokens.titleShadow, y: 2)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                Text(subtitle).font(AppTypography.heroSubtitle)
                    .fixedSize(horizontal: false, vertical: true)
                if !detail.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
                   detail.normalizedHeroComparisonText != subtitle.normalizedHeroComparisonText {
                    Text(detail).font(AppTypography.bodyCaption)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
        .padding(HomeOpeningSceneTokens.scenePadding)
        .frame(maxWidth: .infinity, minHeight: sceneHeight, alignment: .bottomLeading)
        .foregroundStyle(Color.white)
        .contentShape(Rectangle())
        // Keine Kante: das Foto löst sich nach unten in den gemeinsamen Hintergrund auf, statt auf einer eigenen Fläche zu enden.
        // Premium-Audit 04.12.: Das Foto läuft unter die obere Leiste (wie Apple Music/Netflix) statt unter einem flachen
        // Farbband zu beginnen; Text und Aktionen bleiben im sicheren Bereich. Android: HomeOpeningScene.kt.
        .background {
            // Feste Überlappung nach oben: In der Lazy-Liste kommt ignoresSafeArea nicht an; der Überstand außerhalb
            // des Bildschirms wird vom ScrollView abgeschnitten und zeigt beim Herunterziehen weiter Foto statt Fläche.
            HomeCinemaBackdrop(imageURL: imageURL).mask(HomeOpeningSceneTokens.dissolveMask)
                .padding(.top, -HomeOpeningSceneTokens.topBleed)
        }
        // SKYDOWN Deep: camera viewfinder over the opening photograph.
        .overlay { SkydownCameraHUD() }
    }
}
