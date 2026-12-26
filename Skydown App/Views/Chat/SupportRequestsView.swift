import SwiftUI

struct SupportRequestsView: View {
    @StateObject private var store: SupportRequestStore
    private let uid: String
    private let queue: Bool
    private let assigned: Bool
    @State private var composing = false
    @State private var title = ""
    @State private var details = ""
    @State private var wantsLive = false
    @State private var closing: SupportRequestItem?
    @State private var selected: SupportRequestItem?
    @State private var opening = false
    @Environment(\.colorScheme) private var scheme
    private var world: SkydownAtmosphereWorld { queue || assigned ? .administration : .connection }

    init(uid: String, queue: Bool = false, assigned: Bool = false) {
        self.uid = uid; self.queue = queue; self.assigned = assigned
        _store = StateObject(wrappedValue: SupportRequestStore(service: FirebaseSupportRequestService(uid: uid), queue: queue, assigned: assigned))
    }

    var body: some View {
        List {
            SupportInboxHeader(queue: queue, assigned: assigned, compact: !store.items.isEmpty)
                .listRowInsets(EdgeInsets()).listRowBackground(Color.clear).listRowSeparator(.hidden)
            Section {
                VStack(spacing: SkydownLayout.stackSpacingCompact) {
                    if !queue && !assigned {
                        SkydownBrandActionButton(
                            title: AppLocalized.text("support.inbox.new_request", fallback: "New request"),
                            systemImage: "square.and.pencil",
                            accent: AppColors.accent(for: scheme), colorScheme: scheme,
                            isEnabled: !store.busy, action: { composing = true }
                        )
                    }
                    SkydownBrandActionButton(
                        title: AppLocalized.text("common.refresh", fallback: "Refresh"),
                        systemImage: "arrow.clockwise",
                        accent: AppColors.accent(for: scheme), colorScheme: scheme,
                        role: .muted, isEnabled: !store.busy, isLoading: store.busy && !store.loaded,
                        action: { Task { await store.load() } }
                    )
                    Link(AppLocalized.text("chat.support_requests.contact_by_email_instead", fallback: "Alternativ per E-Mail kontaktieren"), destination: URL(string: "mailto:skydownent@gmail.com")!)
                        .frame(minHeight: SkydownActionTokens.minimumTarget)
                }
                .listRowBackground(Color.clear)
                .listRowSeparator(.hidden)
            }
            if store.busy || store.error != nil {
                SupportOperationFeedback(busy: store.busy, error: store.error, colorScheme: scheme,
                    busyTitle: store.loaded ? AppLocalized.text("support.experience.processing", fallback: "Processing request") : AppLocalized.text("support.states.loading_requests", fallback: "Loading requests"),
                    busyMessage: AppLocalized.text("support.states.wait_request", fallback: "Wait for confirmation before repeating the action."),
                    recoveryMessage: AppLocalized.text("support.states.refresh_list", fallback: "Refresh the list before sending or assigning again."))
            }
            if store.loaded && !store.busy && store.error == nil && store.items.isEmpty {
                SkydownStatePanel(title: AppLocalized.text("support.states.empty_requests", fallback: "No requests yet"),
                    message: queue || assigned ? AppLocalized.text("support.states.empty_team", fallback: "Available or assigned requests appear here. Refresh the list if needed.") : AppLocalized.text("support.states.empty_customer", fallback: "Choose New request to tell us how we can help. This does not start a live chat."),
                    colorScheme: scheme, systemImage: "bubble.left.and.bubble.right")
            }
            ForEach(store.items) { item in
                SupportRequestCard(item: item, queue: queue, assigned: assigned, busy: store.busy,
                    onAssign: { target in Task { await store.change("assign", item: item, targetUid: target ?? uid) } },
                    onTake: { Task { await store.change("take", item: item) } }, onClose: { closing = item },
                    onOpen: { selected = item; opening = true })
                    .listRowBackground(Color.clear)
            }
            Section {
                Text(AppLocalized.text("chat.support_requests.last_30_requests_updated", fallback: "Letzte 30 Anfragen, manuell aktualisiert. Nachrichten nach Übernahme; noch keine automatische Aktualisierung, Push- oder Wartezeitgarantie."))
                    .font(.inter(.footnote)).foregroundStyle(.secondary)
            }
        }
        .scrollContentBackground(.hidden)
        .background(SkydownScreenBackground(colorScheme: scheme, world: world))
        .skydownNavigationChrome(colorScheme: scheme)
        .scrollDismissesKeyboard(.interactively)
        .skydownKeyboardDismissToolbar()
        .navigationTitle(queue ? AppLocalized.text("support.states.inbox", fallback: "Support inbox") : (assigned ? AppLocalized.text("support.states.assigned", fallback: "Assigned to me") : AppLocalized.text("support.states.contact", fallback: "Contact and support")))
        .navigationBarTitleDisplayMode(.inline)
        .disabled(store.busy)
        .task { await store.load() }
        .navigationDestination(isPresented: $opening) {
            if let selected { SupportConversationView(uid: uid, item: selected, world: world).id(uid + selected.id) }
        }
        .confirmationDialog(AppLocalized.text("chat.support_requests.close_request", fallback: "Anfrage schließen?"), isPresented: Binding(get: { closing != nil }, set: { if !$0 { closing = nil } }), titleVisibility: .visible) {
            if let item = closing {
                Button(AppLocalized.text("chat.support_request_card.close_request", fallback: "Anfrage schließen"), role: .destructive) { closing = nil; Task { await store.change("close", item: item) } }
            }
            Button(AppLocalized.text("common.cancel", fallback: "Abbrechen"), role: .cancel) { closing = nil }
        } message: { Text(AppLocalized.text("chat.support_requests.the_request_will_be", fallback: "Die Anfrage wird geschlossen. Der vorhandene Verlauf wird dadurch nicht gelöscht.")) }
        .sheet(isPresented: $composing) {
            SupportRequestDraftForm(title: $title, details: $details, wantsLive: $wantsLive, busy: store.busy, error: store.error,
                onSend: {
                    Task {
                        if await store.create(title: title, body: details, live: wantsLive) {
                            title = ""; details = ""; composing = false
                        }
                    }
                }, onClose: { composing = false })
        }
        .onChange(of: store.accountRevision) { _, _ in
            composing = false; title = ""; details = ""; wantsLive = false
            closing = nil; selected = nil; opening = false
        }
    }
}
