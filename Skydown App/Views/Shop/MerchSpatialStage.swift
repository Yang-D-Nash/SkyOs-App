import SwiftUI

/// Optical depth around the original image, never a synthesized garment or colorway.
struct MerchSpatialStage: View {
    let colorScheme: ColorScheme
    let selection: Int
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    private var lightX: CGFloat { selection.isMultiple(of: 2) ? 0.25 : 0.75 }

    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .bottom) {
                AppColors.secondaryBackground(for: colorScheme)
                RadialGradient(colors: [AppColors.accent(for: colorScheme).opacity(0.18), .clear],
                    center: UnitPoint(x: lightX, y: 0.15), startRadius: 0, endRadius: geometry.size.width * 0.9)
                Ellipse().fill(Color.black.opacity(colorScheme == .dark ? 0.38 : 0.16))
                    .frame(width: geometry.size.width * 0.62, height: 18).blur(radius: 12).padding(.bottom, 18)
                Ellipse().stroke(AppColors.accent(for: colorScheme).opacity(0.14), lineWidth: 1)
                    .frame(width: geometry.size.width * 0.78, height: 38).padding(.bottom, 10)
            }
        }
        .animation(reduceMotion ? nil : .easeInOut(duration: 0.28), value: selection)
        .allowsHitTesting(false).accessibilityHidden(true)
    }
}
