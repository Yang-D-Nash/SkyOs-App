import SwiftUI
import Lottie

enum SkydownLottieTokens {
    static let signalWidth: CGFloat = 28
    static let signalHeight: CGFloat = 20
}

/// Presentation-only local artwork. These names carry no network, playback or delivery authority.
enum SkydownLottieKind: String {
    case horizon = "skydown_horizon"
    case signal = "skydown_signal"
    case pending = "skydown_pending"
    case confirmation = "skydown_confirmation"
    case guidance = "skydown_guidance"
    case attention = "skydown_attention"

    var repeats: Bool { self == .signal || self == .pending }
    /// Out-frames are exclusive; finite cues rest on their last authored frame.
    var restProgress: AnimationProgressTime {
        switch self {
        case .horizon: return 53.0 / 54.0
        case .confirmation, .guidance, .attention: return 35.0 / 36.0
        case .signal, .pending: return 0.5
        }
    }
}

/// Small, tintable brand accents; never an additional wait state or synthetic progress indicator.
struct SkydownLottieAccent: View {
    let kind: SkydownLottieKind
    let tint: Color
    var active = true
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.scenePhase) private var scenePhase
    @State private var appeared = false
    @State private var intersectsViewport = true
    @State private var lowPower = ProcessInfo.processInfo.isLowPowerModeEnabled

    var body: some View {
        Group {
            if let animation = LottieAnimation.named(kind.rawValue, bundle: .main) {
                SkydownLottiePlayer(animation: animation, kind: kind, tint: UIColor(tint),
                    active: active, visible: appeared && intersectsViewport,
                    foreground: scenePhase == .active, suppressed: reduceMotion || lowPower)
            } else {
                SkydownLottieFallback(kind: kind, tint: tint)
            }
        }
        .onAppear {
            lowPower = ProcessInfo.processInfo.isLowPowerModeEnabled
            appeared = true
        }
        .onDisappear { appeared = false }
        .onReceive(NotificationCenter.default.publisher(for: .NSProcessInfoPowerStateDidChange)) { _ in
            lowPower = ProcessInfo.processInfo.isLowPowerModeEnabled
        }
        .onGeometryChange(for: Bool.self) { proxy in
            guard let viewport = proxy.bounds(of: .scrollView) else { return true }
            return CGRect(origin: .zero, size: proxy.size).intersects(viewport)
        } action: { intersectsViewport = $0 }
        .accessibilityHidden(true)
        .allowsHitTesting(false)
    }
}

private struct SkydownLottiePlayer: UIViewRepresentable {
    let animation: LottieAnimation
    let kind: SkydownLottieKind
    let tint: UIColor
    let active: Bool
    let visible: Bool
    let foreground: Bool
    let suppressed: Bool

    func makeCoordinator() -> Coordinator { Coordinator() }

    func makeUIView(context: Context) -> LottieAnimationView {
        let view = LottieAnimationView(animation: animation)
        view.contentMode = .scaleAspectFit
        view.backgroundBehavior = .pause
        view.isUserInteractionEnabled = false
        view.isAccessibilityElement = false
        view.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        view.setContentCompressionResistancePriority(.defaultLow, for: .vertical)
        return view
    }

    func updateUIView(_ view: LottieAnimationView, context: Context) {
        let coordinator = context.coordinator
        if coordinator.kind != kind {
            coordinator.playbackGeneration &+= 1
            view.stop()
            view.animation = animation
            // Only the abstract light band stretches; symbols and logos retain their aspect ratio.
            view.contentMode = kind == .horizon ? .scaleToFill : .scaleAspectFit
            coordinator.kind = kind
            coordinator.tint = nil
            coordinator.policy = SkydownLottiePlaybackPolicy()
            coordinator.suppressedProgress = nil
            coordinator.playing = false
        }
        if coordinator.tint != tint {
            view.setValueProvider(ColorValueProvider(tint.lottieColorValue),
                keypath: AnimationKeypath(keypath: "**.Color"))
            coordinator.tint = tint
        }
        switch coordinator.policy.decide(repeats: kind.repeats, active: active,
            visible: visible, foreground: foreground, suppressed: suppressed) {
        case .pause:
            view.pause()
            coordinator.playing = false
            return
        case .rest:
            view.pause()
            coordinator.playing = false
            if coordinator.suppressedProgress == nil { coordinator.suppressedProgress = view.currentProgress }
            view.currentProgress = kind.restProgress
            return
        case .play:
            if let preserved = coordinator.suppressedProgress {
                view.currentProgress = preserved
                coordinator.suppressedProgress = nil
            }
        }
        guard !coordinator.playing else { return }
        coordinator.playbackGeneration &+= 1
        let generation = coordinator.playbackGeneration
        coordinator.playing = true
        // Lottie resumes currentFrame itself; narrowing fromProgress would truncate every later loop.
        view.play(fromProgress: 0,
            toProgress: 1, loopMode: kind.repeats ? .loop : .playOnce) { [weak coordinator, weak view] finished in
                guard finished, let coordinator, coordinator.kind == kind,
                      coordinator.playbackGeneration == generation else { return }
                coordinator.policy.completed(repeats: kind.repeats)
                coordinator.playing = false
                if !kind.repeats { view?.currentProgress = kind.restProgress }
            }
    }

    static func dismantleUIView(_ view: LottieAnimationView, coordinator: Coordinator) {
        coordinator.playbackGeneration &+= 1
        view.stop()
        coordinator.playing = false
    }

    final class Coordinator {
        var kind: SkydownLottieKind?
        var tint: UIColor?
        var policy = SkydownLottiePlaybackPolicy()
        var suppressedProgress: AnimationProgressTime?
        var playbackGeneration: UInt64 = 0
        var playing = false
    }
}

/// Missing/invalid resources still leave a crisp native state; text semantics live with the caller.
private struct SkydownLottieFallback: View {
    let kind: SkydownLottieKind
    let tint: Color

    var body: some View {
        GeometryReader { geometry in
            let size = geometry.size
            Path { path in
                switch kind {
                case .horizon:
                    path.move(to: CGPoint(x: 0, y: size.height * 0.5))
                    path.addLine(to: CGPoint(x: size.width, y: size.height * 0.5))
                    path.addEllipse(in: CGRect(x: size.width * 0.5 - 2,
                        y: size.height * 0.5 - 2, width: 4, height: 4))
                case .signal:
                    for index in 0..<5 {
                        let height = size.height * [0.35, 0.65, 0.9, 0.55, 0.3][index]
                        let x = size.width * CGFloat(index + 1) / 6
                        path.move(to: CGPoint(x: x, y: (size.height - height) * 0.5))
                        path.addLine(to: CGPoint(x: x, y: (size.height + height) * 0.5))
                    }
                case .pending:
                    let dot = min(size.width / 9, size.height / 3)
                    for index in 0..<3 {
                        path.addEllipse(in: CGRect(x: size.width * CGFloat(index + 1) / 4 - dot * 0.5,
                            y: size.height * 0.5 - dot * 0.5, width: dot, height: dot))
                    }
                case .confirmation:
                    path.move(to: CGPoint(x: size.width * 0.25, y: size.height * 0.5))
                    path.addLine(to: CGPoint(x: size.width * 0.421875, y: size.height * 0.671875))
                    path.addLine(to: CGPoint(x: size.width * 0.75, y: size.height * 0.328125))
                case .guidance:
                    path.move(to: CGPoint(x: size.width * 0.21875, y: size.height * 0.25))
                    path.addLine(to: CGPoint(x: size.width * 0.421875, y: size.height * 0.25))
                    path.addLine(to: CGPoint(x: size.width * 0.59375, y: size.height * 0.421875))
                    path.addLine(to: CGPoint(x: size.width * 0.59375, y: size.height * 0.71875))
                    path.move(to: CGPoint(x: size.width * 0.40625, y: size.height * 0.53125))
                    path.addLine(to: CGPoint(x: size.width * 0.59375, y: size.height * 0.71875))
                    path.addLine(to: CGPoint(x: size.width * 0.78125, y: size.height * 0.53125))
                case .attention:
                    path.addEllipse(in: CGRect(x: size.width * 0.09375, y: size.height * 0.09375,
                        width: size.width * 0.8125, height: size.height * 0.8125))
                    path.move(to: CGPoint(x: size.width * 0.5, y: size.height * 0.28125))
                    path.addLine(to: CGPoint(x: size.width * 0.5, y: size.height * 0.5625))
                    path.addEllipse(in: CGRect(x: size.width * 0.46875, y: size.height * 0.671875,
                        width: size.width * 0.0625, height: size.height * 0.0625))
                }
            }
            .stroke(tint, style: StrokeStyle(lineWidth: kind == .horizon ? 1 : 2, lineCap: .round))
        }
    }
}
