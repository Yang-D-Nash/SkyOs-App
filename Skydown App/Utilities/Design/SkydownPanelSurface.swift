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
                AppColors.luminanceLift(for: colorScheme).opacity(colorScheme == .dark ? 0.24 : 0.88),
                resolvedAccent.opacity(colorScheme == .dark ? 0.22 : 0.16),
                AppColors.cinematicShadow(for: colorScheme).opacity(colorScheme == .dark ? 0.48 : 0.16)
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
                        shape.fill(AppColors.primaryBackground(for: colorScheme))
                        shape.fill(AppColors.cardBackground(for: colorScheme))
                        // Separate key light from the opaque reading plane; no translucent middle band.
                        shape.fill(
                            LinearGradient(
                                colors: [
                                    AppColors.luminanceLift(for: colorScheme).opacity(colorScheme == .dark ? 0.055 : 0.22),
                                    .clear,
                                    AppColors.cinematicShadow(for: colorScheme).opacity(colorScheme == .dark ? 0.12 : 0.035)
                                ],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )

                        shape.fill(
                            RadialGradient(
                                colors: [
                                    resolvedAccent.opacity(colorScheme == .dark ? 0.10 : 0.055),
                                    .clear
                                ],
                                center: .topTrailing,
                                startRadius: 0,
                                endRadius: cornerRadius * 8
                            )
                        )
                    }
                }
                .overlay {
                    shape
                        .stroke(strokeGradient, lineWidth: 1)
                        .allowsHitTesting(false)
                }
                .clipShape(shape)
                .shadow(
                    color: AppColors.cinematicShadow(for: colorScheme).opacity(colorScheme == .dark ? 0.28 : 0.08),
                    radius: shadowRadius > 0 ? 2 : 0,
                    y: shadowYOffset > 0 ? 2 : 0
                )
                .shadow(
                    color: AppColors.cinematicShadow(for: colorScheme).opacity(colorScheme == .dark ? 0.26 : 0.12),
                    radius: shadowRadius,
                    y: shadowYOffset
                )
        }
    }
}
