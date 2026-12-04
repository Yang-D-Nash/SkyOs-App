import SwiftUI

/// One reading stage, not another stack of cards. Perspective is local decoration, not a 3D model.
struct StudioWorldStage: View {
    let colorScheme: ColorScheme
    let title: String
    let tagline: String
    let biography: String
    let imageURL: String?
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var showsBiography = false
    private var hasPhotograph: Bool {
        imageURL?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: SkydownLayout.stackSpacingCompact) {
                SkydownLottieAccent(kind: .horizon, tint: AppColors.accentMystic(for: colorScheme))
                    .frame(width: 44, height: 12)
                Text("NICMA / STUDIO").font(AppTypography.sectionEyebrow)
                    .foregroundStyle(AppColors.secondaryText(for: colorScheme))
            }
            Spacer(minLength: hasPhotograph ? (typeSize.isAccessibilitySize ? 36 : 88) : 0)
            Text(title).font(AppTypography.cinemaEditorialTitle).skydownLineHeight(.display)
                .foregroundStyle(AppColors.text(for: colorScheme)).accessibilityAddTraits(.isHeader)
            if !tagline.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                Text(tagline).font(AppTypography.heroSubtitle)
                    .foregroundStyle(AppColors.text(for: colorScheme))
            }
            Text(AppLocalized.text("studio.world.credit", fallback: "Recording · Yang D. Nash\nMixing & Mastering · Nicma"))
                .font(AppTypography.bodyCaption).foregroundStyle(AppColors.secondaryText(for: colorScheme))
            Rectangle().fill(LinearGradient(colors: [AppColors.accentMystic(for: colorScheme).opacity(0.55), .clear],
                startPoint: .leading, endPoint: .trailing)).frame(height: 1).accessibilityHidden(true)
            if !biography.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                DisclosureGroup(isExpanded: $showsBiography) {
                    Text(biography).font(AppTypography.body)
                        .foregroundStyle(AppColors.secondaryText(for: colorScheme)).textSelection(.enabled)
                        .fixedSize(horizontal: false, vertical: true).padding(.top, 8)
                } label: {
                    Text(AppLocalized.text(showsBiography ? "studio.world.about_less" : "studio.world.about_more",
                        fallback: showsBiography ? "Show less" : "More about the studio"))
                        .font(AppTypography.buttonLabel)
                        .frame(maxWidth: .infinity, minHeight: SkydownLayout.minimumTouchTarget, alignment: .leading)
                }
                .tint(AppColors.accentMystic(for: colorScheme))
                .animation(reduceMotion ? nil : SkydownMotion.statusTransition, value: showsBiography)
                .accessibilityIdentifier("studio.biography.expand")
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding(24).frame(maxWidth: .infinity, alignment: .leading)
        .background(alignment: .top) {
            if hasPhotograph {
                SkydownWorldPhoto(colorScheme: colorScheme, world: .music, imageURL: imageURL,
                    imageName: nil, artDirection: .artist).frame(height: typeSize.isAccessibilitySize
                        ? SkydownCinemaTokens.worldPhotoAccessibleHeight : SkydownCinemaTokens.worldPhotoHeight)
            }
        }
        .background {
            GeometryReader { geometry in
                let key = AppColors.accentMystic(for: colorScheme)
                RadialGradient(colors: [key.opacity(colorScheme == .dark ? 0.18 : 0.08), .clear],
                    center: UnitPoint(x: 0.82, y: 0.18), startRadius: 0,
                    endRadius: max(geometry.size.width, geometry.size.height) * 0.9)
                Canvas { context, size in
                    var rails = Path()
                    rails.move(to: CGPoint(x: size.width * 0.08, y: size.height * 0.96))
                    rails.addLine(to: CGPoint(x: size.width * 0.45, y: size.height * 0.58))
                    rails.move(to: CGPoint(x: size.width * 0.92, y: size.height * 0.96))
                    rails.addLine(to: CGPoint(x: size.width * 0.55, y: size.height * 0.58))
                    context.stroke(rails, with: .color(key.opacity(0.12)), lineWidth: 1)
                }
            }
            .allowsHitTesting(false).accessibilityHidden(true)
        }
        .accessibilityIdentifier("studio.world.stage")
        .onChange(of: biography) { _, _ in showsBiography = false }
    }
}
