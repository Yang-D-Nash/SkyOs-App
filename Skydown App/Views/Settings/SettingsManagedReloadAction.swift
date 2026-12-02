import SwiftUI

/// Explicit local replacement only; does not read the server or write a profile.
struct SettingsManagedReloadAction: View {
    let colorScheme: ColorScheme
    let onReload: () -> Void
    @State private var asksToReload = false
    var body: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingMicro) {
            Text("Profilstand aktualisiert").font(AppTypography.sectionHeadline)
            Text("Dein Entwurf bleibt erhalten. Übernimm den zuletzt geladenen Profilstand ausdrücklich, bevor du weiter speicherst.")
                .font(AppTypography.bodyCaption)
            Button("Geladenen Profilstand übernehmen") { asksToReload = true }
                .frame(minHeight: SkydownActionTokens.minimumTarget)
        }
        .confirmationDialog("Entwurf durch geladenen Profilstand ersetzen?", isPresented: $asksToReload, titleVisibility: .visible) {
            Button("Entwurf verwerfen und übernehmen", role: .destructive, action: onReload)
            Button("Weiter ansehen", role: .cancel) {}
        } message: { Text("Nicht gespeicherte Änderungen dieses Kontos werden ersetzt. Es wird kein Abo gekauft und keine Serveränderung ausgelöst.") }
        .padding(16).skydownPanelSurface(colorScheme: colorScheme, appearance: .quiet)
    }
}
