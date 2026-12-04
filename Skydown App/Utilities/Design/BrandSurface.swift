import SwiftUI

/// Type-erased `Shape` for home hero (round vs. top-only roundrect).
private struct AnyShape: Shape, @unchecked Sendable {
    private let build: (CGRect) -> Path
    init<S: Shape>(_ shape: S) {
        build = { shape.path(in: $0) }
    }
    func path(in rect: CGRect) -> Path { build(rect) }
}

@inline(__always)
private func skydownHomeHeroContainerShape(immersive: Bool) -> AnyShape {
    if #available(iOS 16, *), immersive {
        return AnyShape(
            UnevenRoundedRectangle(
                topLeadingRadius: SkydownLayout.heroCornerRadius,
                bottomLeadingRadius: 0,
                bottomTrailingRadius: 0,
                topTrailingRadius: SkydownLayout.heroCornerRadius,
                style: .continuous
            )
        )
    } else {
        return AnyShape(
            RoundedRectangle(
                cornerRadius: SkydownLayout.heroCornerRadius,
                style: .continuous
            )
        )
    }
}

enum BrandMark: String, Identifiable {
    case skyos
    case sky22
    case skydown
    case zweizwei
    case skydownX22

    var id: String { rawValue }

    var imageName: String {
        switch self {
        case .skyos:
            return "Sky22BrandLogo"
        case .sky22:
            return "Sky22BrandLogo"
        case .zweizwei:
            return "ZweiZweiBrandLogo"
        case .skydown:
            return "SkydownBrandLogo"
        case .skydownX22:
            return "SkydownX22BrandLogo"
        }
    }

    var label: String {
        switch self {
        case .skyos:
            return NSLocalizedString("brand.system.name", comment: "Brand system name")
        case .sky22:
            return NSLocalizedString("brand.music.name", comment: "Brand music name")
        case .skydown:
            return NSLocalizedString("brand.product.name", comment: "Brand product name")
        case .zweizwei:
            return NSLocalizedString("brand.music.name", comment: "Brand music name")
        case .skydownX22:
            return NSLocalizedString("brand.merch.name", comment: "Brand merch name")
        }
    }
}

enum BrandHeroTitleRole {
    case editorial
    case signature
    case editorialCinema

    var font: Font {
        switch self {
        case .editorial: return AppTypography.sectionTitle
        case .signature: return AppTypography.heroTitle
        case .editorialCinema: return AppTypography.cinemaEditorialTitle
        }
    }
}

struct BrandHeroSurface<Footer: View>: View {
    let colorScheme: ColorScheme
    let eyebrow: String
    let title: String
    let subtitle: String
    let detail: String?
    let backgroundImageURL: String?
    let backgroundImageName: String?
    let accent: Color
    let secondaryAccent: Color
    let marks: [BrandMark]
    /// Flache Unterkante, leichter Schatten — Home-Intro als Atmosphäre statt Karte.
    var immersive: Bool
    /// Primaere Header-Buehne: weniger Card-Rand, ruhigere Tiefe, eigenstaendiger als Standard-Panels.
    var edgeToEdge: Bool
    var cinematic: Bool
    var blendsWithWorld: Bool
    var artDirection: SkydownPhotoArtDirection
    /// Tap auf Titel- und Textbereich (nicht den Footer) — vermeidet verschachtelte Buttons in den Pills.
    var onSurfaceTap: (() -> Void)?
    let titleRole: BrandHeroTitleRole
    let world: SkydownAtmosphereWorld?
    let footer: Footer
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.colorSchemeContrast) private var contrast
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency

    init(
        colorScheme: ColorScheme,
        eyebrow: String,
        title: String,
        subtitle: String,
        detail: String? = nil,
        backgroundImageURL: String? = nil,
        backgroundImageName: String? = nil,
        accent: Color,
        secondaryAccent: Color,
        marks: [BrandMark] = [],
        world: SkydownAtmosphereWorld? = nil,
        immersive: Bool = false,
        edgeToEdge: Bool = false,
        cinematic: Bool = false,
        blendsWithWorld: Bool = false,
        artDirection: SkydownPhotoArtDirection = .world,
        onSurfaceTap: (() -> Void)? = nil,
        titleRole: BrandHeroTitleRole = .editorial,
        @ViewBuilder footer: () -> Footer
    ) {
        self.colorScheme = colorScheme
        self.eyebrow = eyebrow
        self.title = title
        self.subtitle = subtitle
        self.detail = detail
        self.backgroundImageURL = backgroundImageURL
        self.backgroundImageName = backgroundImageName
        self.accent = accent
        self.secondaryAccent = secondaryAccent
        self.marks = marks
        self.immersive = immersive
        self.edgeToEdge = edgeToEdge
        self.cinematic = cinematic
        self.blendsWithWorld = blendsWithWorld
        self.artDirection = artDirection
        self.onSurfaceTap = onSurfaceTap
        self.titleRole = titleRole
        self.world = world
        self.footer = footer()
    }

    var body: some View {
        if titleRole == .editorialCinema || (blendsWithWorld && hasPhotograph) {
            SkydownWorldHeroStage(colorScheme: colorScheme, world: world ?? .home, artDirection: artDirection,
                eyebrow: eyebrow, title: title,
                subtitle: subtitle, detail: detail, imageURL: backgroundImageURL, imageName: backgroundImageName,
                marks: marks, onSurfaceTap: onSurfaceTap, footer: footer)
        } else {
            framedHero
        }
    }

    private var hasPhotograph: Bool {
        !(backgroundImageURL?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ?? true) ||
            !(backgroundImageName?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ?? true)
    }

    private var framedHero: some View {
        let isCompactHero = horizontalSizeClass == .compact
        let capShape = skydownHomeHeroContainerShape(immersive: immersive)
        let remoteImage = backgroundImageURL?.trimmingCharacters(in: .whitespacesAndNewlines)
        let localImage = backgroundImageName?.trimmingCharacters(in: .whitespacesAndNewlines)
        let hasBackgroundImage = !(remoteImage?.isEmpty ?? true) || !(localImage?.isEmpty ?? true)
        let surfaceEffectsAllowed = !reduceTransparency && contrast != .increased
        // Scene light is decorative; text and actions keep semantic contrast colors.
        let sceneKey = world?.palette(for: colorScheme).key ?? accent
        let sceneRim = world?.palette(for: colorScheme).rim ?? secondaryAccent
        let stageColors = surfaceEffectsAllowed ? [
            AppColors.cardBackground(for: colorScheme),
            AppColors.secondaryBackground(for: colorScheme),
            colorScheme == .dark
                ? AppColors.primaryBackground(for: colorScheme)
                : AppColors.cardBackground(for: colorScheme)
        ] : [AppColors.cardBackground(for: colorScheme), AppColors.cardBackground(for: colorScheme)]
        let titleColor = hasBackgroundImage ? Color.white : AppColors.text(for: colorScheme)
        let subtitleColor = hasBackgroundImage ? Color.white.opacity(0.84) : AppColors.secondaryText(for: colorScheme).opacity(0.96)
        let detailColor = hasBackgroundImage ? Color.white.opacity(0.86) : AppColors.text(for: colorScheme).opacity(0.86)
        let titleShadowColor = hasBackgroundImage ? Color.black.opacity(colorScheme == .dark ? 0.32 : 0.24) : .clear
        let subtitleShadowColor = hasBackgroundImage ? Color.black.opacity(colorScheme == .dark ? 0.28 : 0.18) : .clear
        let shouldShowEyebrow = !eyebrow.isEmpty && !title.lowercased().hasPrefix(eyebrow.lowercased())
        let shouldShowDetail = {
            guard let detail, !detail.isEmpty else { return false }
            return detail.normalizedHeroComparisonText != subtitle.normalizedHeroComparisonText
        }()

        return VStack(alignment: .leading, spacing: isCompactHero ? 11 : 14) {
            if cinematic && hasBackgroundImage {
                Color.clear.frame(height: dynamicTypeSize.isAccessibilitySize
                    ? SkydownCinemaTokens.accessibleBreathingRoom : SkydownCinemaTokens.imageBreathingRoom)
                    .accessibilityHidden(true)
            }
            HStack(alignment: .top, spacing: isCompactHero ? 10 : 14) {
                VStack(alignment: .leading, spacing: isCompactHero ? 6 : 8) {
                    HStack(alignment: .center, spacing: SkydownLayout.stackSpacingMicro) {
                        if isCompactHero, let mark = marks.first {
                            Image(mark.imageName).resizable().renderingMode(.original).scaledToFit()
                                .frame(width: 32, height: 32).accessibilityHidden(true)
                        }
                        if shouldShowEyebrow {
                            Text(eyebrow.uppercased())
                                .font(AppTypography.heroEyebrow)
                                .tracking(1.15)
                                .foregroundColor(hasBackgroundImage ? Color.white.opacity(0.92) : accent)
                                .shadow(color: titleShadowColor.opacity(0.45), radius: 4, y: 2)
                        }

                        Capsule(style: .continuous)
                            .fill(
                                LinearGradient(
                                    colors: [
                                        Color.white.opacity(colorScheme == .dark ? 0.28 : 0.72),
                                        accent.opacity(0.78),
                                        secondaryAccent.opacity(0.32)
                                    ],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .frame(width: isCompactHero ? 36 : 46, height: 3)
                    }

                    Text(title)
                        .font(cinematic && titleRole == .signature ? AppTypography.cinemaSignature : titleRole.font)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityAddTraits(.isHeader)
                        .skydownLineHeight(titleRole == .signature ? .spray : .display)
                        .foregroundColor(titleColor)
                        .multilineTextAlignment(.leading)
                        .shadow(color: titleShadowColor, radius: 7, y: 3)

                    Text(subtitle)
                        .font(cinematic ? AppTypography.sectionHeadline : AppTypography.heroSubtitle)
                        .lineSpacing(3)
                        .foregroundColor(subtitleColor)
                        .shadow(color: subtitleShadowColor, radius: 5, y: 2)
                        .fixedSize(horizontal: false, vertical: true)

                    if let detail, shouldShowDetail {
                        Text(detail)
                            .font(AppTypography.editorialCaption)
                            .foregroundColor(detailColor)
                            .padding(.top, 1)
                            .shadow(color: subtitleShadowColor.opacity(0.45), radius: 4, y: 2)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }

                if !marks.isEmpty && !isCompactHero {
                    VStack(spacing: SkydownLayout.stackSpacingMicro) {
                        ForEach(marks.prefix(2)) { mark in
                            BrandMarkTile(
                                mark: mark,
                                colorScheme: colorScheme,
                                isFeatured: marks.count == 1
                            )
                        }
                    }
                    .frame(width: marks.count == 1 ? 96 : 88)
                }
            }
            .contentShape(Rectangle())
            .modifier(SkydownOptionalHeroHeaderTapModifier(onSurfaceTap: onSurfaceTap))

            footer
                .padding(.top, isCompactHero ? 2 : 4)
        }
        .padding(.horizontal, isCompactHero ? SkydownLayout.cardPadding : SkydownLayout.heroPadding)
        .padding(.vertical, isCompactHero ? 15 : (SkydownLayout.heroPadding + 1))
        .frame(maxWidth: .infinity, alignment: .leading)
        .background {
            ZStack {
                // An opaque stage keeps text and controls independent of the world canvas.
                capShape.fill(AppColors.primaryBackground(for: colorScheme))
                capShape
                    .fill(
                        LinearGradient(
                            colors: stageColors,
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )

                if surfaceEffectsAllowed {
                    // A lit right-hand plane gives the hero scale without washing the reading axis.
                    capShape.fill(
                        LinearGradient(
                            stops: [
                                .init(color: .clear, location: 0),
                                .init(color: .clear, location: 0.54),
                                .init(color: sceneKey.opacity(colorScheme == .dark ? 0.22 : 0.10), location: 0.545),
                                .init(color: sceneRim.opacity(colorScheme == .dark ? 0.12 : 0.06), location: 1)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    capShape.fill(
                        RadialGradient(
                            colors: [
                                sceneKey.opacity(colorScheme == .dark ? 0.24 : 0.14),
                                sceneRim.opacity(colorScheme == .dark ? 0.06 : 0.03),
                                .clear
                            ],
                            center: UnitPoint(x: 0.96, y: 0.02),
                            startRadius: 0,
                            endRadius: 360
                        )
                    )
                    capShape.fill(
                        LinearGradient(
                            colors: [
                                AppColors.luminanceLift(for: colorScheme).opacity(colorScheme == .dark ? 0.09 : 0.24),
                                .clear,
                                AppColors.cinematicShadow(for: colorScheme).opacity(colorScheme == .dark ? 0.20 : 0.04)
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                }

                if hasBackgroundImage {
                    // White foreground remains readable while offline/loading or on an invalid URL.
                    capShape.fill(Color.black)
                    Group {
                        if let remoteImage, !remoteImage.isEmpty, let url = URL(string: remoteImage) {
                            AsyncImage(url: url) { phase in
                                if case .success(let image) = phase {
                                    image.resizable().scaledToFill()
                                } else if let localImage, !localImage.isEmpty {
                                    Image(localImage).resizable().scaledToFill()
                                } else {
                                    Color.clear
                                }
                            }
                        } else if let localImage, !localImage.isEmpty {
                            Image(localImage).resizable().scaledToFill()
                        }
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .clipShape(capShape)
                    .accessibilityHidden(true)

                    capShape
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color.white.opacity(colorScheme == .dark ? 0.10 : 0.10),
                                    Color.black.opacity(colorScheme == .dark ? 0.08 : 0.08),
                                    accent.opacity(colorScheme == .dark ? 0.08 : 0.07),
                                    secondaryAccent.opacity(colorScheme == .dark ? 0.06 : 0.05)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )

                    if cinematic {
                        SkydownCinemaScrim(accent: secondaryAccent).clipShape(capShape)
                        SkydownCinemaFrame(accent: accent).clipShape(capShape)
                    } else {
                        capShape.fill(Color.black.opacity(0.45))
                    }

                    if surfaceEffectsAllowed {
                        capShape
                            .fill(
                                RadialGradient(
                                    colors: [
                                        Color.white.opacity(colorScheme == .dark ? 0.08 : 0.14),
                                        accent.opacity(colorScheme == .dark ? 0.08 : 0.10),
                                        .clear
                                    ],
                                    center: .topLeading,
                                    startRadius: 8,
                                    endRadius: 280
                                )
                            )
                    }
                }
            }
        }
        .clipShape(capShape)
        .shadow(
            color: immersive || !surfaceEffectsAllowed ? .clear : AppColors.cinematicShadow(for: colorScheme).opacity(colorScheme == .dark ? 0.36 : 0.16),
            radius: edgeToEdge ? 12 : 18,
            y: edgeToEdge ? 5 : 9
        )
        .shadow(
            color: immersive || !surfaceEffectsAllowed ? .clear : AppColors.cinematicShadow(for: colorScheme).opacity(colorScheme == .dark ? 0.32 : 0.10),
            radius: 2,
            y: 2
        )
        .skydownArrivalLight(shape: capShape, accent: accent, topOnly: immersive)
        .overlay {
            if !immersive {
                capShape
                    .stroke(
                        LinearGradient(
                            colors: [
                                contrast == .increased ? accent : AppColors.luminanceLift(for: colorScheme).opacity(colorScheme == .dark ? 0.48 : 0.90),
                                accent.opacity(contrast == .increased ? 1 : (colorScheme == .dark ? 0.42 : 0.26)),
                                contrast == .increased ? accent : AppColors.cinematicShadow(for: colorScheme).opacity(colorScheme == .dark ? 0.64 : 0.22)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: contrast == .increased ? 2 : 1
                    )
                    .allowsHitTesting(false)
            }
        }
        .overlay(alignment: .topLeading) {
            if !immersive {
                Capsule(style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [
                                Color.white.opacity(colorScheme == .dark ? 0.28 : 0.78),
                                accent.opacity(0.72),
                                secondaryAccent.opacity(0.36)
                            ],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .frame(width: 72, height: 3)
                    .padding(.top, 14)
                    .padding(.leading, 18)
                    .opacity(0.92)
                    .allowsHitTesting(false)
            }
        }
    }
}

extension String {
    var normalizedHeroComparisonText: String {
        lowercased()
            .replacingOccurrences(of: "[^\\p{L}\\p{N}]+", with: " ", options: .regularExpression)
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }
}

/// Optionaler Tap auf den Hero-Textblock; Footer bleibt separat (Pills/Badges).
private struct SkydownOptionalHeroHeaderTapModifier: ViewModifier {
    let onSurfaceTap: (() -> Void)?

    func body(content: Content) -> some View {
        if let onSurfaceTap {
            content
                .onTapGesture(perform: onSurfaceTap)
                .accessibilityElement(children: .combine)
                .accessibilityAddTraits(.isButton)
                .accessibilityAction { onSurfaceTap() }
        } else {
            content
        }
    }
}

struct BrandHeroPill: View {
    let text: String
    let colorScheme: ColorScheme
    let tint: Color
    var opaqueBackground = false
    var onTap: () -> Void = {}

    var body: some View {
        Button(action: onTap) {
            pillContent
        }
        .buttonStyle(SkydownTactileButtonStyle())
    }

    private var pillContent: some View {
        HStack(spacing: SkydownLayout.stackSpacingMicro) {
            Text(text)
                .font(AppTypography.editorialCaption)
                .tracking(0.35)
                .fixedSize(horizontal: false, vertical: true)
                .layoutPriority(1)
            Image(systemName: "arrow.up.right")
                .font(.caption2.weight(.heavy))
                .padding(5)
                .background(
                    Circle()
                        .fill(tint.opacity(colorScheme == .dark ? 0.18 : 0.14))
                )
        }
        .foregroundColor(tint)
        .padding(.horizontal, 14)
        .padding(.vertical, 9)
        .frame(minHeight: SkydownLayout.minimumTouchTarget)
        .skydownCapsuleSurface(colorScheme: colorScheme, accent: tint)
        .background(opaqueBackground ? AppColors.secondaryBackground(for: colorScheme) : .clear, in: Capsule())
    }
}

struct SkydownMetaLabel: View {
    let text: String
    let tint: Color
    var onTap: () -> Void = {}

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: SkydownLayout.stackSpacingDense) {
                Capsule(style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [
                                tint.opacity(0.92),
                                tint.opacity(0.52)
                            ],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .frame(width: 12, height: 4)

                Text(text)
                    .font(AppTypography.editorialFootnote)
                    .tracking(0.25)
                    .foregroundColor(tint.opacity(0.92))
            }
            .padding(.vertical, 2)
        }
        .buttonStyle(.plain)
        .skydownTactileAction()
    }
}

private struct BrandMarkTile: View {
    let mark: BrandMark
    let colorScheme: ColorScheme
    let isFeatured: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingDense) {
            Image(mark.imageName).resizable().renderingMode(.original).scaledToFit()
                .frame(maxWidth: .infinity).frame(height: isFeatured ? 58 : 42)
            Text(mark.label).font(AppTypography.editorialFootnote)
                .foregroundColor(AppColors.text(for: colorScheme))
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(isFeatured ? 9 : 8)
    }
}
