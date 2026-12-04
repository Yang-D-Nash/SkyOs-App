//
//  MerchandiseViewModel.swift
//  Skydown App
//
//  Created by Yang D. Nash on 23.07.25.
//

import Foundation
import UserNotifications
import FirebaseFirestore
import FirebaseAuth
import UserNotifications

@MainActor
final class MerchandiseViewModel: ObservableObject {
    @Published var merchandiseItems: [MerchandiseItem] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var isStoreOpen = false
    @Published var isUpdatingStoreState = false
    var isSyncingCatalog: Bool { isLoading }

    // Toast
    @Published var toastMessage = ""
    @Published var showToast = false
    @Published var toastStyle: ToastStyle = .info
    private let merchandiseService: MerchandiseServicing
    private let merchStoreStatusService: MerchStoreStatusServicing
    private let authManager: AuthManager
    private var stopObservingItems: (() -> Void)?
    private var stopObservingStoreStatus: (() -> Void)?
    private var allItems: [MerchandiseItem] = []
    private var catalogGeneration = 0
    private var categoryListener: ListenerRegistration?
    private var categoryData: [String: [String: Any]] = [:]

    private var canManageMerchandise: Bool {
        authManager.userSession?.isPlatformOwner == true
    }

    init(
        merchandiseService: MerchandiseServicing = FirebaseMerchandiseService(),
        merchStoreStatusService: MerchStoreStatusServicing = FirestoreMerchStoreStatusService(),
        authManager: AuthManager
    ) {
        self.merchandiseService = merchandiseService
        self.merchStoreStatusService = merchStoreStatusService
        self.authManager = authManager

        Task { [weak self] in
            for await _ in authManager.$userSession.values {
                guard let self else { return }
                self.merchandiseItems = self.filterVisibleItems(self.allItems)
            }
        }
    }

    func fetchData() {
        catalogGeneration += 1
        let generation = catalogGeneration
        isLoading = true
        errorMessage = nil

        stopObservingItems?()
        observeStoreStatusIfNeeded()
        if categoryListener == nil {
            categoryListener = Firestore.firestore().collection("merchCategories").addSnapshotListener { [weak self] snapshot, error in
                Task { @MainActor in
                    guard let self else { return }
                    if let snapshot {
                        self.categoryData = Dictionary(uniqueKeysWithValues: snapshot.documents.map { ($0.documentID, $0.data()) })
                    } else if error != nil {
                        // Fail closed for categorized products if visibility cannot be verified.
                        self.categoryData = [:]
                    }
                    self.merchandiseItems = self.filterVisibleItems(self.allItems)
                }
            }
        }

        stopObservingItems = merchandiseService.observeItems { [weak self] result in
            guard let self, generation == self.catalogGeneration else { return }
            self.isLoading = false

            switch result {
            case .success(let items):
                self.errorMessage = nil
                self.allItems = items
                self.merchandiseItems = self.filterVisibleItems(items)
            case .failure(let error):
                skydownDebugLog("Dev Fehler fetchData:", error.localizedDescription)
                self.errorMessage = Self.userFacingMerchandiseLoadError(error)
                let value = error as NSError
                let transient = (value.domain == FirestoreErrorDomain && [
                    FirestoreErrorCode.unavailable.rawValue, FirestoreErrorCode.deadlineExceeded.rawValue,
                    FirestoreErrorCode.cancelled.rawValue
                ].contains(value.code)) || (value.domain == NSURLErrorDomain && [
                    NSURLErrorNotConnectedToInternet, NSURLErrorNetworkConnectionLost, NSURLErrorTimedOut
                ].contains(value.code))
                // Old public content may survive a transient connection failure, never an access denial.
                if !transient { self.allItems = [] }
                self.merchandiseItems = self.filterVisibleItems(self.allItems)
            }
        }
    }

    func confirmLaunchCostReview() async {
        guard canManageMerchandise, !isUpdatingStoreState else { return }
        isUpdatingStoreState = true
        defer { isUpdatingStoreState = false }
        do {
            try await merchStoreStatusService.confirmLaunchCostReview()
            showUserToast("Kostenfreigabe gespeichert. Der Shop wurde dadurch nicht geöffnet.", style: .success)
        } catch { showUserToast(error.localizedDescription, style: .error) }
    }

    func toggleStoreOpen() async {
        guard !isUpdatingStoreState else { return }
        guard canManageMerchandise else {
            showUserToast("Nur der Owner darf den Merch Store schalten.", style: .error)
            return
        }

        isUpdatingStoreState = true
        defer { isUpdatingStoreState = false }

        do {
            let nextState = !isStoreOpen
            if nextState && !merchandiseItems.contains(where: { item in
                item.isVisibleInApp && item.available && item.availableForSale && !item.isArchived &&
                !item.isLegacyShopifyImport && item.price.isFinite && item.price > 0 &&
                (item.variants.isEmpty || item.variants.contains { $0.availableForSale && $0.price.isFinite && $0.price > 0 })
            }) {
                showUserToast("Noch kein Piece ist vollständig veröffentlicht und verkäuflich. Bitte zuerst ein Piece samt Varianten freigeben.", style: .error)
                return
            }
            try await merchStoreStatusService.updateStoreOpen(nextState)
            showUserToast(nextState ? "Merch Store geöffnet." : "Merch Store geschlossen.", style: .success)
        } catch {
            showUserToast(
                "Store-Status nicht geändert: \(error.localizedDescription)",
                style: .error
            )
        }
    }

    private func showUserToast(_ message: String, style: ToastStyle) {
        toastMessage = message
        toastStyle = style
        showToast = true
    }

    private func observeStoreStatusIfNeeded() {
        guard stopObservingStoreStatus == nil else { return }

        stopObservingStoreStatus = merchStoreStatusService.observeStatus { [weak self] result in
            guard let self else { return }

            switch result {
            case .success(let status):
                self.isStoreOpen = status.isOpen
            case .failure(let error):
                self.isStoreOpen = false
                skydownDebugLog("Merch store status observe:", error.localizedDescription)
                self.showUserToast(
                    "Store-Status unbekannt. Der Shop bleibt vorsichtshalber geschlossen.",
                    style: .error
                )
            }
        }
    }

    private func filterVisibleItems(_ items: [MerchandiseItem]) -> [MerchandiseItem] {
        let activeItems = items.filter { item in
            !item.isLegacyShopifyImport && !item.isArchived
        }
        let visibleItems = activeItems.filter { item in
            guard !canManageMerchandise else { return true }
            guard item.isVisibleInApp else { return false }
            guard !item.categoryId.isEmpty else { return true }
            guard let category = categoryData[item.categoryId] else { return false }
            return category["isVisibleInApp"] as? Bool != false
        }.map { original in
            var item = original
            if let name = categoryData[item.categoryId]?["name"] as? String { item.category = name }
            return item
        }
        return visibleItems.sorted {
            if $0.featured != $1.featured {
                return $0.featured && !$1.featured
            }
            if $0.sortOrder != $1.sortOrder {
                return $0.sortOrder < $1.sortOrder
            }
            return $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending
        }
    }

    /// No raw `NSError` strings in UI — release-safe copy for shoppers.
    private static func userFacingMerchandiseLoadError(_ error: Error) -> String {
        let ns = error as NSError
        if ns.domain == NSURLErrorDomain {
            switch ns.code {
            case NSURLErrorNotConnectedToInternet, NSURLErrorNetworkConnectionLost, NSURLErrorTimedOut, -1009:
                return "Keine Verbindung. Bitte WLAN oder Mobilfunk prüfen und erneut versuchen."
            default:
                break
            }
        }
        let desc = ns.localizedDescription
        if desc.localizedCaseInsensitiveContains("permission")
            || desc.localizedCaseInsensitiveContains("insufficient") {
            return "Zugriff auf den Shop verweigert. Bitte neu anmelden oder es später erneut versuchen."
        }
        return "Der Shop konnte gerade nicht geladen werden. Bitte in Kürze erneut versuchen."
    }

    deinit {
        categoryListener?.remove()
        stopObservingItems?()
        stopObservingStoreStatus?()
    }
}

struct FeaturedHomeVideo: Identifiable {
    let id: String
    let title: String
    let projectName: String
    let notes: String
    let downloadURL: String
    let externalURL: String
    let embedURL: String
    let sourceProvider: String

    var provider: ExternalMediaProvider {
        ExternalMediaProvider(rawValueOrDefault: sourceProvider)
    }

    var isYouTubeSource: Bool {
        isYouTubeVideoURL(embedURL.isEmpty ? externalURL : embedURL)
    }

    var nativePlaybackURLString: String {
        let trimmedDownloadURL = downloadURL.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmedDownloadURL.isEmpty {
            return trimmedDownloadURL
        }

        let trimmedExternalURL = externalURL.trimmingCharacters(in: .whitespacesAndNewlines)
        return isDirectFeaturedHomeVideoURL(trimmedExternalURL) ? trimmedExternalURL : ""
    }

    var usesEmbeddedPreview: Bool {
        provider != .firebaseStorage && !embedURL.isEmpty && nativePlaybackURLString.isEmpty
    }

    var supportsInlinePlayback: Bool {
        usesEmbeddedPreview || !nativePlaybackURLString.isEmpty
    }

    var opensOriginalInApp: Bool {
        !openURLString.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var originalDestinationDescription: String {
        if openURLString.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            return AppLocalized.text("videohub.destination.no_original", fallback: "No original link available.")
        }

        if !nativePlaybackURLString.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            return AppLocalized.text("videohub.destination.inline_player", fallback: "This clip starts directly in the in-app viewer.")
        }

        return AppLocalized.text("videohub.destination.web_view", fallback: "This link opens in an in-app web view with back and close.")
    }

    var openURLString: String {
        externalURL.isEmpty ? downloadURL : externalURL
    }
}

private func isDirectFeaturedHomeVideoURL(_ value: String) -> Bool {
    let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
    guard let url = URL(string: trimmed) else { return false }
    let path = url.path.lowercased()
    return path.hasSuffix(".mp4")
        || path.hasSuffix(".mov")
        || path.hasSuffix(".m4v")
        || path.hasSuffix(".webm")
        || path.hasSuffix(".m3u8")
}

@MainActor
final class HomeViewModel: ObservableObject {
    struct ProductivityReminder: Identifiable {
        let id: String
        let title: String
        let dueAt: Date?
        let isUpcoming: Bool
    }

    struct ProductivityTask: Identifiable {
        let id: String
        let title: String
        let dueAt: Date?
    }

    struct ProductivityNote: Identifiable {
        let id: String
        let title: String
        let updatedAt: Date?
    }

    @Published var featuredTrack: Track?
    @Published var featuredVideo: FeaturedHomeVideo?
    @Published var homeTrackMessage: String?
    @Published var homeVideoMessage: String?
    @Published var aiUsageWarning: String?
    @Published var creatorLimitZone = false
    @Published var agentRunning = false
    @Published var workflowWaiting = false
    @Published var commerceSignal: String?
    @Published var syncPaused = false
    @Published var recoverableError: String?
    @Published var newDataAvailable = false
    @Published var contentSignal: String?
    @Published var dueTodayReminders: [ProductivityReminder] = []
    @Published var upcomingReminders: [ProductivityReminder] = []
    @Published var openTasks: [ProductivityTask] = []
    @Published var recentNotes: [ProductivityNote] = []

    private let musicService: MusicServicing
    private let firestore = Firestore.firestore()
    private let featuredArtists = zweizweiCanonicalArtists
    private var refreshGeneration: UInt = 0
    /// Separate from `refreshGeneration`: a productivity-only reload must not drop a running full refresh.
    private var productivityGeneration: UInt = 0
    private let noteRetentionTimeInterval: TimeInterval = 7 * 24 * 60 * 60

    init(musicService: MusicServicing = SpotifyMusicService()) {
        self.musicService = musicService
    }

    /// After creating an item only the productivity lists can change; track, video and signals stay.
    func refreshProductivity() {
        productivityGeneration &+= 1
        let generation = productivityGeneration
        Task {
            let productivity = await loadProductivitySnapshot()
            guard generation == productivityGeneration else { return }
            applyProductivity(productivity)
        }
    }

    private func applyProductivity(_ productivity: HomeProductivitySnapshot) {
        dueTodayReminders = productivity.dueTodayReminders
        upcomingReminders = productivity.upcomingReminders
        openTasks = productivity.openTasks
        recentNotes = productivity.recentNotes
    }

    func refresh() {
        refreshGeneration &+= 1
        let generation = refreshGeneration
        productivityGeneration &+= 1
        let productivityRun = productivityGeneration
        Task {
            await withTaskGroup(of: HomeRefreshResult.self) { group in
                group.addTask { .track(await self.loadLatestTrack()) }
                group.addTask { .video(await self.loadLatestVideo()) }
                group.addTask { .signals(await self.loadRuntimeSignals()) }
                group.addTask { .productivity(await self.loadProductivitySnapshot()) }

                for await result in group {
                    guard generation == refreshGeneration else { continue }
                    switch result {
                    case .track(let track):
                        featuredTrack = track
                        homeTrackMessage = track == nil
                            ? AppLocalized.text(
                                "home.track.placeholder",
                                fallback: "New song soon."
                            )
                            : nil
                        contentSignal = buildContentSignal()
                    case .video(let video):
                        featuredVideo = video
                        homeVideoMessage = video == nil
                            ? AppLocalized.text(
                                "home.video.placeholder",
                                fallback: "New video soon."
                            )
                            : nil
                        contentSignal = buildContentSignal()
                    case .signals(let signals):
                        aiUsageWarning = signals.aiUsageWarning
                        creatorLimitZone = signals.creatorLimitZone
                        agentRunning = signals.agentRunning
                        workflowWaiting = signals.workflowWaiting
                        commerceSignal = signals.commerceSignal
                        syncPaused = signals.syncPaused
                        recoverableError = signals.recoverableError
                        newDataAvailable = signals.newDataAvailable
                        contentSignal = buildContentSignal()
                    case .productivity(let productivity):
                        guard productivityRun == productivityGeneration else { continue }
                        applyProductivity(productivity)
                    }
                }
            }
        }
    }

    func createReminder(title: String, dueAt: Date, requestID: String = UUID().uuidString,
                        expectedUID: String, isCurrentSession: @escaping () -> Bool,
                        requestTimezone: String? = nil) async throws {
        guard let uid = Auth.auth().currentUser?.uid, uid == expectedUID,
              isCurrentSession() else { throw CancellationError() }
        let normalizedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !normalizedTitle.isEmpty, normalizedTitle.utf16.count <= 180, dueAt > Date() else {
            throw NSError(domain: "Reminder", code: 400, userInfo: [NSLocalizedDescriptionKey:
                AppLocalized.text("home.reminder.form.future", fallback: "Choose a future date and time.")])
        }
        let request = HomeReminderSubmission(title: normalizedTitle, dueAt: dueAt, id: requestID)
        try await FirebaseHomeReminderWriter(database: firestore).create(uid: uid, request: request,
            timezone: requestTimezone ?? TimeZone.current.identifier)
        guard isCurrentSession(), Auth.auth().currentUser?.uid == uid else { throw CancellationError() }
        scheduleReminderLocalNotification(id: request.id, title: normalizedTitle, at: dueAt)
        refreshProductivity()
    }

    func createTask(title: String, details: String, dueAt: Date? = nil,
                    expectedUID: String, isCurrentSession: @escaping () -> Bool) async throws {
        guard let uid = Auth.auth().currentUser?.uid, uid == expectedUID, isCurrentSession() else { throw CancellationError() }
        let normalizedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        let normalizedDetails = details.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !normalizedTitle.isEmpty else { return }
        var payload: [String: Any] = [
            "title": normalizedTitle,
            "description": normalizedDetails,
            "status": "open",
            "priority": "normal",
            "source": "manual",
            "createdAt": FieldValue.serverTimestamp(),
            "updatedAt": FieldValue.serverTimestamp()
        ]
        if let dueAt {
            payload["dueAt"] = Timestamp(date: dueAt)
        }
        try await firestore
            .collection("users")
            .document(uid)
            .collection("tasks")
            .addDocument(data: payload)
        guard isCurrentSession(), Auth.auth().currentUser?.uid == uid else { throw CancellationError() }
        refreshProductivity()
    }

    func createNote(title: String, content: String,
                    expectedUID: String, isCurrentSession: @escaping () -> Bool) async throws {
        guard let uid = Auth.auth().currentUser?.uid, uid == expectedUID, isCurrentSession() else { throw CancellationError() }
        let normalizedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        let normalizedContent = content.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !normalizedTitle.isEmpty || !normalizedContent.isEmpty else { return }
        let safeTitle = normalizedTitle.isEmpty ? "Untitled" : normalizedTitle
        let expiresAt = Date().addingTimeInterval(noteRetentionTimeInterval)
        try await firestore
            .collection("users")
            .document(uid)
            .collection("notes")
            .addDocument(data: [
                "title": safeTitle,
                "content": normalizedContent,
                "source": "manual",
                "expiresAt": Timestamp(date: expiresAt),
                "createdAt": FieldValue.serverTimestamp(),
                "updatedAt": FieldValue.serverTimestamp()
            ])
        guard isCurrentSession(), Auth.auth().currentUser?.uid == uid else { throw CancellationError() }
        refreshProductivity()
    }

    func updateReminderTitle(reminderID: String, title: String) async throws {
        guard let uid = Auth.auth().currentUser?.uid else { return }
        let normalizedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !normalizedTitle.isEmpty else { return }
        try await firestore
            .collection("users")
            .document(uid)
            .collection("reminders")
            .document(reminderID)
            .setData([
                "title": normalizedTitle,
                "updatedAt": FieldValue.serverTimestamp()
            ], merge: true)
        // Patch locally: the confirmed write changes nothing else on Home, so no re-read.
        let rename = { (item: ProductivityReminder) in
            item.id == reminderID
                ? ProductivityReminder(id: item.id, title: normalizedTitle, dueAt: item.dueAt, isUpcoming: item.isUpcoming)
                : item
        }
        dueTodayReminders = dueTodayReminders.map(rename)
        upcomingReminders = upcomingReminders.map(rename)
    }

    func deleteReminder(reminderID: String) async throws {
        guard let uid = Auth.auth().currentUser?.uid else { return }
        cancelReminderLocalNotification(id: reminderID)
        try await firestore
            .collection("users")
            .document(uid)
            .collection("reminders")
            .document(reminderID)
            .delete()
        dueTodayReminders.removeAll { $0.id == reminderID }
        upcomingReminders.removeAll { $0.id == reminderID }
        // A shortened list may now leave room for an item beyond the visible window.
        refreshProductivity()
    }

    func updateTaskTitle(taskID: String, title: String) async throws {
        guard let uid = Auth.auth().currentUser?.uid else { return }
        let normalizedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !normalizedTitle.isEmpty else { return }
        try await firestore
            .collection("users")
            .document(uid)
            .collection("tasks")
            .document(taskID)
            .setData([
                "title": normalizedTitle,
                "updatedAt": FieldValue.serverTimestamp()
            ], merge: true)
        openTasks = openTasks.map {
            $0.id == taskID ? ProductivityTask(id: $0.id, title: normalizedTitle, dueAt: $0.dueAt) : $0
        }
    }

    func deleteTask(taskID: String) async throws {
        guard let uid = Auth.auth().currentUser?.uid else { return }
        try await firestore
            .collection("users")
            .document(uid)
            .collection("tasks")
            .document(taskID)
            .delete()
        openTasks.removeAll { $0.id == taskID }
        refreshProductivity()
    }

    func updateNoteTitle(noteID: String, title: String) async throws {
        guard let uid = Auth.auth().currentUser?.uid else { return }
        let normalizedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !normalizedTitle.isEmpty else { return }
        try await firestore
            .collection("users")
            .document(uid)
            .collection("notes")
            .document(noteID)
            .setData([
                "title": normalizedTitle,
                "updatedAt": FieldValue.serverTimestamp()
            ], merge: true)
        // Renaming bumps updatedAt, so the note moves to the top like the server order would show it.
        if let index = recentNotes.firstIndex(where: { $0.id == noteID }) {
            recentNotes.remove(at: index)
            recentNotes.insert(ProductivityNote(id: noteID, title: normalizedTitle, updatedAt: Date()), at: 0)
        }
    }

    func deleteNote(noteID: String) async throws {
        guard let uid = Auth.auth().currentUser?.uid else { return }
        try await firestore
            .collection("users")
            .document(uid)
            .collection("notes")
            .document(noteID)
            .delete()
        recentNotes.removeAll { $0.id == noteID }
        refreshProductivity()
    }

    private func scheduleReminderLocalNotification(id: String, title: String, at date: Date) {
        guard date.timeIntervalSinceNow > 2 else { return }
        let content = UNMutableNotificationContent()
        content.title = AppLocalized.text("notification.productivity_reminder.title", fallback: "Reminder")
        content.body = title
        content.sound = .default
        var cal = Calendar.current
        cal.timeZone = .current
        let parts = cal.dateComponents([.year, .month, .day, .hour, .minute], from: date)
        let trigger = UNCalendarNotificationTrigger(dateMatching: parts, repeats: false)
        let request = UNNotificationRequest(
            identifier: "skyos_reminder_\(id)",
            content: content,
            trigger: trigger
        )
        UNUserNotificationCenter.current().add(request) { _ in }
    }

    private func cancelReminderLocalNotification(id: String) {
        UNUserNotificationCenter.current()
            .removePendingNotificationRequests(withIdentifiers: ["skyos_reminder_\(id)"])
    }

    private func loadProductivitySnapshot() async -> HomeProductivitySnapshot {
        guard let uid = Auth.auth().currentUser?.uid else {
            return HomeProductivitySnapshot()
        }

        // Targeted reads (audit 04.12., ~52 instead of up to 140 documents). Every writer (app, Android,
        // server callable, workflow) stores reminders with a `scheduledAt` Timestamp, tasks with
        // `status` open/completed and notes with `updatedAt`; single-field indexes cover all three.
        // Home shows at most 5 + 5 reminders, 6 tasks and 6 notes.
        async let remindersSnapshot = firestore.collection("users")
            .document(uid)
            .collection("reminders")
            .whereField("scheduledAt", isGreaterThanOrEqualTo: Timestamp(date: Date()))
            .order(by: "scheduledAt")
            .limit(to: 20)
            .getDocuments()

        async let tasksSnapshot = firestore.collection("users")
            .document(uid)
            .collection("tasks")
            .whereField("status", isEqualTo: "open")
            .limit(to: 20)
            .getDocuments()

        async let notesSnapshot = firestore.collection("users")
            .document(uid)
            .collection("notes")
            .order(by: "updatedAt", descending: true)
            .limit(to: 12)
            .getDocuments()

        var dueToday: [ProductivityReminder] = []
        var upcoming: [ProductivityReminder] = []
        var tasks: [ProductivityTask] = []
        var notes: [ProductivityNote] = []
        let now = Date()
        let endOfDay = Calendar.current.startOfDay(for: now).addingTimeInterval(24 * 60 * 60)

        if let reminderDocs = try? await remindersSnapshot {
            for document in reminderDocs.documents {
                let data = document.data()
                let title = (data["title"] as? String)?
                    .trimmingCharacters(in: .whitespacesAndNewlines)
                    .isEmpty == false
                    ? (data["title"] as? String ?? "")
                    : ((data["text"] as? String ?? data["message"] as? String ?? "").trimmingCharacters(in: .whitespacesAndNewlines))
                guard !title.isEmpty else { continue }
                let dueAt = Self.resolveDate(
                    candidates: [
                        data["dueAt"],
                        data["scheduledAt"],
                        data["scheduledFor"],
                        data["remindAt"],
                        data["triggerAt"],
                        data["date"]
                    ]
                )
                let item = ProductivityReminder(
                    id: document.documentID,
                    title: title,
                    dueAt: dueAt,
                    isUpcoming: (dueAt ?? .distantPast) >= now
                )
                if let dueAt, dueAt >= now, dueAt < endOfDay {
                    dueToday.append(item)
                } else if let dueAt, dueAt >= now {
                    upcoming.append(item)
                }
            }
        }

        if let taskDocs = try? await tasksSnapshot {
            for document in taskDocs.documents {
                let data = document.data()
                let status = (data["status"] as? String ?? "open").lowercased()
                guard status != "completed" else { continue }
                let title = (data["title"] as? String ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
                guard !title.isEmpty else { continue }
                let dueAt = Self.resolveDate(candidates: [data["dueAt"], data["scheduledAt"]])
                if let dueAt, dueAt < now {
                    try? await firestore
                        .collection("users")
                        .document(uid)
                        .collection("tasks")
                        .document(document.documentID)
                        .delete()
                    continue
                }
                tasks.append(
                    ProductivityTask(
                        id: document.documentID,
                        title: title,
                        dueAt: dueAt
                    )
                )
            }
        }

        if let noteDocs = try? await notesSnapshot {
            for document in noteDocs.documents {
                let data = document.data()
                let createdAt = Self.resolveDate(candidates: [data["createdAt"]])
                let expiresAt = Self.resolveDate(candidates: [data["expiresAt"]])
                let effectiveExpiry: Date? = expiresAt
                    ?? createdAt.map { $0.addingTimeInterval(noteRetentionTimeInterval) }
                if let cut = effectiveExpiry, now >= cut {
                    try? await firestore
                        .collection("users")
                        .document(uid)
                        .collection("notes")
                        .document(document.documentID)
                        .delete()
                    continue
                }
                let rawTitle = (data["title"] as? String ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
                let content = (data["content"] as? String ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
                let title = rawTitle.isEmpty ? (content.isEmpty ? "" : String(content.prefix(48))) : rawTitle
                guard !title.isEmpty else { continue }
                notes.append(
                    ProductivityNote(
                        id: document.documentID,
                        title: title,
                        updatedAt: Self.resolveDate(candidates: [data["updatedAt"], data["createdAt"]])
                    )
                )
            }
        }

        dueToday.sort { ($0.dueAt ?? .distantFuture) < ($1.dueAt ?? .distantFuture) }
        upcoming.sort { ($0.dueAt ?? .distantFuture) < ($1.dueAt ?? .distantFuture) }
        tasks.sort {
            let lhsDue = $0.dueAt ?? .distantFuture
            let rhsDue = $1.dueAt ?? .distantFuture
            if lhsDue != rhsDue { return lhsDue < rhsDue }
            return $0.title.localizedCaseInsensitiveCompare($1.title) == .orderedAscending
        }
        notes.sort { ($0.updatedAt ?? .distantPast) > ($1.updatedAt ?? .distantPast) }

        return HomeProductivitySnapshot(
            dueTodayReminders: Array(dueToday.prefix(5)),
            upcomingReminders: Array(upcoming.prefix(5)),
            openTasks: Array(tasks.prefix(6)),
            recentNotes: Array(notes.prefix(6))
        )
    }

    private static func resolveDate(candidates: [Any?]) -> Date? {
        for candidate in candidates {
            switch candidate {
            case let timestamp as Timestamp:
                return timestamp.dateValue()
            case let date as Date:
                return date
            case let seconds as TimeInterval:
                return Date(timeIntervalSince1970: seconds > 10_000_000_000 ? seconds / 1000 : seconds)
            case let number as NSNumber:
                let value = number.doubleValue
                return Date(timeIntervalSince1970: value > 10_000_000_000 ? value / 1000 : value)
            default:
                continue
            }
        }
        return nil
    }

    private func loadRuntimeSignals() async -> HomeRuntimeSignals {
        guard let uid = Auth.auth().currentUser?.uid else {
            return HomeRuntimeSignals(contentSignal: buildContentSignal())
        }
        var signals = HomeRuntimeSignals(contentSignal: buildContentSignal())

        if let usageData = try? await firestore.collection("users")
            .document(uid)
            .collection("aiUsage")
            .order(by: "createdAt", descending: true)
            .limit(to: 1)
            .getDocuments()
            .documents
            .first?
            .data() {
            let warningLevel = (usageData["warningLevel"] as? String)?.lowercased() ?? ""
            if warningLevel == "warning" || warningLevel == "critical" {
                signals.aiUsageWarning = "Usage level: \(warningLevel.uppercased())."
            }
            let remaining = usageData["remainingForKind"] as? Int ?? -1
            let limit = usageData["limitForKind"] as? Int ?? -1
            if limit > 0 && remaining >= 0 {
                let usedRatio = Double(limit - remaining) / Double(limit)
                signals.creatorLimitZone = usedRatio >= 0.8
            }
        }

        if let runData = try? await firestore.collection("users")
            .document(uid)
            .collection("agentRuns")
            .order(by: "createdAt", descending: true)
            .limit(to: 1)
            .getDocuments()
            .documents
            .first?
            .data() {
            let status = (runData["status"] as? String ?? "").lowercased()
            signals.agentRunning = status == "running" || status == "processing"
            signals.workflowWaiting = status == "queued" || status == "waiting"
        }

        if let userData = try? await firestore.collection("users").document(uid).getDocument().data(),
           (userData["role"] as? String)?.lowercased() == "owner",
           let orderData = try? await firestore.collection("orders")
            .order(by: "timestamp", descending: true)
            .limit(to: 1)
            .getDocuments()
            .documents
            .first?
            .data() {
            let paymentStatus = orderData["paymentStatus"] as? String ?? ""
            let fulfillmentStatus = orderData["fulfillmentStatus"] as? String ?? ""
            if paymentStatus.lowercased() == "pending" {
                signals.commerceSignal = "Open payment requires review."
            } else if !fulfillmentStatus.isEmpty {
                signals.commerceSignal = "Shipping update: \(fulfillmentStatus)"
            } else {
                signals.commerceSignal = "New order activity available."
            }
        }

        if let runtimeData = try? await firestore.collection("system").document("runtimeConfig").getDocument().data() {
            let lockdown = runtimeData["lockdown"] as? Bool ?? false
            let uploadsEnabled = runtimeData["uploadsEnabled"] as? Bool ?? true
            let userWritesEnabled = runtimeData["userWritesEnabled"] as? Bool ?? true
            let registrationsEnabled = runtimeData["registrationsEnabled"] as? Bool ?? true
            let pausedCount = [uploadsEnabled, userWritesEnabled, registrationsEnabled].filter { !$0 }.count
            signals.newDataAvailable = !lockdown && pausedCount == 0
            signals.syncPaused = pausedCount > 0
            if pausedCount > 0 {
                signals.recoverableError = "System in reduced mode."
            }
        }
        signals.contentSignal = buildContentSignal()
        return signals
    }

    private func buildContentSignal() -> String? {
        if let track = featuredTrack {
            return String(
                format: AppLocalized.text("home.content_signal.new_drop", fallback: "New drop active: %@"),
                track.trackName
            )
        }
        if let video = featuredVideo {
            return String(
                format: AppLocalized.text("home.content_signal.video_activity", fallback: "Video activity: %@"),
                video.title
            )
        }
        return nil
    }

    private func loadLatestTrack() async -> Track? {
        let trackGroups = await withTaskGroup(of: [Track].self) { group in
            for artist in featuredArtists {
                group.addTask {
                    (try? await self.musicService.fetchTracks(for: artist)) ?? []
                }
            }

            var collectedTracks: [[Track]] = []
            for await tracks in group {
                collectedTracks.append(tracks)
            }
            return collectedTracks
        }

        let tracks = trackGroups.flatMap { $0 }
        guard !tracks.isEmpty else { return nil }

        return tracks.sorted(by: compareTracksForHomePriority).first
    }

    private func compareTracksForHomePriority(_ lhs: Track, _ rhs: Track) -> Bool {
        let lhsHasPreview = !(lhs.previewUrl ?? "").isEmpty
        let rhsHasPreview = !(rhs.previewUrl ?? "").isEmpty
        if lhsHasPreview != rhsHasPreview {
            return lhsHasPreview && !rhsHasPreview
        }

        let lhsHasFallbackTarget = trackHasHomeFallbackTarget(lhs)
        let rhsHasFallbackTarget = trackHasHomeFallbackTarget(rhs)
        if lhsHasFallbackTarget != rhsHasFallbackTarget {
            return lhsHasFallbackTarget && !rhsHasFallbackTarget
        }

        let lhsDate = parsedTrackReleaseDate(lhs.releaseDate)
        let rhsDate = parsedTrackReleaseDate(rhs.releaseDate)

        if lhsDate != rhsDate {
            return (lhsDate ?? .distantPast) > (rhsDate ?? .distantPast)
        }

        return lhs.trackName.localizedCaseInsensitiveCompare(rhs.trackName) == .orderedAscending
    }

    private func trackHasHomeFallbackTarget(_ track: Track) -> Bool {
        !(track.spotifyTrackID ?? "").isEmpty ||
        !(track.spotifyArtistID ?? "").isEmpty ||
        !(track.externalURL ?? "").isEmpty
    }

    // Performance (03.12., Time Profiler): formatters were created anew on every sort comparison.
    // Built once now; parsing rules and order are unchanged.
    private static let isoFractionalFormatter: ISO8601DateFormatter = {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return formatter
    }()
    private static let isoFormatter = ISO8601DateFormatter()
    private static let releaseDateFormatters: [DateFormatter] = ["yyyy-MM-dd", "yyyy-MM", "yyyy"].map { format in
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = TimeZone(secondsFromGMT: 0)
        formatter.dateFormat = format
        return formatter
    }

    private func parsedTrackReleaseDate(_ value: String?) -> Date? {
        guard let rawValue = value?.trimmingCharacters(in: .whitespacesAndNewlines), !rawValue.isEmpty else {
            return nil
        }
        if let date = Self.isoFractionalFormatter.date(from: rawValue) { return date }
        if let date = Self.isoFormatter.date(from: rawValue) { return date }
        for formatter in Self.releaseDateFormatters {
            if let date = formatter.date(from: rawValue) { return date }
        }
        return nil
    }

    private func loadLatestVideo() async -> FeaturedHomeVideo? {
        do {
            let featuredSnapshot = try await firestore.collection("videographyHub")
                .whereField("isPublic", isEqualTo: true)
                .whereField("isHomeFeatured", isEqualTo: true)
                .limit(to: 1)
                .getDocuments()

            if let featuredDocument = featuredSnapshot.documents.first,
               let video = mapFeaturedVideo(from: featuredDocument) {
                return video
            }

            let snapshot = try await firestore.collection("videographyHub")
                .whereField("isPublic", isEqualTo: true)
                .limit(to: 12)
                .getDocuments()

            return snapshot.documents
                .sorted { documentDate($0) > documentDate($1) }
                .compactMap(mapFeaturedVideo)
                .first
        } catch {
            return nil
        }
    }

    private func mapFeaturedVideo(from document: QueryDocumentSnapshot) -> FeaturedHomeVideo? {
        guard let title = document.data()["title"] as? String,
              !title.isEmpty else {
            return nil
        }

        let video = FeaturedHomeVideo(
            id: document.documentID,
            title: title,
            projectName: document.data()["projectName"] as? String ?? "Skydown Visual",
            notes: document.data()["notes"] as? String ?? "",
            downloadURL: document.data()["downloadURL"] as? String ?? "",
            externalURL: document.data()["externalURL"] as? String ?? "",
            embedURL: document.data()["embedURL"] as? String ?? "",
            sourceProvider: document.data()["sourceProvider"] as? String ?? ExternalMediaProvider.firebaseStorage.rawValue
        )
        return video.isYouTubeSource ? video : nil
    }

    private func documentDate(_ document: QueryDocumentSnapshot) -> Date {
        let data = document.data()
        if let timestamp = data["createdAt"] as? Timestamp {
            return timestamp.dateValue()
        }
        if let date = data["createdAt"] as? Date {
            return date
        }
        return .distantPast
    }
}

private enum HomeRefreshResult {
    case track(Track?)
    case video(FeaturedHomeVideo?)
    case signals(HomeRuntimeSignals)
    case productivity(HomeProductivitySnapshot)
}

private struct HomeRuntimeSignals {
    var aiUsageWarning: String? = nil
    var creatorLimitZone: Bool = false
    var agentRunning: Bool = false
    var workflowWaiting: Bool = false
    var commerceSignal: String? = nil
    var syncPaused: Bool = false
    var recoverableError: String? = nil
    var newDataAvailable: Bool = false
    var contentSignal: String? = nil
}

private struct HomeProductivitySnapshot {
    var dueTodayReminders: [HomeViewModel.ProductivityReminder] = []
    var upcomingReminders: [HomeViewModel.ProductivityReminder] = []
    var openTasks: [HomeViewModel.ProductivityTask] = []
    var recentNotes: [HomeViewModel.ProductivityNote] = []
}
