import SwiftUI

/// Recovery remains below the provider viewport; no synthetic progress or autoplay.
struct YouTubePlayerLoadStatus: View {
    let state: YouTubePlayerLoadPresentation
    let detail: String?
    let colorScheme: ColorScheme
    let retryEnabled: Bool
    let onReload: () -> Void

    private var message: String {
        switch state {
        case .loading: return AppLocalized.text("videohub.youtube.loading", fallback: "Loading player…")
        case .slow: return AppLocalized.text("videohub.youtube.slow", fallback: "Loading is taking longer. You can reload or open YouTube.")
        case .failed: return detail ?? AppLocalized.text("videohub.youtube.load_failed", fallback: "The player could not load. Check your connection, reload or open YouTube.")
        case .ready: return ""
        }
    }
    var body: some View {
        if state != .ready {
            VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingCompact) {
                HStack(alignment: .top, spacing: SkydownLayout.stackSpacingCompact) {
                    Group {
                        if state == .loading {
                            SkydownLottieAccent(kind: .pending, tint: AppColors.secondaryText(for: colorScheme))
                        } else {
                            Image(systemName: state == .failed ? "exclamationmark.triangle" : "clock")
                                .foregroundStyle(state == .failed ? AppColors.error(for: colorScheme) : AppColors.secondaryText(for: colorScheme))
                        }
                    }
                    .frame(width: SkydownLottieTokens.signalWidth, height: SkydownLottieTokens.signalHeight)
                    .transaction { $0.animation = nil }
                    .accessibilityHidden(true)
                    Text(message).font(AppTypography.bodyCaption)
                        .foregroundStyle(state == .failed ? AppColors.error(for: colorScheme) : AppColors.secondaryText(for: colorScheme))
                        .fixedSize(horizontal: false, vertical: true)
                }
                .accessibilityElement(children: .combine)
                if state.showsRecovery {
                    Text(AppLocalized.text("videohub.youtube.restrictions", fallback: "The app cannot override YouTube embedding, age or regional restrictions."))
                        .font(AppTypography.bodyCaption).foregroundStyle(AppColors.secondaryText(for: colorScheme))
                        .fixedSize(horizontal: false, vertical: true)
                    Button(action: onReload) {
                        Label(AppLocalized.text("videohub.youtube.reload", fallback: "Reload player"), systemImage: "arrow.clockwise")
                            .font(AppTypography.buttonLabel).fixedSize(horizontal: false, vertical: true)
                            .frame(maxWidth: .infinity, minHeight: SkydownActionTokens.minimumTarget)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(SkydownTactileButtonStyle()).disabled(!retryEnabled)
                    .accessibilityIdentifier("video.player.reload")
                }
            }
            .accessibilityIdentifier("video.player.load_status")
        }
    }
}

struct YouTubePlayerInvalidSource: View {
    let colorScheme: ColorScheme
    var body: some View {
        VStack(spacing: SkydownLayout.stackSpacingCompact) {
            Image(systemName: "play.slash").font(.largeTitle).accessibilityHidden(true)
            Text(AppLocalized.text("video.player.invalid.title", fallback: "Video unavailable"))
                .font(AppTypography.sectionHeadline)
            Text(AppLocalized.text("video.player.invalid.body", fallback: "This video link is unavailable. Go back and choose another video."))
                .font(AppTypography.bodyCaption).foregroundStyle(AppColors.secondaryText(for: colorScheme))
        }
        .foregroundStyle(AppColors.text(for: colorScheme)).multilineTextAlignment(.center)
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, minHeight: 220)
        .accessibilityElement(children: .combine).accessibilityIdentifier("video.player.invalid_source")
    }
}
