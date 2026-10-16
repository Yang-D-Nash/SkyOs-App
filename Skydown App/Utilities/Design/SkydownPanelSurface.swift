import SwiftUI

/// Existing cinematic treatment plus an explicit quiet surface for dense content.
enum SkydownPanelAppearance {
    case cinematic
    case quiet
}

struct SkydownPanelSurfaceModifier: ViewModifier {
    @Environment(\.colorSchemeContrast) private var contrast
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency
    let appearance: SkydownPanelAppearance
    let colorScheme: ColorScheme
    let accent: Color?
    let cornerRadius: CGFloat
    let shadowRadius: CGFloat
    let shadowYOffset: CGFloat

    private var resolvedAccent: Color {
        accent ?? AppColors.accent(for: colorScheme)
    }

    private var strokeGradient: LinearGradient {
        LinearGradient(
            colors: [
                AppColors.luminanceLift(for: colorScheme).opacity(colorScheme == .dark ? 0.16 : 0.24),
                AppColors.accentHighlight(for: colorScheme).opacity(colorScheme == .dark ? 0.08 : 0.12),
                resolvedAccent.opacity(colorScheme == .dark ? 0.10 : 0.09),
                AppColors.cinematicShadow(for: colorScheme).opacity(colorScheme == .dark ? 0.02 : 0.03)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    @ViewBuilder
    func body(content: Content) -> some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        let tokens = SkydownPanelTokens(colorScheme: colorScheme, accent: resolvedAccent, increasedContrast: contrast == .increased)
        if appearance == .quiet || reduceTransparency || contrast == .increased {
            content
                .background(tokens.background, in: shape)
                .overlay {
                    shape.stroke(tokens.border, lineWidth: tokens.borderWidth)
                        .allowsHitTesting(false)
                }
                .clipShape(shape)
        } else {
            content
                .background {
                    ZStack {
                        shape.fill(
                            LinearGradient(
                                colors: [
                                    AppColors.luminanceLift(for: colorScheme).opacity(colorScheme == .dark ? 0.08 : 0.16),
                                    AppColors.cardBackground(for: colorScheme).opacity(colorScheme == .dark ? 0.97 : 0.99),
                                    AppColors.secondaryBackground(for: colorScheme).opacity(colorScheme == .dark ? 0.28 : 0.40),
                                    AppColors.accentHighlight(for: colorScheme).opacity(colorScheme == .dark ? 0.024 : 0.024),
                                    resolvedAccent.opacity(colorScheme == .dark ? 0.018 : 0.016)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )

                        shape.fill(
                            RadialGradient(
                                colors: [
                                    AppColors.luminanceLift(for: colorScheme).opacity(colorScheme == .dark ? 0.05 : 0.12),
                                    resolvedAccent.opacity(colorScheme == .dark ? 0.028 : 0.034),
                                    .clear
                                ],
                                center: .topLeading,
                                startRadius: 10,
                                endRadius: cornerRadius * 7
                            )
                        )

                        shape.fill(
                            RadialGradient(
                                colors: [
                                    AppColors.accentHighlight(for: colorScheme).opacity(colorScheme == .dark ? 0.036 : 0.05),
                                    resolvedAccent.opacity(colorScheme == .dark ? 0.024 : 0.03),
                                    .clear
                                ],
                                center: UnitPoint(x: 0.88, y: 0.86),
                                startRadius: 12,
                                endRadius: cornerRadius * 8
                            )
                        )
                    }
                }
                .overlay {
                    shape
                        .stroke(strokeGradient, lineWidth: 0.75)
                        .allowsHitTesting(false)
                }
                .clipShape(shape)
                .shadow(
                    color: resolvedAccent.opacity(colorScheme == .dark ? 0.014 : 0.018),
                    radius: max(shadowRadius - 8, 4),
                    y: max(shadowYOffset - 6, 2)
                )
                .shadow(
                    color: AppColors.cinematicShadow(for: colorScheme).opacity(colorScheme == .dark ? 0.08 : 0.075),
                    radius: max(shadowRadius - 6, 5),
                    y: max(shadowYOffset - 3, 2)
                )
        }
    }
}
