import SwiftUI

/// One finite edge reflection per mounted hero. Never covers text or changes layout.
enum SkydownArrivalLightTokens {
    static let delayMillis = 100
    static let durationMillis = 900
    static let edgeWidth: CGFloat = 1.5
    static let peakAlpha: Double = 0.42
    static let topEdgeFraction: CGFloat = 0.35
}

/// Explicitly interpolates only the decoration, not the hero's content tree.
private struct SkydownEdgeReflection<S: Shape>: View, Animatable {
    let shape: S
    let accent: Color
    let topOnly: Bool
    var progress: CGFloat
    var animatableData: CGFloat {
        get { progress }
        set { progress = newValue }
    }
    var body: some View {
        GeometryReader { proxy in
            let start = progress * 2 - 0.6
            shape.stroke(
                LinearGradient(colors: [.clear, accent.opacity(SkydownArrivalLightTokens.peakAlpha), .clear],
                               startPoint: UnitPoint(x: start, y: 0),
                               endPoint: UnitPoint(x: start + 0.4, y: 0)),
                lineWidth: SkydownArrivalLightTokens.edgeWidth
            )
            .padding(SkydownArrivalLightTokens.edgeWidth / 2)
            .mask(alignment: .top) {
                Rectangle().frame(height: proxy.size.height * (topOnly ? SkydownArrivalLightTokens.topEdgeFraction : 1))
            }
        }
        .allowsHitTesting(false).accessibilityHidden(true)
    }
}

private struct SkydownArrivalLightModifier<S: Shape>: ViewModifier {
    let shape: S
    let accent: Color
    let enabled: Bool
    let topOnly: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency
    @Environment(\.colorSchemeContrast) private var contrast
    @Environment(\.scenePhase) private var scenePhase
    @State private var lowPower = ProcessInfo.processInfo.isLowPowerModeEnabled
    @State private var played = false
    @State private var progress: CGFloat = 1

    private var permitted: Bool {
        enabled && !reduceMotion && !reduceTransparency && contrast != .increased
            && !lowPower && scenePhase == .active
    }

    func body(content: Content) -> some View {
        content.overlay {
            if permitted {
                SkydownEdgeReflection(shape: shape, accent: accent, topOnly: topOnly, progress: progress)
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: .NSProcessInfoPowerStateDidChange)) { _ in
            lowPower = ProcessInfo.processInfo.isLowPowerModeEnabled
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { lowPower = ProcessInfo.processInfo.isLowPowerModeEnabled }
        }
        .task(id: permitted) {
            if !permitted {
                reset()
                return
            }
            guard !played else { return }
            played = true
            var transaction = Transaction(animation: nil)
            transaction.disablesAnimations = true
            withTransaction(transaction) { progress = 0 }
            do {
                try await Task.sleep(for: .milliseconds(SkydownArrivalLightTokens.delayMillis))
                try Task.checkCancellation()
                withAnimation(.linear(duration: Double(SkydownArrivalLightTokens.durationMillis) / 1000)) {
                    progress = 1
                }
            } catch { reset() }
        }
        .onDisappear { reset() }
    }

    private func reset() {
        var transaction = Transaction(animation: nil)
        transaction.disablesAnimations = true
        withTransaction(transaction) { progress = 1 }
    }
}

extension View {
    func skydownArrivalLight<S: Shape>(shape: S, accent: Color, enabled: Bool = true, topOnly: Bool = false) -> some View {
        modifier(SkydownArrivalLightModifier(shape: shape, accent: accent, enabled: enabled, topOnly: topOnly))
    }
}
