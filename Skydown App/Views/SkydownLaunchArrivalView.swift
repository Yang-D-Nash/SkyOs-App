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
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// Kino-Titel entrance: the veil lifts, letterbox bars hold through the title, then open.
    /// Same finite timeline as the opening stage. Controls stay usable throughout.
    @State private var titleProgress: Double = 0
    /// Einstieg als eigener Moment: sofortige Antwort (Haptik, Kamera fährt ins Licht), danach der Wechsel.
    @State private var entering = false
    /// Position des gedrückten Einstiegs; dort geht das Licht auf.
    @State private var entryOrigin: CGPoint?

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
                        .skydownArrivalReveal(titleProgress, SkydownArrivalStageTokens.header)
                        .opacity(entering ? 0 : 1)
                    Spacer(minLength: 0)
                    SkydownOpeningStage(
                        title: AppLocalized.text("launch.arrival.tagline", fallback: "Film & post-production · Hamburg"),
                        message: "")
                        .opacity(entering ? 0 : 1)
                    enterButton
                    destinations(horizontal: horizontalDestinations)
                        .skydownArrivalReveal(titleProgress, SkydownArrivalStageTokens.destinations)
                        .opacity(entering ? 0 : 1)
                }
                // Kamera fährt ins Licht; nur der Einstieg bleibt stehen und wird selbst zum Licht.
                .scaleEffect(entering ? SkydownEntryTokens.pushScale : 1)
                .frame(maxWidth: min(layout.contentMaxWidth, 620))
                .frame(minHeight: max(0, geometry.size.height - 48))
                .padding(.horizontal, layout.horizontalPadding)
                .padding(.top, 16)
                .padding(.bottom, 32)
                .frame(maxWidth: .infinity)
            }
            .coordinateSpace(.named("arrival"))
            .background { nightSky(height: geometry.size.height) }
            .overlay { entryLight(in: geometry.size) }
            .allowsHitTesting(!entering)
            .overlay { SkydownKinoLetterbox(progress: titleProgress, height: geometry.size.height) }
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

    private func enter(_ action: @escaping () -> Void) {
        guard !entering else { return }
        SkydownHaptics.impact(.heavy)
        guard !reduceMotion else { action(); return }
        withAnimation(.easeIn(duration: SkydownEntryTokens.pushDuration), completionCriteria: .logicallyComplete) {
            entering = true
        } completion: { action() }
    }

    /// Licht geht aus dem gedrückten Button auf und füllt den Raum; keine Unschärfe.
    private func entryLight(in size: CGSize) -> some View {
        let diameter = max(size.width, size.height) * SkydownEntryTokens.bloomScale
        let origin = entryOrigin ?? CGPoint(x: size.width / 2, y: size.height * 0.7)
        return Circle()
            .fill(RadialGradient(colors: [Self.cloud.opacity(SkydownEntryTokens.lightOpacity), .clear],
                                 center: .center, startRadius: 0, endRadius: diameter / 2))
            .frame(width: diameter, height: diameter)
            .scaleEffect(entering ? 1 : 0.04)
            .opacity(entering ? 1 : 0)
            .position(origin)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }

    private func recordOrigin(_ frame: CGRect) {
        guard !entering else { return }
        entryOrigin = CGPoint(x: frame.midX, y: frame.midY)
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
        .opacity(0.7)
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
        SkydownArrivalEnterButton(title: AppLocalized.text("launch.arrival.enter", fallback: "Enter"),
                                  progress: titleProgress, entering: entering, ink: Self.night, cloud: Self.cloud) {
            enter(onOpenHome)
        }
        .onGeometryChange(for: CGRect.self) { $0.frame(in: .named("arrival")) } action: { recordOrigin($0) }
        .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: { SkydownArrivalHandoffState.origin = CGPoint(x: $0.midX, y: $0.midY) }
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

/// Einstieg: gleiche Werte auf Android (`LaunchArrivalScreen.kt`).
enum SkydownEntryTokens {
    /// Kurz: der Reveal aus dem Button übernimmt danach (vorher 0,42 s Wartezeit im Licht).
    static let pushDuration: Double = 0.26
    static let pushScale: CGFloat = 1.06
    static let lightOpacity: Double = 0.34
    static let bloomScale: CGFloat = 2.4
}
