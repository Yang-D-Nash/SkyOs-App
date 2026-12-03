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

    /// Neutral edge that catches a little top light; no brand colour in the outline (design 03.12.).
    private var strokeGradient: LinearGradient {
        LinearGradient(
            colors: [
                AppColors.text(for: colorScheme).opacity(colorScheme == .dark ? 0.14 : 0.10),
                AppColors.text(for: colorScheme).opacity(colorScheme == .dark ? 0.06 : 0.05)
            ],
            startPoint: .top,
            endPoint: .bottom
        )
    }

    func body(content: Content) -> some View {
        surface(content).skydownScrollSettle()
    }

    @ViewBuilder
    private func surface(_ content: Content) -> some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        let tokens = SkydownPanelTokens(colorScheme: colorScheme, accent: resolvedAccent, increasedContrast: contrast == .increased)
        if appearance == .quiet || reduceTransparency || contrast == .increased {
            content
                .background {
                    ZStack {
                        shape.fill(tokens.background)
                        if appearance == .quiet && contrast != .increased && !reduceTransparency {
                            shape.fill(LinearGradient(colors: [AppColors.luminanceLift(for: colorScheme).opacity(colorScheme == .dark ? 0.05 : 0.18), .clear], startPoint: .top, endPoint: .center))
                        }
                    }
                }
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
                                    AppColors.luminanceLift(for: colorScheme).opacity(colorScheme == .dark ? 0.09 : 0.30),
                                    .clear,
                                    AppColors.cinematicShadow(for: colorScheme).opacity(colorScheme == .dark ? 0.12 : 0.035)
                                ],
                                startPoint: .top,
                                endPoint: .bottom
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
                // One soft contact shadow (was two stacked shadows per card): calmer and cheaper while scrolling.
                .shadow(
                    color: AppColors.cinematicShadow(for: colorScheme).opacity(colorScheme == .dark ? 0.22 : 0.06),
                    radius: min(shadowRadius, 10),
                    y: min(shadowYOffset, 4)
                )
        }
    }
}
