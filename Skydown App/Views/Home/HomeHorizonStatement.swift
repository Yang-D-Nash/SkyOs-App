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
                .font(AppTypography.heroTitle).skydownLineHeight(.spray)
                .accessibilityAddTraits(.isHeader)
                .fixedSize(horizontal: false, vertical: true)
                .foregroundStyle(AppColors.text(for: colorScheme))
                .textSelection(.enabled)
            Text(AppLocalized.text("home.horizon.caption", fallback: "A change of perspective. Through sound, film and what we create."))
                .font(AppTypography.bodyCaption)
                .foregroundStyle(AppColors.secondaryText(for: colorScheme))
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(22)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background {
            ZStack(alignment: .bottomTrailing) {
                AppColors.cardBackground(for: colorScheme)
                LinearGradient(colors: [AppColors.accent(for: colorScheme).opacity(0.16), .clear,
                    AppColors.accentMystic(for: colorScheme).opacity(0.20)], startPoint: .topLeading, endPoint: .bottomTrailing)
                RoundedRectangle(cornerRadius: 1).fill(AppColors.accentMystic(for: colorScheme).opacity(0.45))
                    .frame(width: 72, height: 2).padding(16)
            }.accessibilityHidden(true).allowsHitTesting(false)
        }
        .clipShape(RoundedRectangle(cornerRadius: SkydownLayout.heroCornerRadius))
    }
}
