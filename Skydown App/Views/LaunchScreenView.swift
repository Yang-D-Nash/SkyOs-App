//
//  LaunchScreenView.swift
//  Skydown App
//
//  Created by Yang D. Nash on 21.08.25.
//

import SwiftUI

/// Start: Ankunft → Home. Das Intro-Video ist entfernt (Owner 04.12.); die App öffnet direkt in der Ankunft.
struct LaunchScreenView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var phase: LaunchPhase
    @State private var hasTrackedFirstValueMoment = false
    @State private var deferHomeHeroPhoto = false
    private let growthTracker = MembershipAnalyticsTracker()

    init() {
        let startsInShell = ProcessInfo.processInfo.arguments.contains("-ui_test_start_main_shell")
        _phase = State(initialValue: startsInShell ? .shell(.hub) : .landing)
    }

    var body: some View {
        ZStack {
            SkydownArrivalHandoffTokens.night.ignoresSafeArea().accessibilityHidden(true)
            switch phase {
            case .landing:
                SkydownLaunchArrivalView(
                    onOpenHome: { openShell(tab: .hub) },
                    onOpenMusic: { openShell(tab: .zweizwei) },
                    onOpenVideography: { openShell(tab: .skydown) },
                    onOpenShop: { openShell(tab: .merch) }
                )
                .transition(reduceMotion ? .identity : .opacity)
            case .shell(let initialTab):
                MainTabView(initialTab: initialTab)
                    .environment(\.deferHomeHeroPhoto, deferHomeHeroPhoto)
                    .transition(reduceMotion ? .identity : .opacity)
                    .zIndex(1)
            }
        }
    }

    private func openShell(tab: MainTab) {
        if !hasTrackedFirstValueMoment {
            hasTrackedFirstValueMoment = true
            growthTracker.track("first_value_moment", surface: "launch_entry_\(surfaceName(for: tab))")
        }
        deferHomeHeroPhoto = tab == .hub && !reduceMotion
        withAnimation(reduceMotion ? nil : .skydownArrivalHandoff,
                      completionCriteria: .removed) {
            phase = .shell(tab)
        } completion: {
            deferHomeHeroPhoto = false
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
