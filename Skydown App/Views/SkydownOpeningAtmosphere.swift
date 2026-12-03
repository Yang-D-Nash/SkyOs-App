import SwiftUI

/// SKYDOWN Deep arrival atmosphere: one quiet, deep light behind the skyline mark. Clean, no rays or fog.
/// Decorative and finite: it settles together with the mark, never loops, never takes input.
struct SkydownOpeningAtmosphere: View {
    let colorScheme: ColorScheme
    let settled: Bool
    static let cloud = Color(red: 201 / 255, green: 216 / 255, blue: 230 / 255)

    var body: some View {
        let w = SkydownCinemaTokens.openingMarkWidth
        let h = SkydownCinemaTokens.openingMarkHeight
        // The light fades out well inside its frame, so no edge of the frame is ever visible.
        // Kino-Titel: a neutral, cold projector light; no brand colour wash behind the mark.
        RadialGradient(colors: [Self.cloud.opacity(colorScheme == .dark ? 0.12 : 0.18), .clear],
                       center: .center, startRadius: 0, endRadius: w * 0.7)
            .frame(width: w * 1.6, height: h * 1.4)
            .offset(y: SkydownCinemaTokens.worldStagePadding - h * 0.18)
            .opacity(settled ? 1 : 0)
            .frame(maxWidth: .infinity)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }
}
