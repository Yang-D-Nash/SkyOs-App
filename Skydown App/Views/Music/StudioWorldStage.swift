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

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("NICMA / STUDIO").font(AppTypography.sectionEyebrow)
                .foregroundStyle(AppColors.secondaryText(for: colorScheme))
            Spacer(minLength: typeSize.isAccessibilitySize ? 36 : 88)
            Text(title).font(AppTypography.cinemaEditorialTitle)
                .foregroundStyle(AppColors.text(for: colorScheme)).accessibilityAddTraits(.isHeader)
            Text(tagline).font(AppTypography.heroSubtitle)
                .foregroundStyle(AppColors.text(for: colorScheme))
            Text(AppLocalized.text("studio.world.credit", fallback: "Recording · Yang D. Nash\nMixing & Mastering · Nicma"))
                .font(AppTypography.bodyCaption).foregroundStyle(AppColors.secondaryText(for: colorScheme))
            Rectangle().fill(LinearGradient(colors: [AppColors.accentMystic(for: colorScheme).opacity(0.55), .clear],
                startPoint: .leading, endPoint: .trailing)).frame(height: 1).accessibilityHidden(true)
            Text(biography).font(AppTypography.body)
                .foregroundStyle(AppColors.secondaryText(for: colorScheme)).textSelection(.enabled)
                .lineLimit(showsBiography || biography.utf16.count <= 180 ? nil : 3)
            if biography.utf16.count > 180 {
                Button(AppLocalized.text(showsBiography ? "studio.world.about_less" : "studio.world.about_more",
                    fallback: showsBiography ? "Show less" : "More about the studio")) {
                    withAnimation(reduceMotion ? nil : SkydownMotion.statusTransition) { showsBiography.toggle() }
                }
                .font(AppTypography.buttonLabel).frame(minHeight: SkydownLayout.minimumTouchTarget)
                .buttonStyle(SkydownTactileButtonStyle()).accessibilityIdentifier("studio.biography.expand")
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding(24).frame(maxWidth: .infinity, alignment: .leading)
        .background(alignment: .top) {
            SkydownWorldPhoto(colorScheme: colorScheme, world: .music, imageURL: imageURL,
                imageName: nil, artDirection: .artist).frame(height: 320)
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
