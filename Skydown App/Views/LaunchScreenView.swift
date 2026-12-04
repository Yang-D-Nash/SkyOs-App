//
//  LaunchScreenView.swift
//  Skydown App
//
//  Created by Yang D. Nash on 21.08.25.
//

import AVFoundation
import SwiftUI
import UIKit

struct LaunchScreenView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.scenePhase) private var scenePhase
    @State private var phase: LaunchPhase = .landing
    @State private var player: AVPlayer?
    @StateObject private var introOwnership = IntroPlaybackOwnership()
    @State private var hasCompletedIntro = false
    @State private var hasTrackedOnboardingStarted = false
    @State private var hasTrackedOnboardingCompleted = false
    @State private var hasTrackedFirstValueMoment = false
    @State private var showIntroUnavailable = false
    @State private var introChromeVisible = false
    private let growthTracker = MembershipAnalyticsTracker()

    init() {
        let launchArguments = ProcessInfo.processInfo.arguments
        if launchArguments.contains("-ui_test_start_main_shell") {
            _phase = State(initialValue: .shell(.hub))
            _hasCompletedIntro = State(initialValue: true)
        } else if launchArguments.contains("-skydown_show_intro_video") {
            _phase = State(initialValue: .intro)
        } else if launchArguments.contains(where: { $0.hasPrefix("-ui_test") }) {
            _phase = State(initialValue: .landing)
            _hasCompletedIntro = State(initialValue: true)
        } else {
            _phase = State(initialValue: .landing)
            _hasCompletedIntro = State(initialValue: true)
        }
    }

    var body: some View {
        Group {
            switch phase {
            case .intro:
                introContent
            case .landing:
                SkydownLaunchArrivalView(
                    onOpenHome: { openShell(tab: .hub) },
                    onOpenMusic: { openShell(tab: .zweizwei) },
                    onOpenVideography: { openShell(tab: .skydown) },
                    onOpenShop: { openShell(tab: .merch) },
                    onReplayIntro: replayIntro
                )
                .transition(reduceMotion ? .opacity : .skydownArrivalRecede)
            case .shell(let initialTab):
                MainTabView(initialTab: initialTab)
                    .transition(reduceMotion ? .opacity : .skydownArrivalReveal)
                    .zIndex(1)
            }
        }
        .alert(AppLocalized.text("launch.intro.unavailable.title", fallback: "Intro unavailable"),
               isPresented: $showIntroUnavailable) {
            Button(AppLocalized.text("common.close", fallback: "Close"), role: .cancel) {}
        } message: {
            Text(AppLocalized.text("launch.intro.unavailable.message",
                fallback: "This app version does not include the intro. You can open every section directly."))
        }
        .onAppear {
            guard case .intro = phase else { return }
            guard player == nil else { return }
            if !hasTrackedOnboardingStarted {
                hasTrackedOnboardingStarted = true
                growthTracker.track("onboarding_started", surface: "launch_intro")
            }
            if let url = Bundle.main.url(forResource: "Intro Launch", withExtension: "mp4") {
                prepareIntro(url)
            } else {
                skydownDebugLog("Video 'Intro Launch.mp4' nicht gefunden!")
                transitionToLanding()
            }
        }
        .onDisappear {
            introOwnership.update(visible: false, foreground: false)
        }
        .onChange(of: scenePhase) { _, next in
            if case .intro = phase {
                introOwnership.update(visible: true, foreground: next == .active)
                if next != .active { transitionToLanding() }
            }
        }
    }

    @ViewBuilder
    private var introContent: some View {
        if let player = player {
            ZStack {
                Color.black
                    .ignoresSafeArea()

                IntroVideoSurface(player: player)
                    .ignoresSafeArea()

                LinearGradient(
                    colors: [
                        Color.black.opacity(0.10),
                        Color.clear,
                        Color.black.opacity(0.18)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()

                VStack {
                    HStack {
                        Spacer()
                        Button(action: transitionToLanding) {
                            Label(
                                AppLocalized.text("common.close", fallback: "Close"),
                                systemImage: "xmark"
                            )
                            .font(.caption.weight(.semibold))
                            .foregroundColor(.white.opacity(0.94))
                            .padding(.horizontal, 14)
                            .frame(minHeight: 44)
                            .background(.black.opacity(0.46), in: Capsule(style: .continuous))
                        }
                        .buttonStyle(SkydownTactileButtonStyle())
                        // Schwebt nach dem ersten Bild weich herein statt hart dazustehen; Reduce Motion = sofort.
                        .opacity(introChromeVisible ? 1 : 0)
                        .offset(y: introChromeVisible ? 0 : -10)
                        .onAppear {
                            withAnimation(reduceMotion ? nil : .spring(response: 0.5, dampingFraction: 0.85).delay(0.6)) {
                                introChromeVisible = true
                            }
                        }
                        .onDisappear { introChromeVisible = false }
                        .accessibilityIdentifier("launch.intro.close")
                    }
                    Spacer()
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
            }
            .onAppear {
                guard self.player === player else { return }
                introOwnership.update(visible: true, foreground: scenePhase == .active)
            }
            .onDisappear {
                guard self.player === player else { return }
                introOwnership.update(visible: false, foreground: scenePhase == .active)
            }
            .onReceive(introOwnership.$interruptedAttempt) { attempt in
                guard case .intro = phase, self.player === player,
                      let attempt, attempt == introOwnership.currentAttempt else { return }
                transitionToLanding()
            }
            .onReceive(
                NotificationCenter.default.publisher(
                    for: .AVPlayerItemDidPlayToEndTime,
                    object: player.currentItem
                )
            ) { _ in
                guard self.player === player else { return }
                transitionToLanding()
            }
            .onReceive(
                NotificationCenter.default.publisher(
                    for: .AVPlayerItemFailedToPlayToEndTime,
                    object: player.currentItem
                )
            ) { _ in
                guard self.player === player else { return }
                transitionToLanding()
            }
        } else {
            Color.black
                .ignoresSafeArea()
        }
    }

    private func prepareIntro(_ url: URL) {
        introOwnership.stop()
        let next = AVPlayer(url: url)
        next.volume = 1.0; next.isMuted = false
        player = next
        introOwnership.bind(play: { [weak next] in next?.play() }, pause: { [weak next] in next?.pause() },
            configureAudio: Self.configureIntroAudioSession)
    }

    private static func configureIntroAudioSession() -> Bool {
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playback, mode: .moviePlayback, options: [])
            try session.setActive(true)
            return true
        } catch {
            skydownDebugLog("Audio-Session für Intro konnte nicht aktiviert werden: \(error.localizedDescription)")
            return false
        }
    }

    private func transitionToLanding() {
        guard !hasCompletedIntro else { return }
        hasCompletedIntro = true
        if !hasTrackedOnboardingCompleted {
            hasTrackedOnboardingCompleted = true
            growthTracker.track("onboarding_completed", surface: "launch_landing")
        }
        introOwnership.stop()
        player = nil
        withAnimation(SkydownMotion.preferredContentReveal(accessibilityReduceMotion: reduceMotion)) {
            phase = .landing
        }
    }

    private func replayIntro() {
        guard let url = Bundle.main.url(forResource: "Intro Launch", withExtension: "mp4") else {
            showIntroUnavailable = true
            skydownDebugLog("Video 'Intro Launch.mp4' nicht gefunden!")
            return
        }
        prepareIntro(url)
        hasCompletedIntro = false
        growthTracker.track("intro_replayed", surface: "launch_landing")
        withAnimation(SkydownMotion.preferredContentReveal(accessibilityReduceMotion: reduceMotion)) {
            phase = .intro
        }
    }

    private func openShell(tab: MainTab) {
        if !hasTrackedFirstValueMoment {
            hasTrackedFirstValueMoment = true
            growthTracker.track("first_value_moment", surface: "launch_entry_\(surfaceName(for: tab))")
        }
        // Landung: das Einstiegslicht löst sich über Home auf, weicher Haptik-Impuls beim Aufsetzen.
        if !reduceMotion { SkydownHaptics.impact(.soft) }
        withAnimation(reduceMotion ? SkydownMotion.preferredScreenTransition(accessibilityReduceMotion: true) : .skydownArrivalHandoff) {
            phase = .shell(tab)
        }
    }

    private func surfaceName(for tab: MainTab) -> String {
        switch tab {
        case .hub:
            return "home"
        case .zweizwei:
            return "music"
        case .skydown:
            return "video"
        case .merch:
            return "shop"
        case .tools:
            return "ai"
        }
    }
}

private enum LaunchPhase {
    case intro
    case landing
    case shell(MainTab)
}


#Preview {
    let services = AppServices()

    LaunchScreenView()
        .environmentObject(services)
        .environmentObject(services.authManager)
        .environmentObject(services.cartViewModel)
}
