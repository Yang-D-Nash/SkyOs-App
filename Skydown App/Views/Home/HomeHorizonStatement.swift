import SwiftUI

/// Brand poetry, not a factual claim. Static, selectable and independent of navigation.
struct HomeHorizonStatement: View {
    let colorScheme: ColorScheme
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 12) {
                Text("22 / SKYDOWN").font(AppTypography.sectionEyebrow).tracking(2)
                Rectangle().fill(AppColors.accentMystic(for: colorScheme).opacity(0.35)).frame(height: 1)
            }.foregroundStyle(AppColors.secondaryText(for: colorScheme)).accessibilityHidden(true)
            Text(AppLocalized.text("home.horizon.statement", fallback: "When the sky falls,\na different horizon begins."))
                .font(AppTypography.sectionTitle)
                .fixedSize(horizontal: false, vertical: true)
                .foregroundStyle(AppColors.text(for: colorScheme))
                .textSelection(.enabled)
            Text(AppLocalized.text("home.horizon.caption", fallback: "A change of perspective. Through sound, film and what we create."))
                .font(AppTypography.bodyCaption)
                .foregroundStyle(AppColors.secondaryText(for: colorScheme))
                .fixedSize(horizontal: false, vertical: true)
        }.padding(.vertical, 20)
    }
}
