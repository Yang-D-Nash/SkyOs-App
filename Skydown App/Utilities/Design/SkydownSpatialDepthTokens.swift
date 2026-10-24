import Foundation

/// Procedural depth cues, not a camera/3D scene. Keep aligned with Android.
enum SkydownSpatialDepthTokens {
    static let horizonBandFraction: CGFloat = 0.18
    static let darkHorizonAlpha: Double = 0.045
    static let lightHorizonAlpha: Double = 0.07
    static let darkForegroundAlpha: Double = 0.18
    static let lightForegroundAlpha: Double = 0.04
}
