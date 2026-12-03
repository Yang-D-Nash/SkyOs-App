import SwiftUI

/// Das SKYDOWN-Skyline-Logo als ruhiges Wasserzeichen im Hintergrund. Statisch, eine Bundle-Grafik,
/// keine Animation, nicht bedienbar und für VoiceOver unsichtbar. Android: `SkydownBrandWatermark.kt`.
enum SkydownBrandWatermarkTokens {
    static let darkOpacity: Double = 0.07
    static let lightOpacity: Double = 0.05
    static let widthFraction: CGFloat = 0.72
    static let centerY: CGFloat = 0.5
}

struct SkydownBrandWatermark: View {
    let colorScheme: ColorScheme

    var body: some View {
        GeometryReader { proxy in
            Image("SkydownBrandLogo")
                .resizable()
                .scaledToFit()
                .frame(width: proxy.size.width * SkydownBrandWatermarkTokens.widthFraction)
                .position(x: proxy.size.width / 2, y: proxy.size.height * SkydownBrandWatermarkTokens.centerY)
                .opacity(colorScheme == .dark ? SkydownBrandWatermarkTokens.darkOpacity : SkydownBrandWatermarkTokens.lightOpacity)
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}
