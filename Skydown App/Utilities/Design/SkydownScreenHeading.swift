import SwiftUI

/// Editorial hierarchy shared by secondary screens; no navigation or feature state.
/// SKYDOWN Deep: every secondary screen gets its own hero place (lit stage, viewfinder marks, Bodoni title).
struct SkydownScreenHeading: View {
    let title: String
    let colorScheme: ColorScheme
    var subtitle: String? = nil
    var section: String = "SKYDOWN"
    var world: SkydownAtmosphereWorld = .administration

    var body: some View {
        SkydownWorldSectionHeader(colorScheme: colorScheme, section: section, title: title,
                                  message: subtitle ?? "", world: world, role: .workspace)
            .padding(.horizontal, -SkydownWorldHeaderTokens.workspacePadding)
    }
}
