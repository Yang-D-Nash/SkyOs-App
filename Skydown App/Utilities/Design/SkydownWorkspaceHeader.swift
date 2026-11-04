import SwiftUI

/// Compact editor context. Copy is supplied by the feature; this view grants no permissions.
struct SkydownWorkspaceHeader: View {
    let section: String
    let title: String
    let message: String
    let colorScheme: ColorScheme
    var world: SkydownAtmosphereWorld = .administration

    var body: some View {
        SkydownWorldSectionHeader(colorScheme: colorScheme, section: section,
            title: title, message: message, world: world, role: .workspace)
    }
}
