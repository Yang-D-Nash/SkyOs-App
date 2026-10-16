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
    @State private var phase: LaunchPhase = .landing
    @State private var player: AVPlayer?
    @State private var hasCompletedIntro = false
    @State private var hasTrackedOnboardingStarted = false
    @State private var hasTrackedOnboardingCompleted = false
    @State private var hasTrackedFirstValueMoment = false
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
            case .shell(let initialTab):
                MainTabView(initialTab: initialTab)
            }
        }
        .onAppear {
            guard case .intro = phase else { return }
            guard player == nil else { return }
            if !hasTrackedOnboardingStarted {
                hasTrackedOnboardingStarted = true
                growthTracker.track("onboarding_started", surface: "launch_intro")
            }
            if let url = Bundle.main.url(forResource: "Intro Launch", withExtension: "mp4") {
                player = AVPlayer(url: url)
            } else {
                skydownDebugLog("Video 'Intro Launch.mp4' nicht gefunden!")
                transitionToLanding()
            }
        }
        .onDisappear {
            player?.pause()
            deactivateIntroAudioSession()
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
                            .overlay(
                                Capsule(style: .continuous)
                                    .stroke(.white.opacity(0.20), lineWidth: 1)
                            )
                        }
                        .buttonStyle(.plain)
                        .skydownTactileAction()
                        .accessibilityIdentifier("launch.intro.close")
                    }
                    Spacer()
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
            }
            .onAppear {
                configureIntroAudioSession()
                player.volume = 1.0
                player.isMuted = false
                player.play()
            }
            .onReceive(
                NotificationCenter.default.publisher(
                    for: .AVPlayerItemDidPlayToEndTime,
                    object: player.currentItem
                )
            ) { _ in
                transitionToLanding()
            }
            .onReceive(
                NotificationCenter.default.publisher(
                    for: .AVPlayerItemFailedToPlayToEndTime,
                    object: player.currentItem
                )
            ) { _ in
                transitionToLanding()
            }
        } else {
            Color.black
                .ignoresSafeArea()
        }
    }

    private func configureIntroAudioSession() {
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playback, mode: .moviePlayback, options: [])
            try session.setActive(true)
        } catch {
            skydownDebugLog("Audio-Session fuer Intro konnte nicht aktiviert werden: \(error.localizedDescription)")
        }
    }

    private func deactivateIntroAudioSession() {
        do {
            try AVAudioSession.sharedInstance().setActive(false, options: [.notifyOthersOnDeactivation])
        } catch {
            skydownDebugLog("Audio-Session fuer Intro konnte nicht deaktiviert werden: \(error.localizedDescription)")
        }
    }

    private func transitionToLanding() {
        guard !hasCompletedIntro else { return }
        hasCompletedIntro = true
        if !hasTrackedOnboardingCompleted {
            hasTrackedOnboardingCompleted = true
            growthTracker.track("onboarding_completed", surface: "launch_landing")
        }
        player?.pause()
        player = nil
        deactivateIntroAudioSession()
        withAnimation(SkydownMotion.preferredContentReveal(accessibilityReduceMotion: reduceMotion)) {
            phase = .landing
        }
    }

    private func replayIntro() {
        guard let url = Bundle.main.url(forResource: "Intro Launch", withExtension: "mp4") else {
            skydownDebugLog("Video 'Intro Launch.mp4' nicht gefunden!")
            return
        }
        player?.pause()
        player = AVPlayer(url: url)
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
        withAnimation(SkydownMotion.preferredScreenTransition(accessibilityReduceMotion: reduceMotion)) {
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
