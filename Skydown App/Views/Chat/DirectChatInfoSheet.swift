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
                        LabeledContent(AppLocalized.text("chat.direct_chat_info_sheet.your_chat_name", fallback: "Dein Chatname"), value: "@\(profile.handle)")
                        ShareLink(item: profile.handle) {
                            Label(AppLocalized.text("chat.direct_chat_info_sheet.share_chat_name", fallback: "Chatnamen teilen"), systemImage: "square.and.arrow.up")
                                .frame(minHeight: 44)
                        }
                    } footer: {
                        Text(AppLocalized.text("chat.direct_chat_info_sheet.share_your_exact_chat", fallback: "Teile deinen exakten Chatnamen. Kein öffentliches Nutzerverzeichnis. Deine E-Mail und Telefonnummer werden nicht angezeigt."))
                    }
                    .listRowBackground(Color.clear)
                }
                Section(AppLocalized.text("chat.direct_chat_info_sheet.help_support", fallback: "Hilfe & Support")) {
                    DirectChatSupportLinks(uid: uid, canSupport: canSupport, onFAQ: { showingFAQ = true })
                }
                .listRowBackground(Color.clear)
                if isOwner {
                    Section(AppLocalized.text("settings.root.command", fallback: "Verwaltung")) {
                        NavigationLink { ChatModerationView(uid: uid).id(uid) } label: {
                            Label(AppLocalized.text("chat.chat_moderation.chat_reports", fallback: "Chat-Meldungen"), systemImage: "flag").frame(minHeight: 44)
                        }
                    }
                    .listRowBackground(Color.clear)
                }
                Section(AppLocalized.text("chat.direct_chat_info_sheet.about_the_chat", fallback: "Über den Chat")) {
                    Label(AppLocalized.text("chat.direct_chat_info_sheet.cloud_chat_not_end", fallback: "Cloud-Chat · nicht Ende-zu-Ende-verschlüsselt"), systemImage: "lock.open")
                    Text(AppLocalized.text("chat.direct_chat_info_sheet.messages_are_processed_on", fallback: "Nachrichten werden auf dem Server verarbeitet. Die Live-Verbindung aktualisiert geöffnete Chats; sie zeigt nicht den Online-Status deines Kontakts."))
                    Text(AppLocalized.text("chat.direct_chat_info_sheet.a_check_mark_confirms", fallback: "Ein Haken bestätigt die Annahme durch den Server, nicht die Zustellung oder das Lesen einer Nachricht."))
                }.font(.footnote).listRowBackground(Color.clear)
            }
            // Premium-Audit 04.12.: Zeilen liegen auf der Atmosphäre statt in grauen Kästen; Markenton statt System-Blau.
            .tint(AppColors.accent(for: scheme))
            .scrollContentBackground(.hidden)
            .background(SkydownScreenBackground(colorScheme: scheme, world: .connection))
            .navigationTitle(AppLocalized.text("chat.direct_chat_info_sheet.chat_info", fallback: "Chat-Info")).navigationBarTitleDisplayMode(.inline)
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
