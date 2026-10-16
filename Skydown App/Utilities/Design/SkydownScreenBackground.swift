import SwiftUI

/// Lightweight shared world for reading, forms and utility sheets.
/// Uses local procedural light, with no timers or downloaded media.
struct SkydownScreenBackground: View {
    let colorScheme: ColorScheme
    var world: SkydownAtmosphereWorld = .home
    var state: SkydownAtmosphereState = .idle

    var body: some View {
        ZStack {
            AppColors.primaryBackground(for: colorScheme)
            SkydownAtmosphereBackdrop(
                colorScheme: colorScheme,
                world: world,
                state: state,
                showsBrandMark: false
            )
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}
