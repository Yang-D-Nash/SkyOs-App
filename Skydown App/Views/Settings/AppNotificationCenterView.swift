import SwiftUI

struct AppNotificationCenterView: View {
    let uid: String
    let initialEventID: String?
    @StateObject private var store: AppNotificationStore
    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var permission = NotificationPermissionStore.shared
    @State private var target: AppNotificationTarget?
    @State private var opening = false
    @State private var filter = "all"
    private var visibleItems: [AppNotificationItem] {
        store.items.filter { filter == "all" || (filter == "unread" ? !$0.read : $0.category == filter) }
    }
    init(uid: String, initialEventID: String? = nil) {
        self.uid = uid; self.initialEventID = initialEventID
        _store = StateObject(wrappedValue: AppNotificationStore(service: FirebaseAppNotificationService(uid: uid)))
    }
    var body: some View {
        NavigationStack {
            List {
                Section("Mitteilungen") {
                    Text(store.enabled ? "Versand freigegeben. Die Systemerlaubnis und deine Kategorien gelten zusätzlich." :
                        "Der neue Versand ist noch nicht freigegeben. Hier gespeicherte Einstellungen aktivieren keinen Serverversand.")
                        .font(.footnote).foregroundStyle(.secondary)
                    Button(permission.notificationsEnabled ? "Systemeinstellungen öffnen" : "Mitteilungen erlauben") {
                        Task {
                            if permission.permissionState == .notRequested { _ = await permission.requestAuthorization() }
                            else { permission.openSystemSettings() }
                            await AppNotificationCoordinator.shared.syncDevice()
                        }
                    }
                }
                if let error = store.error { Section { DirectChatNotice(message: error) } }
                Section {
                    ForEach(["chats", "orders", "support"], id: \.self) { key in
                        Toggle(key == "chats" ? "Chats & Kontaktanfragen" : key == "orders" ? "Bestellungen & Zahlungen" : "Support-Antworten",
                            isOn: Binding(get: { store.preferences[key] == true }, set: { store.preferences[key] = $0 }))
                    }.disabled(!store.loaded || store.busy)
                    Button("Einstellungen speichern") { Task { await store.save() } }.disabled(!store.loaded || store.busy || !store.hasUnsavedPreferences)
                    if store.hasUnsavedPreferences {
                        Text("Ungespeicherte Kategorieänderungen").font(.caption)
                        Button("Änderungen verwerfen", role: .destructive) { store.discardPreferences() }.disabled(store.busy)
                    }
                    if let feedback = store.feedback { Text(feedback).font(.footnote) }
                } header: { Text("Was möchtest du erhalten?") }
                footer: { Text("Erinnerungen bleiben bei deinen Aufgaben. Werbung und Releases werden nicht automatisch aktiviert. Vorschauen bleiben neutral.") }
                Section("Deine Benachrichtigungen") {
                    Picker("Verlauf filtern", selection: $filter) {
                        Text("Alle").tag("all"); Text("Ungelesen").tag("unread")
                        Text("Chats").tag("chats"); Text("Bestellungen").tag("orders"); Text("Support").tag("support")
                    }.pickerStyle(.menu)
                    Text("\(store.items.filter { !$0.read }.count) ungelesen in \(store.items.count) geladenen Einträgen.")
                        .font(.caption).foregroundStyle(.secondary)
                    if store.busy { ProgressView("Wird geladen …") }
                    if store.loaded && store.items.isEmpty { Text("Noch keine Benachrichtigungen.").foregroundStyle(.secondary) }
                    if store.loaded && !store.items.isEmpty && visibleItems.isEmpty {
                        Text("Keine passenden Einträge geladen. Weitere Einträge können auf der nächsten Seite liegen.").font(.footnote).foregroundStyle(.secondary)
                    }
                    ForEach(visibleItems) { item in
                        HStack(alignment: .top) {
                        Button { Task { target = await store.open(id: item.id); opening = target != nil } } label: {
                            VStack(alignment: .leading, spacing: 6) {
                                Label(item.title, systemImage: item.read ? "bell" : "bell.badge").font(.headline)
                                Text(item.body).font(.subheadline)
                                Text(item.createdAt, format: .dateTime.day().month().hour().minute()).font(.caption).foregroundStyle(.secondary)
                            }.padding(.vertical, 6)
                        }.buttonStyle(.borderless).disabled(store.busy)
                        .contextMenu {
                            Button("Als gelesen markieren", systemImage: "checkmark.circle") { Task { await store.markRead(id: item.id) } }.disabled(store.busy || item.read)
                        }
                        Spacer(minLength: 8)
                        if !item.read {
                            Button { Task { await store.markRead(id: item.id) } } label: {
                                Image(systemName: "checkmark.circle").frame(minWidth: 44, minHeight: 44)
                            }.buttonStyle(.borderless).accessibilityLabel("Als gelesen markieren").disabled(store.busy)
                        }
                        }
                    }
                    if store.before != nil { Button("Weitere laden") { Task { await store.load(more: true) } }.disabled(store.busy) }
                }
            }
            .navigationTitle("Benachrichtigungen")
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Schließen", systemImage: "xmark") { dismiss() } } }
            .refreshable { await store.load() }
            .task {
                await permission.refresh(); await store.load()
                if let initialEventID { target = await store.open(id: initialEventID); opening = target != nil }
            }
            .sheet(isPresented: $opening) {
                if let target {
                    if let chat = target.chat { DirectChatView(uid: uid, initialChat: chat) }
                    else if target.type == "order" { OrderView(initialOrderID: target.reference) }
                    else if let support = target.support { NavigationStack { SupportConversationView(uid: uid, item: support) } }
                    else { NavigationStack { SupportRequestsView(uid: uid) } }
                }
            }
        }
    }
}
