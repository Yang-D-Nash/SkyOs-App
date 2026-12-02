import SwiftUI

enum SkydownCinematicArrivalTokens {
    static let durationMillis: Double = 680
    static let initialScale: CGFloat = 1.045
    static let initialOpacity: Double = 0.65
}

/// Apply to decorative artwork only. Text, layout and actions never wait for this shot.
private struct SkydownCinematicArrival: ViewModifier {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency
    @Environment(\.scenePhase) private var scenePhase
    @State private var lowPower = ProcessInfo.processInfo.isLowPowerModeEnabled
    @State private var played = false
    @State private var progress: CGFloat = 1
    private var permitted: Bool {
        !reduceMotion && !reduceTransparency && !lowPower && scenePhase == .active
    }

    func body(content: Content) -> some View {
        content
            .scaleEffect(permitted ? 1 + (SkydownCinematicArrivalTokens.initialScale - 1) * (1 - progress) : 1)
            .opacity(permitted ? SkydownCinematicArrivalTokens.initialOpacity +
                (1 - SkydownCinematicArrivalTokens.initialOpacity) * Double(progress) : 1)
            .clipped()
            .onReceive(NotificationCenter.default.publisher(for: .NSProcessInfoPowerStateDidChange)) { _ in
                lowPower = ProcessInfo.processInfo.isLowPowerModeEnabled
            }
            .onChange(of: scenePhase) { _, phase in
                if phase == .active { lowPower = ProcessInfo.processInfo.isLowPowerModeEnabled }
            }
            .task(id: permitted) {
                guard permitted else { settle(); return }
                guard !played else { return }
                played = true
                var transaction = Transaction(animation: nil)
                transaction.disablesAnimations = true
                withTransaction(transaction) { progress = 0 }
                await Task.yield()
                guard !Task.isCancelled else { settle(); return }
                withAnimation(.timingCurve(0.17, 0.92, 0.26, 1,
                    duration: SkydownCinematicArrivalTokens.durationMillis / 1000)) { progress = 1 }
            }
            .onDisappear { settle() }
    }

    private func settle() {
        var transaction = Transaction(animation: nil)
        transaction.disablesAnimations = true
        withTransaction(transaction) { progress = 1 }
    }
}

extension View {
    func skydownCinematicArrival() -> some View { modifier(SkydownCinematicArrival()) }
}
