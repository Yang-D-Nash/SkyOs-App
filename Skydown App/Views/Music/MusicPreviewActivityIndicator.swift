import SwiftUI

/// A fixed decorative status slot; transport state and all actions remain feature-owned.
struct MusicPreviewActivityIndicator: View {
    let activity: MusicPreviewActivityPresentation
    let colorScheme: ColorScheme

    private var cue: SkydownLottieKind? {
        switch activity {
        case .failed: return .attention
        case .signal: return .signal
        case .pending: return .pending
        case .paused, .idle: return nil
        }
    }

    var body: some View {
        Group {
            if let cue {
                // Replace this single player directly; do not overlap outgoing/incoming loops.
                SkydownLottieAccent(kind: cue,
                    tint: activity == .failed ? AppColors.error(for: colorScheme) : AppColors.accent(for: colorScheme))
                    .transition(.identity)
            } else if activity == .paused {
                Image(systemName: "pause.fill")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(AppColors.secondaryText(for: colorScheme))
                    .transition(.identity)
            } else { Color.clear }
        }
        .frame(width: SkydownLottieTokens.signalWidth, height: SkydownLottieTokens.signalHeight)
        .transaction { $0.animation = nil }
        .accessibilityHidden(true)
    }
}
