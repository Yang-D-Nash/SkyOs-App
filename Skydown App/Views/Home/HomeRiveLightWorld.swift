import SwiftUI
import RiveRuntime

/// Decorative light only. The native poster keeps layout, hit testing, typography and navigation.
struct HomeRiveLightWorld: View {
    @Environment(\.homeCinemaPressed) private var pressed
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.scenePhase) private var scenePhase
    @StateObject private var store = HomeRiveLightWorldStore()
    @State private var appeared = false
    @State private var intersectsViewport = false
    @State private var lowPower = ProcessInfo.processInfo.isLowPowerModeEnabled

    private var policy: SkydownHomeRivePolicy {
        SkydownHomeRivePolicy(enabled: SkydownHomeRivePilot.enabled,
            assetAvailable: HomeRiveLightWorldStore.assetAvailable,
            visible: appeared && intersectsViewport, foreground: scenePhase == .active,
            reduceMotion: reduceMotion, lowPower: lowPower)
    }

    private var inputs: SkydownHomeRiveInputs {
        policy.inputs(pressed: pressed, lightTheme: colorScheme == .light)
    }

    var body: some View {
        Group {
            if let rive = store.rive {
                RiveUIViewRepresentable(rive: rive, delegate: store)
                    .frameRate(.fps(30))
                    .paused(!policy.canRun)
                    .semantics(.off)
                    .opacity(policy.canRun ? 1 : 0)
            } else { SwiftUI.Color.clear }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .clipped()
        .onChange(of: inputs, initial: true) { _, value in store.update(value) }
        .task(id: policy.canRun) {
            guard !Task.isCancelled else { return }
            store.update(inputs)
            if policy.canRun { await store.prepareIfNeeded() }
            else { store.suspendPreparation() }
        }
        .onAppear {
            lowPower = ProcessInfo.processInfo.isLowPowerModeEnabled
            appeared = true
        }
        .onDisappear {
            appeared = false
            store.suspendPreparation()
        }
        .onReceive(NotificationCenter.default.publisher(for: .NSProcessInfoPowerStateDidChange)) { _ in
            lowPower = ProcessInfo.processInfo.isLowPowerModeEnabled
        }
        .onGeometryChange(for: Bool.self) { proxy in
            guard let viewport = proxy.bounds(of: .scrollView) else { return true }
            return CGRect(origin: .zero, size: proxy.size).intersects(viewport)
        } action: { intersectsViewport = $0 }
        // The host may animate its own pressed opacity; it must not crossfade lifecycle pause/hide.
        .transaction { $0.animation = nil }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}
