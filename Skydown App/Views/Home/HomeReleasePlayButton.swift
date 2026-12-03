import SwiftUI

/// Release-Bühne (Home): Werte gleich auf Android (`HomeReleaseStageTokens` in `HomeReleaseStage.kt`).
enum HomeReleaseStageTokens {
    static let coverSize: CGFloat = 116
    static let titleSize: CGFloat = 28
    static let playSize: CGFloat = 52
}

/// Runder Play-Knopf mit sichtbarem Zustand: hell gefüllt im Ruhezustand, mit Lichtring während der Wiedergabe,
/// Symbol wechselt weich (Play ↔ Pause), beim Laden ein ruhiger Fortschritt im Knopf.
struct HomeReleasePlayButton: View {
    let title: String
    let icon: String
    let isActive: Bool
    let isLoading: Bool
    let colorScheme: ColorScheme
    let action: () -> Void
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                ZStack {
                    Circle().fill(AppColors.text(for: colorScheme))
                    Circle().stroke(AppColors.text(for: colorScheme).opacity(isActive ? 0.35 : 0), lineWidth: 6)
                        .scaleEffect(isActive ? 1.18 : 1)
                    if isLoading {
                        ProgressView().tint(AppColors.primaryBackground(for: colorScheme))
                    } else {
                        Image(systemName: icon)
                            .font(.system(size: 19, weight: .bold))
                            .foregroundStyle(AppColors.primaryBackground(for: colorScheme))
                            .contentTransition(reduceMotion ? .identity : .symbolEffect(.replace))
                    }
                }
                .frame(width: HomeReleaseStageTokens.playSize, height: HomeReleaseStageTokens.playSize)
                .animation(reduceMotion ? nil : .spring(response: 0.36, dampingFraction: 0.62), value: isActive)
                Text(title)
                    .font(AppTypography.buttonLabel)
                    .foregroundStyle(AppColors.text(for: colorScheme))
            }
            .frame(minHeight: SkydownLayout.minimumTouchTarget)
            .contentShape(Rectangle())
        }
        .buttonStyle(SkydownTactileButtonStyle())
        .sensoryFeedback(.impact(weight: .medium), trigger: isActive)
        .accessibilityAddTraits(isActive ? .isSelected : [])
    }
}
