import SwiftUI

enum MusicWorkFinishTokens {
    static let artworkRadius: CGFloat = 14
    static let artworkShadow: CGFloat = 6
    static let restingShadow: CGFloat = 8
    static let activeShadow: CGFloat = 2
    static let restingOffset: CGFloat = 4
    static let activeOffset: CGFloat = 1
    static let rimOpacity = 0.18
    static let duration = 0.20
}

/// Edge and cast shadow belong to the actual cover, never the whole listening scene.
struct MusicWorkArtworkFinish: ViewModifier {
    let colorScheme: ColorScheme
    func body(content: Content) -> some View {
        content.overlay {
            RoundedRectangle(cornerRadius: MusicWorkFinishTokens.artworkRadius)
                .strokeBorder(AppColors.text(for: colorScheme).opacity(MusicWorkFinishTokens.rimOpacity), lineWidth: 1)
        }
        .shadow(color: .black.opacity(0.18), radius: MusicWorkFinishTokens.artworkShadow, y: MusicWorkFinishTokens.restingOffset)
    }
}

struct MusicWorkTransportFinish: ViewModifier {
    let rim: Color
    let active: Bool
    let enabled: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    func body(content: Content) -> some View {
        content.overlay { Circle().strokeBorder(rim.opacity(MusicWorkFinishTokens.rimOpacity), lineWidth: 1) }
            .shadow(color: .black.opacity(enabled ? 0.22 : 0),
                radius: active ? MusicWorkFinishTokens.activeShadow : MusicWorkFinishTokens.restingShadow,
                y: active ? MusicWorkFinishTokens.activeOffset : MusicWorkFinishTokens.restingOffset)
            .animation(reduceMotion ? nil : .easeOut(duration: MusicWorkFinishTokens.duration), value: active)
    }
}
