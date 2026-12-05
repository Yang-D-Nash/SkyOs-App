import SwiftUI

/// Owner-only composition supplies the session-bound store; this leaf owns no SDK calls.
struct StoreProductConfigurationPanel: View {
    @Environment(\.colorScheme) private var colorScheme
    @StateObject var store: StoreProductConfigurationStore
    @State private var confirmsReload = false
    var body: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingCompact) {
            SkydownWorkspaceHeader(section: "Owner · Abo-Konfiguration", title: "Storeprodukte & Abos",
                message: "Eingetragene Kennungen sind kein Nachweis für gültige Storeprodukte, Preise oder erfolgreiche Käufe. Hier werden keine Abos gekauft oder gekündigt.", colorScheme: colorScheme)
            if store.loaded != nil {
                Text(store.dirty ? "Entwurf geändert · noch nicht gespeichert" : "Geladener Serverstand")
                    .font(AppTypography.bodyCaption)
                SettingsToggleCard(colorScheme: colorScheme, title: "KI-Abo-Freigabe", subtitle: "Nur aktivieren, wenn Storeprodukte und serverseitige Prüfung fertig sind.",
                    isOn: Binding(get: { store.draft.enabled }, set: { value in var draft = store.draft; draft.enabled = value; store.edit(draft) }))
                ForEach(Array(StoreProductConfiguration.fields.enumerated()), id: \.element) { index, key in
                    if !key.hasPrefix("android") || !AppleReviewCompliance.hidesThirdPartyMediaSurfaces {
                        SettingsFormInputField(title: StoreProductConfiguration.labels[index], text: Binding(
                            get: { store.draft.values[key] ?? "" }, set: { value in var draft = store.draft; draft.values[key] = value; store.edit(draft) }),
                            colorScheme: colorScheme, placeholder: key == "iosAppAppleId" ? "1234567890" : "Produkt- oder Preiskennung", keyboardType: key == "iosAppAppleId" ? .numberPad : .asciiCapable)
                    }
                }
                if let issue = store.draft.issue { Text(issue).font(.inter(.footnote)).foregroundStyle(AppColors.secondaryText(for: colorScheme)) }
                SkydownBrandActionButton(title: "Konfiguration speichern", accent: AppColors.accent(for: colorScheme), colorScheme: colorScheme, isEnabled: store.canSave, isLoading: store.busy) {
                    Task { await store.save() }
                }
            }
            if store.busy { ProgressView("Serverabgleich läuft") }
            if let message = store.message { Text(message).font(.inter(.footnote)).textSelection(.enabled) }
            Button(AppLocalized.text("chat.chat_operations.reload_server_status", fallback: "Serverstand neu laden")) {
                if store.dirty { confirmsReload = true } else { Task { await store.load() } }
            }.disabled(store.busy || store.invalidated)
        }
        .disabled(store.busy || store.invalidated)
        .padding(SkydownLayout.cardPadding)
        .skydownPanelSurface(colorScheme: colorScheme, appearance: .quiet)
        .task { if store.loaded == nil && store.message == nil { await store.load() } }
        .confirmationDialog(AppLocalized.text("settings.store_product_configuration_panel.replace_draft_with_server", fallback: "Entwurf durch Serverstand ersetzen?"), isPresented: $confirmsReload, titleVisibility: .visible) {
            Button(AppLocalized.text("settings.store_product_configuration_panel.discard_draft_and_reload", fallback: "Entwurf verwerfen und neu laden"), role: .destructive) { Task { await store.load(discard: true) } }
            Button(AppLocalized.text("project.draft.keep", fallback: "Weiter bearbeiten"), role: .cancel) {}
        }
    }
}
