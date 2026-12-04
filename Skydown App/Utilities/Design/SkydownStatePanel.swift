import SwiftUI

/// Presentation only: callers retain ownership of loading, errors and retry behavior.
struct SkydownStatePanel: View {
    let title: String
    let message: String
    let colorScheme: ColorScheme
    var systemImage = "info.circle"
    var isLoading = false
    var actionTitle: String? = nil
    var action: (() -> Void)? = nil
    var secondaryActionTitle: String? = nil
    var secondaryAction: (() -> Void)? = nil
    var tone: SkydownFeedbackTone = .neutral
    /// Optional decoration for real loading only; callers keep state, text and actions.
    var activityIndicator: AnyView? = nil
    /// Optional finite status artwork; never used while an operation is loading.
    var statusIndicator: AnyView? = nil
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.colorSchemeContrast) private var contrast

    var body: some View {
        let accent = tone.accent(for: colorScheme)
        let layout = dynamicTypeSize >= .xxxLarge
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 12))
            : AnyLayout(HStackLayout(alignment: .top, spacing: 14))
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingCompact) {
            layout {
                Group {
                    if isLoading, !reduceMotion, let activityIndicator {
                        activityIndicator
                    } else if !isLoading, !reduceMotion, let statusIndicator {
                        statusIndicator
                    } else if isLoading && !reduceMotion {
                        ProgressView()
                    } else {
                        Image(systemName: isLoading ? "hourglass" : systemImage == "info.circle" ? tone.symbol : systemImage)
                            .contentTransition(.symbolEffect(.replace))
                            .animation(SkydownMotion.microInteraction, value: isLoading)
                            .font(.system(size: SkydownLayout.stateIconContentSize, weight: .medium))
                            .accessibilityHidden(true)
                    }
                }
                .foregroundStyle(accent)
                .frame(width: SkydownLayout.stateIconSurfaceSize, height: SkydownLayout.stateIconSurfaceSize)
                .accessibilityHidden(true)
                .background(accent.opacity(0.12), in: RoundedRectangle(cornerRadius: 12))
                VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingPill) {
                    Text(title)
                        .contentTransition(.opacity)
                        .font(AppTypography.sectionHeadline)
                        .fixedSize(horizontal: false, vertical: true)
                        .foregroundStyle(AppColors.text(for: colorScheme))
                        .accessibilityAddTraits(.isHeader)
                    if !message.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                        Text(message)
                            .contentTransition(.opacity)
                            .font(AppTypography.body)
                            .foregroundStyle(AppColors.secondaryText(for: colorScheme))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            // Actions use the whole panel width, not the narrow column beside its icon.
            if let actionTitle, let action {
                SkydownBrandActionButton(
                    title: actionTitle,
                    accent: AppColors.accent(for: colorScheme),
                    colorScheme: colorScheme,
                    role: .primary,
                    isEnabled: !isLoading,
                    action: action
                )
            }
            if let secondaryActionTitle, let secondaryAction {
                SkydownBrandActionButton(
                    title: secondaryActionTitle,
                    accent: AppColors.accentMystic(for: colorScheme),
                    colorScheme: colorScheme,
                    role: .muted,
                    isEnabled: !isLoading,
                    action: secondaryAction
                )
            }
        }
        .padding(SkydownLayout.panelPadding)
        .frame(maxWidth: .infinity, alignment: .leading)
        .skydownPanelSurface(colorScheme: colorScheme, cornerRadius: SkydownLayout.cardCornerRadius, appearance: .quiet)
        .overlay {
            if tone != .neutral {
                RoundedRectangle(cornerRadius: SkydownLayout.cardCornerRadius)
                    .stroke(accent.opacity(contrast == .increased ? 1 : 0.4), lineWidth: contrast == .increased ? 2 : 1)
                    .allowsHitTesting(false).accessibilityHidden(true)
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityValue(isLoading ? AppLocalized.text("feedback.state.loading", fallback: "Loading") : tone.description)
        .animation(reduceMotion ? nil : SkydownMotion.statusTransition, value: title)
        .animation(reduceMotion ? nil : SkydownMotion.statusTransition, value: message)
        // Laden → Ergebnis: Indikator und Aktionen gleiten weich in den neuen Zustand statt zu springen.
        .animation(reduceMotion ? nil : SkydownMotion.statusTransition, value: isLoading)
    }
}
