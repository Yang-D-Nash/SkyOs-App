import SwiftUI

/// Explicit local replacement only; does not read the server or write a profile.
struct SettingsManagedReloadAction: View {
    let colorScheme: ColorScheme
    let onReload: () -> Void
    @State private var asksToReload = false
    var body: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingMicro) {
            Text(AppLocalized.text("settings.settings_managed_reload_action.profile_state_updated", fallback: "Profilstand aktualisiert")).font(AppTypography.sectionHeadline)
            Text(AppLocalized.text("settings.settings_managed_reload_action.your_draft_is_kept", fallback: "Dein Entwurf bleibt erhalten. Übernimm den zuletzt geladenen Profilstand ausdrücklich, bevor du weiter speicherst."))
                .font(AppTypography.bodyCaption)
            Button(AppLocalized.text("settings.settings_managed_reload_action.apply_loaded_profile_state", fallback: "Geladenen Profilstand übernehmen")) { asksToReload = true }
                .frame(minHeight: SkydownActionTokens.minimumTarget)
        }
        .confirmationDialog(AppLocalized.text("settings.settings_managed_reload_action.replace_draft_with_loaded", fallback: "Entwurf durch geladenen Profilstand ersetzen?"), isPresented: $asksToReload, titleVisibility: .visible) {
            Button(AppLocalized.text("settings.settings_managed_reload_action.discard_draft_and_apply", fallback: "Entwurf verwerfen und übernehmen"), role: .destructive, action: onReload)
            Button(AppLocalized.text("settings.settings_managed_reload_action.keep_viewing", fallback: "Weiter ansehen"), role: .cancel) {}
        } message: { Text(AppLocalized.text("settings.settings_managed_reload_action.unsaved_changes_for_this", fallback: "Nicht gespeicherte Änderungen dieses Kontos werden ersetzt. Es wird kein Abo gekauft und keine Serveränderung ausgelöst.")) }
        .padding(16).skydownPanelSurface(colorScheme: colorScheme, appearance: .quiet)
    }
}
