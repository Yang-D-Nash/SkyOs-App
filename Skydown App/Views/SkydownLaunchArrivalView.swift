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
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    private var scheme: ColorScheme {
        appearance == "light" ? .light : (appearance == "dark" ? .dark : systemScheme)
    }

    var body: some View {
        GeometryReader { geometry in
            let layout = SkydownResponsiveLayout(availableWidth: geometry.size.width)
            ScrollView {
                VStack(alignment: .leading, spacing: 28) {
                    HStack {
                        Text("22KYDWN / SKYDOWN")
                            .font(AppTypography.sectionEyebrow)
                            .tracking(1.2)
                        Spacer(minLength: 12)
                        Button(action: onReplayIntro) {
                            Label(AppLocalized.text("launch.arrival.intro", fallback: "Watch intro"), systemImage: "play.circle")
                                .font(.subheadline)
                                .frame(minHeight: SkydownLayout.minimumTouchTarget)
                        }
                        .accessibilityIdentifier("launch.replay_intro")
                    }
                    .foregroundStyle(AppColors.secondaryText(for: scheme))

                    VStack(alignment: .leading, spacing: 16) {
                        Text(AppLocalized.text("launch.arrival.title", fallback: "Your world.\nYour next chapter."))
                            .font(AppTypography.sectionTitle)
                            .foregroundStyle(AppColors.text(for: scheme))
                            .fixedSize(horizontal: false, vertical: true)
                            .accessibilityAddTraits(.isHeader)
                        Text(AppLocalized.text("launch.arrival.body", fallback: "Film, music, digital ideas and pieces. Discover the world of Skydown."))
                            .font(.body)
                            .foregroundStyle(AppColors.secondaryText(for: scheme))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .padding(.top, dynamicTypeSize.isAccessibilitySize ? 12 : SkydownCinemaTokens.arrivalTitleInset)

                    // The original is already a local asset. Its luminance mask removes
                    // the opaque black canvas without mutating or downloading the logo.
                    AppColors.accent(for: scheme)
                        .mask {
                            Image("SkydownBrandLogo")
                                .resizable()
                                .scaledToFit()
                                .luminanceToAlpha()
                        }
                        .frame(height: dynamicTypeSize.isAccessibilitySize
                               ? SkydownCinemaTokens.accessibleLogoHeight : SkydownCinemaTokens.arrivalLogoHeight)
                        .accessibilityHidden(true)

                    SkydownBrandActionButton(
                        title: AppLocalized.text("landing.home.open", fallback: "Open Home"),
                        systemImage: "house",
                        accent: AppColors.accent(for: scheme),
                        colorScheme: scheme,
                        action: onOpenHome
                    )
                    .accessibilityIdentifier("launch.open_home")

                    VStack(alignment: .leading, spacing: 12) {
                        Text(AppLocalized.text("launch.arrival.explore", fallback: "Or go directly to"))
                            .font(.subheadline)
                            .foregroundStyle(AppColors.secondaryText(for: scheme))
                        destination("home.utility.music", fallback: "Music", icon: "music.note",
                                    detail: "home.explore.music.detail", fallbackDetail: "Artists & releases",
                                    id: "launch.open_music", action: onOpenMusic)
                        destination("home.utility.videos", fallback: "Videos", icon: "play.rectangle",
                                    detail: "home.explore.video.detail", fallbackDetail: "Films & projects",
                                    id: "launch.open_video", action: onOpenVideography)
                        destination("home.utility.merch", fallback: "Merch", icon: "bag",
                                    detail: "home.explore.shop.detail", fallbackDetail: "Collections & pieces",
                                    id: "launch.open_merch", action: onOpenShop)
                    }
                }
                .frame(maxWidth: min(layout.contentMaxWidth, 620), alignment: .leading)
                .padding(.horizontal, layout.horizontalPadding)
                .padding(.top, 16)
                .padding(.bottom, 32)
                .frame(maxWidth: .infinity)
            }
            .background {
                AppColors.screenGradient(for: scheme)
                    .overlay {
                        SkydownAtmosphereBackdrop(colorScheme: scheme, world: .home, showsBrandMark: false)
                    }
                    .overlay(alignment: .top) {
                        Image("SkydownStreetArrival")
                            .resizable()
                            .scaledToFill()
                            .frame(width: geometry.size.width, height: 360)
                            .clipped()
                            .opacity(scheme == .dark ? 0.55 : 0.30)
                            .mask {
                                LinearGradient(colors: [.white.opacity(0.35), .white, .clear],
                                               startPoint: .top, endPoint: .bottom)
                            }
                            .allowsHitTesting(false)
                            .accessibilityHidden(true)
                    }
                    .ignoresSafeArea()
            }
        }
        .preferredColorScheme(appearance == "system" ? nil : scheme)
        .accessibilityIdentifier("launch.arrival")
    }

    private func destination(_ key: String, fallback: String, icon: String,
                             detail: String, fallbackDetail: String, id: String,
                             action: @escaping () -> Void) -> some View {
        SkydownDestinationCard(
            title: AppLocalized.text(key, fallback: fallback), systemImage: icon,
            tint: AppColors.accent(for: scheme), colorScheme: scheme,
            subtitle: AppLocalized.text(detail, fallback: fallbackDetail), action: action
        )
        .accessibilityIdentifier(id)
    }
}
