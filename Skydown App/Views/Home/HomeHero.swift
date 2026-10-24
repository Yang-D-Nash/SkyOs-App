import SwiftUI

struct HomeMapBackdrop: View {
    let colorScheme: ColorScheme

    var body: some View {
        ZStack {
            HomeBackdropHalo(tint: AppColors.accent(for: colorScheme), size: 280, opacity: colorScheme == .dark ? 0.09 : 0.07)
                .offset(x: 168, y: -138)
            HomeBackdropHalo(tint: AppColors.accentMystic(for: colorScheme), size: 240, opacity: colorScheme == .dark ? 0.10 : 0.08)
                .offset(x: -172, y: 210)
            HomeBackdropHalo(tint: AppColors.accentHighlight(for: colorScheme), size: 320, opacity: colorScheme == .dark ? 0.08 : 0.06)
                .offset(x: 154, y: 498)
        }
        .allowsHitTesting(false)
    }
}

private struct HomeBackdropHalo: View {
    let tint: Color
    let size: CGFloat
    let opacity: Double

    var body: some View {
        ZStack {
            Circle().fill(tint.opacity(opacity)).frame(width: size, height: size).blur(radius: 34)
            ForEach(0..<3, id: \.self) { index in
                Circle()
                    .stroke(tint.opacity(opacity - Double(index) * 0.02), lineWidth: 1)
                    .frame(width: size * (1 - CGFloat(index) * 0.22), height: size * (1 - CGFloat(index) * 0.22))
            }
        }
    }
}

struct HomeHeroIntroCard: View {
    @ObservedObject var viewModel: HomeViewModel
    let colorScheme: ColorScheme
    let onOpenProfile: () -> Void
    let onOpenTrack: () -> Void
    let onOpenVideo: () -> Void
    var hidesThirdPartyMediaSurfaces = false
    @ObservedObject private var screenHeaderSettingsStore = ScreenHeaderSettingsStore.shared

    private enum HeroPriorityTarget { case track, video }

    private var dynamicTitle: String {
        AppLocalized.text("home.hero.title", fallback: "22kydwn")
    }
    private var dynamicSubtitle: String {
        if hidesThirdPartyMediaSurfaces {
            return AppLocalized.text("home.hero.subtitle.review", fallback: "AI, tasks, notes and merch")
        }
        return AppLocalized.text("home.hero.business.subtitle", fallback: "Between the street and the horizon.")
    }
    private var dynamicDetail: String {
        if hidesThirdPartyMediaSurfaces {
            return AppLocalized.text("home.hero.detail.review", fallback: "Create with AI, organize work, and shop from one calm app.")
        }
        return AppLocalized.text("home.hero.business.detail", fallback: "Music, films and original pieces. Discover the work and the people behind it.")
    }
    private var heroPriorityTarget: HeroPriorityTarget {
        let hour = Calendar.current.component(.hour, from: Date())
        return HomeMediaPriority.choose(hasTrack: viewModel.featuredTrack != nil,
                                        hasVideo: viewModel.featuredVideo != nil, hour: hour) == .music ? .track : .video
    }
    private func heroPillTint(for target: HeroPriorityTarget) -> Color {
        let base: Color
        switch target {
        case .track: base = AppColors.accent(for: colorScheme)
        case .video: base = AppColors.accentHighlight(for: colorScheme)
        }
        return base
    }
    private var heroPillOrder: [HeroPriorityTarget] {
        switch heroPriorityTarget {
        case .track: return [.track, .video]
        case .video: return [.video, .track]
        }
    }

    var body: some View {
        BrandHeroSurface(
            colorScheme: colorScheme,
            eyebrow: screenHeaderSettingsStore.settings.resolvedHomeEyebrow ?? "22kydwn",
            title: screenHeaderSettingsStore.settings.resolvedHomeTitle ?? dynamicTitle,
            subtitle: screenHeaderSettingsStore.settings.resolvedHomeSubtitle ?? dynamicSubtitle,
            detail: screenHeaderSettingsStore.settings.resolvedHomeDetail ?? dynamicDetail,
            backgroundImageURL: screenHeaderSettingsStore.settings.resolvedHomeImageURL,
            backgroundImageName: "SkydownCollectiveHome",
            accent: AppColors.accent(for: colorScheme),
            secondaryAccent: AppColors.accentMystic(for: colorScheme),
            marks: [.skyos, .skydown],
            immersive: true,
            edgeToEdge: true,
            cinematic: true,
            onSurfaceTap: onOpenProfile,
            titleRole: .signature
        ) {
            if !hidesThirdPartyMediaSurfaces {
                HStack(alignment: .top, spacing: SkydownLayout.stackSpacingPill) {
                    ForEach(Array(heroPillOrder.enumerated()), id: \.offset) { index, target in
                        let weight: CGFloat = index == 0 ? 1.3 : 1.0
                        Group {
                            switch target {
                            case .track:
                                BrandHeroPill(
                                    text: AppLocalized.text("home.utility.music", fallback: "Music"),
                                    colorScheme: colorScheme,
                                    tint: heroPillTint(for: .track),
                                    opaqueBackground: true,
                                    onTap: onOpenTrack
                                )
                            case .video:
                                BrandHeroPill(
                                    text: AppLocalized.text("home.utility.videos", fallback: "Videos"),
                                    colorScheme: colorScheme,
                                    tint: heroPillTint(for: .video),
                                    opaqueBackground: true,
                                    onTap: onOpenVideo
                                )
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .layoutPriority(weight)
                        .padding(.trailing, index == 0 ? SkydownLayout.stackSpacingTick : SkydownLayout.stackSpacingNone)
                    }
                }
                .padding(.top, SkydownLayout.stackSpacingMicro)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }
}
