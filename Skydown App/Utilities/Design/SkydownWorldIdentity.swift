import SwiftUI

/// A second orientation cue beside the readable section name; never a status or an action.
extension SkydownAtmosphereWorld {
    var orientationSymbol: String {
        switch self {
        case .home: return "house"
        case .music: return "music.note"
        case .video: return "play.rectangle"
        case .shop: return "bag"
        case .intelligence: return "sparkles"
        case .administration: return "slider.horizontal.3"
        case .connection: return "bubble.left.and.bubble.right"
        case .identity: return "person.crop.circle"
        }
    }
}

enum SkydownWorldIdentityTokens {
    static let symbolSize: CGFloat = 18
    static let symbolSlot: CGFloat = 24
    static let horizonHeight: CGFloat = 12
}

/// Only editorial entry gets a finite light cue. Editing stays still and task-focused.
struct SkydownWorldEntryLight: View {
    let colorScheme: ColorScheme
    let world: SkydownAtmosphereWorld
    let role: SkydownWorldHeaderRole

    var body: some View {
        let key = world.palette(for: colorScheme).key
        Group {
            if role == .editorial {
                SkydownLottieAccent(kind: .horizon, tint: key)
                    .frame(width: SkydownWorldHeaderTokens.lineWidth,
                           height: SkydownWorldIdentityTokens.horizonHeight)
            } else {
                Capsule().fill(LinearGradient(colors: [key, key.opacity(0.12)],
                    startPoint: .leading, endPoint: .trailing))
                    .frame(width: SkydownWorldHeaderTokens.workspaceLineWidth,
                           height: SkydownWorldHeaderTokens.lineHeight)
            }
        }
        .accessibilityHidden(true)
        .allowsHitTesting(false)
    }
}
