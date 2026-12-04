import SwiftUI

/// Design-time sheet of every Skydown text style (Android twin: `TypographyPreview.kt`).
/// Deliberately shows all display faces at once; real screens use at most two.
struct TypographyPreview: View {
    @Environment(\.colorScheme) private var colorScheme

    private func label(for style: AppTextStyle) -> String {
        let face: String
        switch style.spec.face.postScriptName {
        case SkydownFonts.display.postScriptName: face = "Sedgwick Ave Display"
        case SkydownFonts.brush.postScriptName: face = "Caveat Brush"
        case SkydownFonts.spray.postScriptName: face = "Rubik Spray Paint"
        case SkydownFonts.marker.postScriptName: face = "Permanent Marker"
        default: face = "Inter"
        }
        let name = style == .spray || style == .marker ? "AppTextStyles.\(style.rawValue)" : style.rawValue
        return "\(name) · \(face)"
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                ForEach(AppTextStyle.allCases) { style in
                    VStack(alignment: .leading, spacing: 4) {
                        Text(label(for: style))
                            .appTextStyle(.labelMedium)
                            .foregroundStyle(AppColors.secondaryText(for: colorScheme))
                        Text("SKYDOWN")
                            .appTextStyle(style)
                            .fixedSize(horizontal: false, vertical: true)
                        Text("Wenn der Himmel fällt, beginnt ein neuer Horizont.")
                            .appTextStyle(style)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .foregroundStyle(AppColors.text(for: colorScheme))
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            .padding(20)
        }
        .background(AppColors.primaryBackground(for: colorScheme))
        .onAppear { SkydownFonts.register() }
    }
}

// `.large` is the 100 % Dynamic Type size; `.accessibility2` (body 33 pt vs 17 pt) is ≈ 200 %.
#Preview("Light · 1.0") {
    TypographyPreview()
        .environment(\.dynamicTypeSize, .large)
        .preferredColorScheme(.light)
}

#Preview("Light · 2.0") {
    TypographyPreview()
        .environment(\.dynamicTypeSize, .accessibility2)
        .preferredColorScheme(.light)
}

#Preview("Dark · 1.0") {
    TypographyPreview()
        .environment(\.dynamicTypeSize, .large)
        .preferredColorScheme(.dark)
}

#Preview("Dark · 2.0") {
    TypographyPreview()
        .environment(\.dynamicTypeSize, .accessibility2)
        .preferredColorScheme(.dark)
}
