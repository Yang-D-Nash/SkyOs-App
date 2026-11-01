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
    @State private var showsCategories = false
    @Environment(\.colorScheme) private var scheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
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
                NotificationInboxHeader(compact: !store.items.isEmpty)
                    .listRowInsets(EdgeInsets()).listRowBackground(Color.clear).listRowSeparator(.hidden)
                Section(AppLocalized.text("notifications.inbox.delivery_title", fallback: "Delivery & system permission")) {
                    Text(!store.loaded ? AppLocalized.text("notifications.inbox.delivery_unknown", fallback: "Delivery availability is not loaded yet. Your choices do not enable server delivery.") : store.enabled ? "Versand freigegeben. Die Systemerlaubnis und deine Kategorien gelten zusätzlich." :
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
                if let error = store.error { Section {
                    SkydownStatePanel(title: AppLocalized.text("feedback.state.error", fallback: "Error"),
                        message: error, colorScheme: scheme, tone: .error)
                    Button("Erneut laden", systemImage: "arrow.clockwise") { Task { await store.load() } }
                        .disabled(store.busy || store.hasUnsavedPreferences)
                } }
                Section {
                    DisclosureGroup(isExpanded: $showsCategories.animation(reduceMotion ? nil : SkydownMotion.statusTransition)) {
                        ForEach(["chats", "orders", "support"], id: \.self) { key in
                            Toggle(key == "chats" ? "Chats & Kontaktanfragen" : key == "orders" ? "Bestellungen & Zahlungen" : "Support-Antworten",
                                isOn: Binding(get: { store.preferences[key] == true }, set: { store.preferences[key] = $0 }))
                        }.disabled(!store.loaded || store.busy)
                    } label: {
                        Label(AppLocalized.text("notifications.inbox.categories", fallback: "Edit categories"), systemImage: "slider.horizontal.3")
                            .frame(minHeight: 44)
                    }
                    if store.hasUnsavedPreferences {
                        SkydownStatePanel(title: "Änderungen noch nicht gespeichert",
                            message: "Die Schalter zeigen deine Auswahl. Erst Speichern übernimmt sie für dein Konto.",
                            colorScheme: scheme, tone: .warning)
                        SkydownBrandActionButton(title: "Einstellungen speichern", systemImage: "checkmark",
                            accent: AppColors.accent(for: scheme), colorScheme: scheme,
                            isEnabled: store.loaded && !store.busy && store.hasUnsavedPreferences,
                            action: { Task { await store.save() } })
                        Button("Änderungen verwerfen", role: .destructive) { store.discardPreferences() }.disabled(store.busy)
                    } else if let feedback = store.feedback {
                        SkydownStatePanel(title: feedback,
                            message: "Deine Kategorien wurden übernommen. Die Systemerlaubnis und Serverfreigabe gelten weiterhin zusätzlich.",
                            colorScheme: scheme, tone: .success)
                    }
                } header: { Text("Was möchtest du erhalten?") }
                footer: { Text("Erinnerungen bleiben bei deinen Aufgaben. Werbung und Releases werden nicht automatisch aktiviert. Vorschauen bleiben neutral.") }
                Section("Deine Benachrichtigungen") {
                    SkydownEditorChoiceField(label: "Verlauf filtern", selection: $filter,
                        choices: [.init(id: "all", title: "Alle"), .init(id: "unread", title: "Ungelesen"),
                            .init(id: "chats", title: "Chats"), .init(id: "orders", title: "Bestellungen"),
                            .init(id: "support", title: "Support")], colorScheme: scheme)
                    Text("\(store.items.filter { !$0.read }.count) ungelesen in \(store.items.count) geladenen Einträgen.")
                        .font(.caption).foregroundStyle(.secondary)
                    if store.busy {
                        SkydownStatePanel(title: store.loaded ? "Bitte kurz warten" : "Mitteilungen werden geladen",
                            message: store.loaded ? "Deine Aktion wird verarbeitet. Bitte nicht mehrfach tippen." : "Deine Einstellungen und der Verlauf werden abgerufen.",
                            colorScheme: scheme, isLoading: true)
                    }
                    if store.loaded && !store.busy && store.error == nil && store.items.isEmpty {
                        SkydownStatePanel(title: "Noch keine Mitteilungen",
                            message: "Neue Chat-, Bestell- und Supporthinweise erscheinen hier, sobald sie vorliegen.", colorScheme: scheme, systemImage: "bell")
                    }
                    if store.loaded && !store.busy && store.error == nil && !store.items.isEmpty && visibleItems.isEmpty {
                        SkydownStatePanel(title: "Keine passenden Einträge geladen",
                            message: "Wähle einen anderen Filter oder lade weitere Einträge, sofern eine nächste Seite verfügbar ist.", colorScheme: scheme, systemImage: "line.3.horizontal.decrease.circle")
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
            .scrollContentBackground(.hidden)
            .background(SkydownScreenBackground(colorScheme: scheme, world: .connection))
            .skydownSelectionFeedback(trigger: filter)
            .animation(reduceMotion ? nil : SkydownMotion.statusTransition, value: filter)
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
