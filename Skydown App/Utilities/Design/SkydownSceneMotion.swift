import SwiftUI

private struct SceneEntranceKey<Trigger: Equatable>: Equatable {
    let trigger: Trigger
    let active: Bool
    let reduced: Bool
}

/// One retained view, one cancellable entrance. No outgoing duplicate, timer or navigation delay.
private struct SkydownSceneEntranceModifier<Trigger: Equatable>: ViewModifier {
    let trigger: Trigger
    let active: Bool
    let axis: SkydownMotionAxis
    let travel: CGFloat
    let blurRadius: CGFloat
    let opacityFloor: Double
    let scaleFloor: CGFloat
    let initialProgress: CGFloat
    let changedProgress: CGFloat
    @State private var sequence = SkydownSceneEntranceSequence<Trigger>()
    @State private var progress: CGFloat = 1
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var renderedProgress: CGFloat { reduceMotion || !active ? 1 : progress }
    private var key: SceneEntranceKey<Trigger> {
        .init(trigger: trigger, active: active, reduced: reduceMotion)
    }

    func body(content: Content) -> some View {
        content
            .opacity(opacityFloor + (1 - opacityFloor) * Double(renderedProgress))
            .scaleEffect(scaleFloor + (1 - scaleFloor) * renderedProgress)
            .offset(x: axis == .horizontal ? (1 - renderedProgress) * travel : 0,
                    y: axis == .vertical ? (1 - renderedProgress) * travel : 0)
            // No animated blur: a full-screen blur per frame made world changes lag on device (03.12.).
            .task(id: key) {
                guard !Task.isCancelled else { return }
                guard let ticket = sequence.begin(trigger: trigger, active: active, reduceMotion: reduceMotion) else {
                    settle(); return
                }
                var transaction = Transaction(animation: nil)
                transaction.disablesAnimations = true
                withTransaction(transaction) { progress = ticket.initial ? initialProgress : changedProgress }
                await Task.yield()
                guard !Task.isCancelled, sequence.accepts(ticket) else { return }
                withAnimation(SkydownMotion.preferredScreenTransition(accessibilityReduceMotion: reduceMotion)) {
                    progress = 1
                }
            }
            .onDisappear { sequence.cancel(); settle() }
            .transaction { transaction in
                if reduceMotion || !active { transaction.animation = nil; transaction.disablesAnimations = true }
            }
    }

    private func settle() {
        var transaction = Transaction(animation: nil)
        transaction.disablesAnimations = true
        withTransaction(transaction) { progress = 1 }
    }
}

extension View {
    func skydownSceneMotion<Trigger: Equatable>(trigger: Trigger, axis: SkydownMotionAxis = .horizontal,
        travel: CGFloat = 20, blurRadius: CGFloat = 4) -> some View {
        modifier(SkydownSceneEntranceModifier(trigger: trigger, active: true, axis: axis,
            travel: travel, blurRadius: blurRadius, opacityFloor: 0.82, scaleFloor: 0.989,
            initialProgress: 0.22, changedProgress: 0.12))
    }

    func skydownSceneActivation(isActive: Bool, axis: SkydownMotionAxis = .horizontal,
        travel: CGFloat = 20, blurRadius: CGFloat = 3.5) -> some View {
        modifier(SkydownSceneEntranceModifier(trigger: isActive, active: isActive, axis: axis,
            travel: travel, blurRadius: blurRadius, opacityFloor: 0.84, scaleFloor: 0.991,
            initialProgress: 0.18, changedProgress: 0.10))
    }
}
