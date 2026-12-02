import SwiftUI

/// SKYDOWN Deep arrival: the skyline mark over a night sky, one way in, quiet direct routes.
/// Interactive after the OS launch screen; no startup fetch, forced video or timed delay.
struct SkydownLaunchArrivalView: View {
    let onOpenHome: () -> Void
    let onOpenMusic: () -> Void
    let onOpenVideography: () -> Void
    let onOpenShop: () -> Void
    let onReplayIntro: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize

    /// The arrival is always night: brand colours from the SKYDOWN skyline logo.
    private let scheme: ColorScheme = .dark
    private static let night = Color(red: 4 / 255, green: 6 / 255, blue: 11 / 255)
    private static let navy = Color(red: 10 / 255, green: 22 / 255, blue: 38 / 255)
    private static let dusk = Color(red: 20 / 255, green: 39 / 255, blue: 61 / 255)
    private static let cloud = Color(red: 201 / 255, green: 216 / 255, blue: 230 / 255)

    var body: some View {
        GeometryReader { geometry in
            let layout = SkydownResponsiveLayout(availableWidth: geometry.size.width)
            let horizontalDestinations = geometry.size.width - layout.horizontalPadding * 2 >= 312
                && typeSize < .xxLarge
            ScrollView {
                VStack(spacing: SkydownLayout.sectionSpacing) {
                    arrivalHeader
                    Spacer(minLength: 0)
                    SkydownOpeningStage(
                        title: AppLocalized.text("launch.arrival.tagline", fallback: "Film & post-production · Hamburg"),
                        message: "")
                    enterButton
                    destinations(horizontal: horizontalDestinations)
                }
                .frame(maxWidth: min(layout.contentMaxWidth, 620))
                .frame(minHeight: max(0, geometry.size.height - 48))
                .padding(.horizontal, layout.horizontalPadding)
                .padding(.top, 16)
                .padding(.bottom, 32)
                .frame(maxWidth: .infinity)
            }
            .background { nightSky(height: geometry.size.height) }
        }
        .environment(\.colorScheme, scheme)
        .preferredColorScheme(.dark)
        .accessibilityIdentifier("launch.arrival")
    }

    private func nightSky(height: CGFloat) -> some View {
        ZStack {
            Self.night
            RadialGradient(stops: [.init(color: Self.dusk, location: 0), .init(color: Self.navy, location: 0.45),
                                   .init(color: Self.night, location: 1)],
                           center: .init(x: 0.5, y: 0.36), startRadius: 0, endRadius: max(height * 0.62, 1))
            Image("SkydownFilmGrain").resizable(resizingMode: .tile).blendMode(.overlay).opacity(0.10)
        }
        .ignoresSafeArea()
        .accessibilityHidden(true)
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
        Text("22KYDWN / SKYDOWN").font(AppTypography.sectionEyebrow).tracking(1.6)
    }

    private var introAction: some View {
        Button(action: onReplayIntro) {
            Label(AppLocalized.text("launch.arrival.intro", fallback: "Watch intro"), systemImage: "play.circle")
                .font(.subheadline)
                .padding(.horizontal, SkydownLayout.inlineSurfacePadding)
                .frame(minHeight: SkydownLayout.minimumTouchTarget)
        }
        .buttonStyle(SkydownTactileButtonStyle())
        .accessibilityIdentifier("launch.replay_intro")
    }

    private var enterButton: some View {
        Button(action: onOpenHome) {
            Text(AppLocalized.text("launch.arrival.enter", fallback: "Enter"))
                .font(.body.weight(.semibold))
                .foregroundStyle(Self.night)
                .padding(.horizontal, 32)
                .frame(minWidth: 220, minHeight: 54)
                .background(Capsule().fill(Self.cloud))
        }
        .buttonStyle(SkydownTactileButtonStyle())
        .accessibilityIdentifier("launch.open_home")
    }

    @ViewBuilder
    private func destinations(horizontal: Bool) -> some View {
        let routes = Group {
            destination("home.utility.music", fallback: "Music", id: "launch.open_music", action: onOpenMusic)
            destination("home.utility.videos", fallback: "Videos", id: "launch.open_video", action: onOpenVideography)
            destination("home.utility.merch", fallback: "Merch", id: "launch.open_merch", action: onOpenShop)
        }
        if horizontal {
            HStack(spacing: SkydownLayout.stackSpacingRelaxed) { routes }
        } else {
            VStack(spacing: SkydownLayout.stackSpacingMicro) { routes }
        }
    }

    private func destination(_ key: String, fallback: String, id: String,
                             action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(AppLocalized.text(key, fallback: fallback).uppercased())
                .font(AppTypography.sectionEyebrow).tracking(2.4)
                .foregroundStyle(AppColors.secondaryText(for: scheme))
                .frame(minHeight: SkydownLayout.minimumTouchTarget)
                .contentShape(Rectangle())
        }
        .buttonStyle(SkydownTactileButtonStyle())
        .accessibilityIdentifier(id)
    }
}
