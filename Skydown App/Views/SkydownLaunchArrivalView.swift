import SwiftUI

/// SKYDOWN Deep arrival: the skyline mark over a night sky, one way in, quiet direct routes.
/// Interactive after the OS launch screen; no startup fetch, forced video or timed delay.
struct SkydownLaunchArrivalView: View {
    let onOpenHome: () -> Void
    let onOpenMusic: () -> Void
    let onOpenVideography: () -> Void
    let onOpenShop: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// Kino-Titel entrance: the veil lifts, letterbox bars hold through the title, then open.
    /// Same finite timeline as the opening stage. Controls stay usable throughout.
    @State private var titleProgress: Double = 0
    @State private var entering = false

    /// The arrival is always night: brand colours from the SKYDOWN skyline logo.
    private let scheme: ColorScheme = .dark
    private static let night = SkydownArrivalHandoffTokens.night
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
                        .skydownArrivalReveal(titleProgress, SkydownArrivalStageTokens.header)
                    Spacer(minLength: 0)
                    SkydownOpeningStage(
                        title: AppLocalized.text("launch.arrival.tagline", fallback: "Film & post-production · Hamburg"),
                        message: "")
                    enterButton
                    destinations(horizontal: horizontalDestinations)
                        .skydownArrivalReveal(titleProgress, SkydownArrivalStageTokens.destinations)
                }
                .frame(maxWidth: min(layout.contentMaxWidth, 620))
                .frame(minHeight: max(0, geometry.size.height - 48))
                .padding(.horizontal, layout.horizontalPadding)
                .padding(.top, 16)
                .padding(.bottom, 32)
                .frame(maxWidth: .infinity)
            }
            .background {
                nightSky(height: geometry.size.height)
                    .overlay { SkydownKinoLetterbox(progress: titleProgress, height: geometry.size.height) }
            }
            .allowsHitTesting(!entering)
            .accessibilityHidden(entering)
        }
        .onAppear {
            guard titleProgress < 1 else { return }
            if reduceMotion { titleProgress = 1 } else {
                withAnimation(.linear(duration: SkydownTitleRevealTokens.durationMillis / 1000)) { titleProgress = 1 }
            }
        }
        .environment(\.colorScheme, scheme)
        .preferredColorScheme(.dark)
        .accessibilityIdentifier("launch.arrival")
    }

    private func enter(_ action: () -> Void) {
        guard !entering else { return }
        entering = true
        SkydownHaptics.impact(.soft)
        action()
    }

    private func nightSky(height: CGFloat) -> some View {
        ZStack {
            Self.night
            RadialGradient(stops: [.init(color: Self.dusk, location: 0), .init(color: Self.navy, location: 0.45),
                                   .init(color: Self.night, location: 1)],
                           center: .init(x: 0.5, y: 0.36), startRadius: 0, endRadius: max(height * 0.62, 1))
            Image("SkydownFilmGrain").resizable(resizingMode: .tile).blendMode(.overlay).opacity(0.10)
        }
        // One static GPU texture: the grain blend is not recomputed while the title animates above it.
        .drawingGroup()
        .ignoresSafeArea()
        .accessibilityHidden(true)
    }

    private var arrivalHeader: some View {
        // Intro-Video entfernt (Owner 04.12.): nur noch die Marke, gleiche Höhe wie vorher mit dem Intro-Link.
        HStack(spacing: SkydownLayout.stackSpacingCompact) {
            brandLabel
            Spacer(minLength: 0)
        }
        .frame(minHeight: SkydownLayout.minimumTouchTarget)
        .foregroundStyle(AppColors.secondaryText(for: scheme))
        .opacity(0.7)
    }

    private var brandLabel: some View {
        Text("SKYDOWN")
            .font(.custom(SkydownFonts.editorial.postScriptName, size: 28, relativeTo: .title3))
            .accessibilityAddTraits(.isHeader)
    }

    private var enterButton: some View {
        SkydownArrivalEnterButton(title: AppLocalized.text("launch.arrival.enter", fallback: "Enter"),
                                  progress: titleProgress, ink: Self.night, cloud: Self.cloud) {
            enter(onOpenHome)
        }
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
        Button { enter(action) } label: {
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
