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
                    Text(!store.loaded ? AppLocalized.text("notifications.inbox.delivery_unknown", fallback: "Delivery availability is not loaded yet. Your choices do not enable server delivery.") : store.enabled ? AppLocalized.text("notifications.status.delivery_on", fallback: "Server delivery is enabled. System permission and your categories still apply.") :
                        AppLocalized.text("notifications.status.delivery_off", fallback: "Server delivery is off. Saving your preferences does not enable it."))
                        .font(.inter(.footnote)).foregroundStyle(.secondary)
                    Button(AppLocalized.text(permission.permissionState == .notRequested ? "settings.notifications.allow" : "settings.notifications.manage", fallback: permission.permissionState == .notRequested ? "Allow notifications" : "Manage in iOS Settings")) {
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
                            Toggle(key == "chats" ? AppLocalized.text("notifications.ui.chats_requests", fallback: "Chats and contact requests") : key == "orders" ? AppLocalized.text("notifications.ui.orders_payments", fallback: "Orders and payments") : AppLocalized.text("notifications.ui.support_replies", fallback: "Support replies"),
                                isOn: Binding(get: { store.preferences[key] == true }, set: { store.preferences[key] = $0 }))
                        }.disabled(!store.loaded || store.busy)
                    } label: {
                        Label(AppLocalized.text("notifications.inbox.categories", fallback: "Edit categories"), systemImage: "slider.horizontal.3")
                            .frame(minHeight: 44)
                    }
                    if store.hasUnsavedPreferences {
                        SkydownStatePanel(title: AppLocalized.text("notifications.status.unsaved", fallback: "Unsaved changes"),
                            message: AppLocalized.text("notifications.status.unsaved_detail", fallback: "Save to apply these categories to your account."),
                            colorScheme: scheme, tone: .warning)
                        SkydownBrandActionButton(title: AppLocalized.text("common.save", fallback: "Save"), systemImage: "checkmark",
                            accent: AppColors.accent(for: scheme), colorScheme: scheme,
                            isEnabled: store.loaded && !store.busy && store.hasUnsavedPreferences,
                            action: { Task { await store.save() } })
                        Button(AppLocalized.text("project.draft.discard_action", fallback: "Änderungen verwerfen"), role: .destructive) { store.discardPreferences() }.disabled(store.busy)
                    } else if let feedback = store.feedback {
                        SkydownStatePanel(title: feedback,
                            message: AppLocalized.text("notifications.status.saved_detail", fallback: "Categories saved. System permission and server delivery still apply."),
                            colorScheme: scheme, tone: .success)
                    }
                } header: { Text(AppLocalized.text("settings.app_notification_center.what_would_you_like", fallback: "Was möchtest du erhalten?")) }
                footer: { Text(AppLocalized.text("settings.app_notification_center.reminders_stay_with_your", fallback: "Erinnerungen bleiben bei deinen Aufgaben. Werbung und Releases werden nicht automatisch aktiviert. Vorschauen bleiben neutral.")) }
                Section(AppLocalized.text("settings.app_notification_center.your_notifications", fallback: "Deine Benachrichtigungen")) {
                    SkydownEditorChoiceField(label: AppLocalized.text("notifications.ui.filter", fallback: "Filter history"), selection: $filter,
                        choices: [.init(id: "all", title: AppLocalized.text("notifications.ui.all", fallback: "All")), .init(id: "unread", title: AppLocalized.text("notifications.ui.unread", fallback: "Unread")),
                            .init(id: "chats", title: AppLocalized.text("notifications.ui.chats", fallback: "Chats")), .init(id: "orders", title: AppLocalized.text("home.utility.orders", fallback: "Bestellungen")),
                            .init(id: "support", title: AppLocalized.text("support.app_support_request_sheet.support", fallback: "Support"))], colorScheme: scheme)
                    Text(AppLocalized.format("settings.app_notification_center.unread_in_loaded_entries", fallback: "%1$@ ungelesen in %2$@ geladenen Einträgen.", "\(store.items.filter { !$0.read }.count)", "\(store.items.count)"))
                        .font(.inter(.caption)).foregroundStyle(.secondary)
                    if store.busy {
                        SkydownStatePanel(title: store.loaded ? AppLocalized.text("notifications.status.busy", fallback: "Please wait") : AppLocalized.text("notifications.status.loading", fallback: "Loading notifications"),
                            message: store.loaded ? AppLocalized.text("notifications.status.busy_detail", fallback: "Your action is being processed. Avoid tapping again.") : AppLocalized.text("notifications.status.loading_detail", fallback: "Fetching your settings and notification history."),
                            colorScheme: scheme, isLoading: true)
                    }
                    if store.loaded && !store.busy && store.error == nil && store.items.isEmpty {
                        SkydownStatePanel(title: AppLocalized.text("notifications.status.empty", fallback: "No notifications yet"),
                            message: AppLocalized.text("notifications.status.empty_detail", fallback: "Chat, order and support updates appear here when available."), colorScheme: scheme, systemImage: "bell")
                    }
                    if store.loaded && !store.busy && store.error == nil && !store.items.isEmpty && visibleItems.isEmpty {
                        SkydownStatePanel(title: AppLocalized.text("notifications.status.no_match", fallback: "No matching notifications loaded"),
                            message: AppLocalized.text("notifications.status.no_match_detail", fallback: "Choose a different filter or load more if another page is available."), colorScheme: scheme, systemImage: "line.3.horizontal.decrease.circle")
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
                SkydownStatePanel(title: AppLocalized.text("notifications.status.loading", fallback: "Loading notifications"),
                    message: AppLocalized.text("notifications.status.loading_detail", fallback: "Fetching your settings and notification history."), colorScheme: scheme, isLoading: true)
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
