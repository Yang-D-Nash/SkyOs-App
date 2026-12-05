import SwiftUI

struct AppNotificationCenterView: View {
    let uid: String
    let initialEventID: String?
    @StateObject private var store: AppNotificationStore
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var services: AppServices
    @EnvironmentObject private var authManager: AuthManager
    @ObservedObject private var permission = NotificationPermissionStore.shared
    @State private var target: AppNotificationTarget?
    @State private var opening = false
    @State private var filter = "all"
    @State private var showsCategories = false
    @State private var showsReadWarning = false
    @State private var initialEventSessionID: UUID?
    @State private var consumedInitialEventID: String?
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
            Group {
            if store.isCurrentSession && authManager.userSession?.id == uid {
            List {
                NotificationInboxHeader(compact: !store.items.isEmpty)
                    .listRowInsets(EdgeInsets()).listRowBackground(Color.clear).listRowSeparator(.hidden)
                Section(AppLocalized.text("notifications.inbox.delivery_title", fallback: "Delivery & system permission")) {
                    Text(!store.loaded ? AppLocalized.text("notifications.inbox.delivery_unknown", fallback: "Delivery availability is not loaded yet. Your choices do not enable server delivery.") : store.enabled ? "Versand freigegeben. Die Systemerlaubnis und deine Kategorien gelten zusätzlich." :
                        "Der neue Versand ist noch nicht freigegeben. Hier gespeicherte Einstellungen aktivieren keinen Serverversand.")
                        .font(.inter(.footnote)).foregroundStyle(.secondary)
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
                    Button(AppLocalized.text("shop.error.reload", fallback: "Erneut laden"), systemImage: "arrow.clockwise") { Task { await store.load() } }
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
                        Button(AppLocalized.text("project.draft.discard_action", fallback: "Änderungen verwerfen"), role: .destructive) { store.discardPreferences() }.disabled(store.busy)
                    } else if let feedback = store.feedback {
                        SkydownStatePanel(title: feedback,
                            message: "Deine Kategorien wurden übernommen. Die Systemerlaubnis und Serverfreigabe gelten weiterhin zusätzlich.",
                            colorScheme: scheme, tone: .success)
                    }
                } header: { Text(AppLocalized.text("settings.app_notification_center.what_would_you_like", fallback: "Was möchtest du erhalten?")) }
                footer: { Text(AppLocalized.text("settings.app_notification_center.reminders_stay_with_your", fallback: "Erinnerungen bleiben bei deinen Aufgaben. Werbung und Releases werden nicht automatisch aktiviert. Vorschauen bleiben neutral.")) }
                Section(AppLocalized.text("settings.app_notification_center.your_notifications", fallback: "Deine Benachrichtigungen")) {
                    SkydownEditorChoiceField(label: "Verlauf filtern", selection: $filter,
                        choices: [.init(id: "all", title: "Alle"), .init(id: "unread", title: "Ungelesen"),
                            .init(id: "chats", title: "Chats"), .init(id: "orders", title: AppLocalized.text("home.utility.orders", fallback: "Bestellungen")),
                            .init(id: "support", title: AppLocalized.text("support.app_support_request_sheet.support", fallback: "Support"))], colorScheme: scheme)
                    Text(AppLocalized.format("settings.app_notification_center.unread_in_loaded_entries", fallback: "%1$@ ungelesen in %2$@ geladenen Einträgen.", "\(store.items.filter { !$0.read }.count)", "\(store.items.count)"))
                        .font(.inter(.caption)).foregroundStyle(.secondary)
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
                        Button { Task { await openNotification(id: item.id) } } label: {
                            VStack(alignment: .leading, spacing: 6) {
                                Label(item.title, systemImage: item.read ? "bell" : "bell.badge").font(.inter(.headline))
                                Text(item.body).font(.inter(.subheadline))
                                Text(item.createdAt, format: .dateTime.day().month().hour().minute()).font(.inter(.caption)).foregroundStyle(.secondary)
                            }.padding(.vertical, 6)
                        }.buttonStyle(.borderless).disabled(store.busy)
                        .contextMenu {
                            Button(AppLocalized.text("settings.app_notification_center.mark_as_read", fallback: "Als gelesen markieren"), systemImage: "checkmark.circle") { Task { await store.markRead(id: item.id) } }.disabled(store.busy || item.read)
                        }
                        Spacer(minLength: 8)
                        if !item.read {
                            Button { Task { await store.markRead(id: item.id) } } label: {
                                Image(systemName: "checkmark.circle").frame(minWidth: 44, minHeight: 44)
                            }.buttonStyle(.borderless).accessibilityLabel(AppLocalized.text("settings.app_notification_center.mark_as_read", fallback: "Als gelesen markieren")).disabled(store.busy)
                        }
                        }
                    }
                    if store.before != nil { Button(AppLocalized.text("settings.app_notification_center.load_more", fallback: "Weitere laden")) { Task { await store.load(more: true) } }.disabled(store.busy) }
                }
            }
            } else {
                SkydownStatePanel(title: "Benachrichtigungen werden vorbereitet",
                    message: "Der Verlauf wird für dein aktuelles Konto geprüft.", colorScheme: scheme, isLoading: true)
            }
            }
            .scrollContentBackground(.hidden)
            .background(SkydownScreenBackground(colorScheme: scheme, world: .connection))
            .skydownSelectionFeedback(trigger: filter)
            .animation(reduceMotion ? nil : SkydownMotion.statusTransition, value: filter)
            .navigationTitle(AppLocalized.text("settings.notifications.title", fallback: "Benachrichtigungen"))
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button(AppLocalized.text("common.close", fallback: "Schließen"), systemImage: "xmark") { dismiss() } } }
            .refreshable { await store.load() }
            .task(id: authManager.currentSessionIdentity) {
                let identity = authManager.currentSessionIdentity
                let account = authManager
                if initialEventSessionID != identity { initialEventSessionID = identity; consumedInitialEventID = nil }
                target = nil; opening = false; showsReadWarning = false
                store.bindSession(id: identity, isCurrent: {
                    account.userSession?.id == uid && account.currentSessionIdentity == identity
                })
                await permission.refresh()
                guard store.isCurrentSession, authManager.currentSessionIdentity == identity, !Task.isCancelled else { return }
                await store.load()
                guard store.isCurrentSession, authManager.currentSessionIdentity == identity, !Task.isCancelled else { return }
                if let initialEventID, consumedInitialEventID != initialEventID {
                    consumedInitialEventID = initialEventID; await openNotification(id: initialEventID)
                }
            }
            .onDisappear { store.invalidate(); target = nil; opening = false; showsReadWarning = false }
            .onChange(of: authManager.currentSessionIdentity) { _, _ in target = nil; opening = false; showsReadWarning = false }
            .alert(AppLocalized.text("settings.app_notification_center.read_status_not_confirmed", fallback: "Lesestatus nicht bestätigt"), isPresented: $showsReadWarning) {
                Button(AppLocalized.text("settings.app_notification_center.open_target", fallback: "Ziel öffnen")) {
                    if let confirmed = store.takePendingTarget() { target = confirmed; opening = true }
                }
                Button(AppLocalized.text("settings.app_notification_center.stay_in_overview", fallback: "In Übersicht bleiben"), role: .cancel) { store.cancelPendingTarget() }
            } message: { Text(store.readWarning ?? "Das Ziel ist verfügbar. Das Markieren als gelesen ist nicht bestätigt.") }
            .sheet(isPresented: $opening) {
                if let target, store.isCurrentSession, authManager.userSession?.id == uid {
                    if let chat = target.chat {
                        DirectChatWorkspaceView(workspace: services.directChatWorkspace, uid: uid,
                            epoch: authManager.currentSessionIdentity,
                            isOwner: authManager.userSession?.isPlatformOwner == true,
                            canSupport: authManager.userSession?.resolvedRole == .admin, initialChat: chat)
                            .id(authManager.currentSessionIdentity)
                    }
                    else if target.type == "order" { OrderView(initialOrderID: target.reference) }
                    else if let support = target.support { NavigationStack { SupportConversationView(uid: uid, item: support) } }
                    else { NavigationStack { SupportRequestsView(uid: uid) } }
                }
            }
        }
    }
    private func openNotification(id: String) async {
        let identity = authManager.currentSessionIdentity
        let resolved = await store.open(id: id)
        guard store.isCurrentSession, authManager.userSession?.id == uid,
              authManager.currentSessionIdentity == identity, !Task.isCancelled else { return }
        target = resolved; opening = resolved != nil
        showsReadWarning = store.readWarning != nil
    }
}
