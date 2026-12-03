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

/// A static neutral rule beside the section name. Editorial entries get the longer, brighter rule;
/// workspaces a shorter, quieter one. No colour gradient and no animation: it reads as print, not prototype.
struct SkydownWorldEntryLight: View {
    let colorScheme: ColorScheme
    let world: SkydownAtmosphereWorld
    let role: SkydownWorldHeaderRole

    var body: some View {
        let ink = AppColors.text(for: colorScheme)
        Group {
            if role == .editorial {
                Rectangle().fill(ink.opacity(0.55))
                    .frame(width: SkydownWorldHeaderTokens.lineWidth, height: 1)
            } else {
                Rectangle().fill(ink.opacity(0.30))
                    .frame(width: SkydownWorldHeaderTokens.workspaceLineWidth, height: 1)
            }
        }
        .frame(height: SkydownWorldIdentityTokens.horizonHeight)
        .accessibilityHidden(true)
        .allowsHitTesting(false)
    }
}
