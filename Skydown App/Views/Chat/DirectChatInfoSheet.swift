import SwiftUI

/// Secondary account/help destinations. The messenger itself starts with actual conversations.
struct DirectChatInfoSheet: View {
    let uid: String
    @ObservedObject var store: DirectChatStore
    let isOwner: Bool
    let canSupport: Bool
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var scheme
    @State private var showingFAQ = false

    var body: some View {
        NavigationStack {
            List {
                if let profile = store.profile {
                    Section {
                        LabeledContent("Dein Chatname", value: "@\(profile.handle)")
                        ShareLink(item: profile.handle) {
                            Label("Chatnamen teilen", systemImage: "square.and.arrow.up")
                                .frame(minHeight: 44)
                        }
                    } footer: {
                        Text("Teile deinen exakten Chatnamen. Kein öffentliches Nutzerverzeichnis. Deine E-Mail und Telefonnummer werden nicht angezeigt.")
                    }
                    .listRowBackground(Color.clear)
                }
                Section("Hilfe & Support") {
                    DirectChatSupportLinks(uid: uid, canSupport: canSupport, onFAQ: { showingFAQ = true })
                }
                .listRowBackground(Color.clear)
                if isOwner {
                    Section("Verwaltung") {
                        NavigationLink { ChatModerationView(uid: uid).id(uid) } label: {
                            Label("Chat-Meldungen", systemImage: "flag").frame(minHeight: 44)
                        }
                    }
                    .listRowBackground(Color.clear)
                }
                Section("Über den Chat") {
                    Label("Cloud-Chat · nicht Ende-zu-Ende-verschlüsselt", systemImage: "lock.open")
                    Text("Nachrichten werden auf dem Server verarbeitet. Die Live-Verbindung aktualisiert geöffnete Chats; sie zeigt nicht den Online-Status deines Kontakts.")
                    Text("Ein Haken bestätigt die Annahme durch den Server, nicht die Zustellung oder das Lesen einer Nachricht.")
                }.font(.footnote).listRowBackground(Color.clear)
            }
            // Premium-Audit 04.12.: Zeilen liegen auf der Atmosphäre statt in grauen Kästen; Markenton statt System-Blau.
            .tint(AppColors.accent(for: scheme))
            .scrollContentBackground(.hidden)
            .background(SkydownScreenBackground(colorScheme: scheme, world: .connection))
            .navigationTitle("Chat-Info").navigationBarTitleDisplayMode(.inline)
            .skydownNavigationChrome(colorScheme: scheme)
            .toolbar { ToolbarItem(placement: .cancellationAction) {
                Button(AppLocalized.text("common.close", fallback: "Close"), systemImage: "xmark") { dismiss() }
                    .labelStyle(.iconOnly).frame(minWidth: 44, minHeight: 44)
            } }
            .sheet(isPresented: $showingFAQ) { AppFAQView() }
        }
        .onChange(of: store.accountRevision) { _, _ in showingFAQ = false; dismiss() }
    }
}
