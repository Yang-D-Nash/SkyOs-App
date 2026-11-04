import SwiftUI

/// Interactive arrival after the OS launch screen; no startup fetch or forced video.
struct SkydownLaunchArrivalView: View {
    let onOpenHome: () -> Void
    let onOpenMusic: () -> Void
    let onOpenVideography: () -> Void
    let onOpenShop: () -> Void
    let onReplayIntro: () -> Void
    @AppStorage("colorScheme") private var appearance = "system"
    @Environment(\.colorScheme) private var systemScheme
    @Environment(\.dynamicTypeSize) private var typeSize

    private var scheme: ColorScheme {
        appearance == "light" ? .light : (appearance == "dark" ? .dark : systemScheme)
    }

    var body: some View {
        GeometryReader { geometry in
            let layout = SkydownResponsiveLayout(availableWidth: geometry.size.width)
            let horizontalDestinations = geometry.size.width - layout.horizontalPadding * 2 >= 312
                && typeSize < .xxLarge
            ScrollView {
                VStack(alignment: .leading, spacing: SkydownLayout.sectionSpacing) {
                    arrivalHeader

                    SkydownOpeningStage(
                        title: AppLocalized.text("home.hero.business.subtitle", fallback: "Between the street and the horizon."),
                        message: AppLocalized.text("launch.arrival.body", fallback: "Film, music, digital ideas and pieces. Discover the world of Skydown."))

                    SkydownBrandActionButton(
                        title: AppLocalized.text("landing.home.open", fallback: "Open Home"),
                        systemImage: "house",
                        accent: AppColors.text(for: scheme),
                        colorScheme: scheme,
                        action: onOpenHome
                    )
                    .accessibilityIdentifier("launch.open_home")

                    VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingCompact) {
                        Text(AppLocalized.text("launch.arrival.explore", fallback: "Or go directly to"))
                            .font(.subheadline)
                            .foregroundStyle(AppColors.secondaryText(for: scheme))
                        if horizontalDestinations {
                            HStack(alignment: .top, spacing: SkydownLayout.stackSpacingCompact) {
                                destinations(compact: true)
                            }
                        } else {
                            VStack(spacing: SkydownLayout.stackSpacingCompact) {
                                destinations(compact: false)
                            }
                        }
                    }
                }
                .frame(maxWidth: min(layout.contentMaxWidth, 620), alignment: .leading)
                .padding(.horizontal, layout.horizontalPadding)
                .padding(.top, 16)
                .padding(.bottom, 32)
                .frame(maxWidth: .infinity)
            }
            .background(SkydownScreenBackground(colorScheme: scheme, world: .home))
        }
        .preferredColorScheme(appearance == "system" ? nil : scheme)
        .accessibilityIdentifier("launch.arrival")
    }

    private var arrivalHeader: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: SkydownLayout.stackSpacingCompact) {
                brandLabel.fixedSize()
                Spacer(minLength: 0)
                introAction.fixedSize()
            }
            VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingMicro) {
                brandLabel
                introAction
            }
        }
        .foregroundStyle(AppColors.secondaryText(for: scheme))
    }

    private var brandLabel: some View {
        Text("22KYDWN / SKYDOWN").font(AppTypography.sectionEyebrow).tracking(1.2)
    }

    private var introAction: some View {
        Button(action: onReplayIntro) {
            Label(AppLocalized.text("launch.arrival.intro", fallback: "Watch intro"), systemImage: "play.circle")
                .font(.subheadline)
                .padding(.horizontal, SkydownLayout.inlineSurfacePadding)
                .frame(minHeight: SkydownLayout.minimumTouchTarget)
                .skydownCapsuleSurface(colorScheme: scheme, accent: AppColors.secondaryText(for: scheme))
        }
        .buttonStyle(SkydownTactileButtonStyle())
        .accessibilityIdentifier("launch.replay_intro")
    }

    @ViewBuilder
    private func destinations(compact: Bool) -> some View {
        destination("home.utility.music", fallback: "Music", icon: "music.note",
                    detail: "home.explore.music.detail", fallbackDetail: "Artists & releases",
                    world: .music, compact: compact, id: "launch.open_music", action: onOpenMusic)
        destination("home.utility.videos", fallback: "Videos", icon: "play.rectangle",
                    detail: "home.explore.video.detail", fallbackDetail: "Films & projects",
                    world: .video, compact: compact, id: "launch.open_video", action: onOpenVideography)
        destination("home.utility.merch", fallback: "Merch", icon: "bag",
                    detail: "home.explore.shop.detail", fallbackDetail: "Collections & pieces",
                    world: .shop, compact: compact, id: "launch.open_merch", action: onOpenShop)
    }

    private func destination(_ key: String, fallback: String, icon: String,
                             detail: String, fallbackDetail: String, world: SkydownAtmosphereWorld,
                             compact: Bool, id: String,
                             action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingCompact) {
                if compact {
                    HStack {
                        Image(systemName: icon).font(.title3).accessibilityHidden(true)
                        Spacer(minLength: 0)
                        Image(systemName: "arrow.up.right").font(.caption).accessibilityHidden(true)
                    }
                    destinationLabel(key, fallback: fallback, detail: detail, fallbackDetail: fallbackDetail)
                        .frame(minHeight: SkydownLayout.destinationCardMinimumHeight, alignment: .topLeading)
                } else {
                    HStack(spacing: SkydownLayout.cardPadding) {
                        Image(systemName: icon).frame(width: 24).accessibilityHidden(true)
                        destinationLabel(key, fallback: fallback, detail: detail, fallbackDetail: fallbackDetail)
                        Image(systemName: "arrow.up.right").accessibilityHidden(true)
                    }.frame(minHeight: SkydownLayout.destinationCardMinimumHeight)
                }
                Rectangle().fill(LinearGradient(colors: [world.palette(for: scheme).rim, .clear],
                    startPoint: .leading, endPoint: .trailing)).frame(height: 1).accessibilityHidden(true)
            }
            .padding(.vertical, SkydownLayout.stackSpacingMicro)
            .frame(maxWidth: .infinity, alignment: .leading)
            .foregroundStyle(AppColors.text(for: scheme)).contentShape(Rectangle())
        }
        .buttonStyle(SkydownTactileButtonStyle())
        .accessibilityIdentifier(id)
    }

    private func destinationLabel(_ key: String, fallback: String, detail: String, fallbackDetail: String) -> some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingNano) {
            Text(AppLocalized.text(key, fallback: fallback)).font(AppTypography.listTitle)
            Text(AppLocalized.text(detail, fallback: fallbackDetail)).font(AppTypography.bodyCaption)
                .foregroundStyle(AppColors.secondaryText(for: scheme))
        }.frame(maxWidth: .infinity, alignment: .leading).fixedSize(horizontal: false, vertical: true)
    }
}
