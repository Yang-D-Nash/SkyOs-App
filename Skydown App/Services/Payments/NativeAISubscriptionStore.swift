import Combine
import CryptoKit
import FirebaseAuth
import StoreKit
import UIKit


@MainActor
final class NativeAISubscriptionStore: ObservableObject {
    @Published private(set) var products: [NativeAISubscriptionProduct] = []
    @Published private(set) var isLoadingProducts = false
    @Published private(set) var isSyncing = false
    @Published private(set) var activePurchasePlan: UserQuotaPlan?
    @Published private(set) var lastErrorMessage: String?
    @Published private(set) var selectedPeriod: MembershipBillingPeriod = .monthly
    @Published private(set) var recoveryState = MembershipRecoveryState()
    private var hasSelectedPeriod = false

    private let paymentSettingsStore: PaymentMethodSettingsStore
    private let syncService: AISubscriptionSyncServicing
    private let admission: MembershipPurchaseAdmissionServing
    private let onSubscriptionSynced: (@Sendable () async -> Void)?
    private var settingsCancellable: AnyCancellable?
    private var transactionUpdatesTask: Task<Void, Never>?
    private var currentConfig: NativeAISubscriptionConfig
    private var loadedProductCatalog: [String: Product] = [:]
    private var actionGate = MembershipOperationGate()
    private var configRevision = 0
    private var productRevision = 0
    private var authListener: AuthStateDidChangeListenerHandle?
    private var observedUID: String?
    private var accountRevision = 0
    private let syncWindow = MembershipSyncWindow<AISubscriptionSyncResult>()
    private var syncActivity: UUID?
    private var lastRecoveryResult: AISubscriptionSyncResult?
    private var recoveryContext: MembershipRecoveryContext? {
        currentUserID.map { .init(accountID: $0, revision: "\(accountRevision)|\(configRevision)") }
    }
    private lazy var recoveryService = NativeMembershipRecoveryService(admission: admission, current: { [weak self] in self?.recoveryContext }, read: { [weak self] in
        guard let self, let uid = self.currentUserID else { throw AISubscriptionSyncError.missingCurrentUser }
        let origin = self.operationContext
        return try await NativeAISubscriptionReceipts.collect(config: self.currentConfig, uid: uid,
            isCurrent: { MembershipFlowPolicy.sameContext(origin, self.operationContext) })
    }, send: { [weak self] proofs, uid in
        guard let self, MembershipFlowPolicy.sameContext(uid, self.currentUserID ?? "") else { throw CancellationError() }
        let result = try await self.syncSignedTransactions(proofs, forceEmptySync: false)
        self.lastRecoveryResult = result; return result
    })
    private lazy var recovery: MembershipRecoveryStore = {
        let store = MembershipRecoveryStore(service: recoveryService, current: { [weak self] in self?.recoveryContext },
            binding: { try NativeAISubscriptionReceipts.accountToken($0).uuidString }, configured: { [weak self] in self?.currentConfig.productIDs ?? [] }, provider: "app_store")
        store.onChange = { [weak self] in self?.recoveryState = $0 }; return store
    }()

    init(
        paymentSettingsStore: PaymentMethodSettingsStore? = nil,
        syncService: AISubscriptionSyncServicing = FirebaseAISubscriptionSyncService(),
        admission: MembershipPurchaseAdmissionServing = FirebaseMembershipPurchaseAdmission(),
        onSubscriptionSynced: (@Sendable () async -> Void)? = nil
    ) {
        self.paymentSettingsStore = paymentSettingsStore ?? .shared
        self.syncService = syncService
        self.admission = admission
        self.onSubscriptionSynced = onSubscriptionSynced
        self.currentConfig = NativeAISubscriptionConfig(settings: self.paymentSettingsStore.settings)
        self.selectedPeriod = currentConfig.defaultAnnual ? .yearly : .monthly
        self.observedUID = Auth.auth().currentUser?.uid
        authListener = Auth.auth().addStateDidChangeListener { [weak self] _, user in
            Task { @MainActor in
                guard let self, !MembershipFlowPolicy.sameContext(self.observedUID ?? "", user?.uid ?? "") else { return }
                self.observedUID = user?.uid; self.accountRevision += 1; self.resetAccountContext()
                await self.resumeOpenPurchases()
            }
        }
        observePaymentSettings()
        startTransactionUpdatesListenerIfNeeded()
        Task { [weak self] in await self?.resumeOpenPurchases() }
    }

    deinit {
        settingsCancellable?.cancel()
        transactionUpdatesTask?.cancel()
        if let authListener { Auth.auth().removeStateDidChangeListener(authListener) }
    }

    var isStorefrontReady: Bool {
        currentConfig.isStoreKitReady
    }

    func product(for plan: UserQuotaPlan) -> NativeAISubscriptionProduct? {
        products.first(where: { $0.plan == plan && $0.period == selectedPeriod })
    }
    func selectPeriod(_ period: MembershipBillingPeriod) {
        guard !isSyncing, !isLoadingProducts, activePurchasePlan == nil else { return }
        hasSelectedPeriod = true; selectedPeriod = period
    }
    func reloadProducts() async {
        guard !isSyncing, !isLoadingProducts, activePurchasePlan == nil else { return }
        await refreshProductsIfNeeded(force: true)
    }

    func prepareStorefront(for user: User?) async {
        let origin = operationContext
        await refreshProductsIfNeeded(force: false)

        guard !Task.isCancelled, origin == operationContext, currentUserID != nil, user?.id == currentUserID, currentConfig.hasProductMapping else {
            return
        }

        await resumeOpenPurchases()
    }

    func resumeOpenPurchases(manual: Bool = false, foreground: Bool = false) async {
        guard currentUserID != nil, activePurchasePlan == nil else { return }
        guard currentConfig.hasProductMapping else { recoveryState = .init(phase: .review); return }
        await recovery.resume(manual ? .manual : foreground ? .foreground : .automatic)
    }

    func purchase(plan: UserQuotaPlan, accountRole: String?) async throws -> NativeAISubscriptionPurchaseOutcome {
        guard currentUserID != nil else { throw AISubscriptionSyncError.missingCurrentUser }
        guard MembershipFlowPolicy.mayPurchase(role: accountRole) else { throw AISubscriptionSyncError.managedAccount }
        guard !isSyncing, let ticket = actionGate.begin(context: operationContext, id: UUID().uuidString) else { throw AISubscriptionSyncError.operationBusy }
        guard let recoveryTicket = recovery.beginPurchase() else { _ = actionGate.end(ticket); throw AISubscriptionSyncError.accountReview }
        activePurchasePlan = plan
        defer {
            if actionGate.end(ticket) { activePurchasePlan = nil }
            recovery.endPurchase(recoveryTicket)
            Task { [weak self] in await self?.resumeOpenPurchases() }
        }
        await refreshProductsIfNeeded(force: false)
        try requireCurrent(ticket)

        let chosenPeriod = selectedPeriod
        guard currentConfig.isStoreKitReady, let id = currentConfig.productID(plan: plan, period: chosenPeriod), let product = loadedProductCatalog[id] else {
            throw AISubscriptionSyncError.productNotConfigured
        }

        guard let currentUserID = currentUserID else {
            throw AISubscriptionSyncError.missingCurrentUser
        }

        let appAccountToken = try Self.deterministicAppAccountToken(for: currentUserID)
        guard try await collectCurrentEntitlementJWS().isEmpty else { throw AISubscriptionSyncError.accountReview }
        try requireCurrent(ticket)
        let intent = MembershipPurchaseIntent(accountID: currentUserID, requestID: UUID().uuidString, provider: "app_store", plan: plan.rawValue,
            period: chosenPeriod.rawValue, productID: product.id)
        try await admission.reserve(intent)
        try requireCurrent(ticket)
        let result = try await product.purchase(options: [.appAccountToken(appAccountToken)])
        try requireCurrent(ticket)
        switch result {
        case .success(let verificationResult):
            guard case .verified(let transaction) = verificationResult,
                  transaction.productID == product.id, transaction.appAccountToken == appAccountToken else {
                throw AISubscriptionSyncError.missingSignedTransaction
            }

            let jwsRepresentation = verificationResult.jwsRepresentation.trimmedNonEmpty
            guard let jwsRepresentation else {
                throw AISubscriptionSyncError.missingSignedTransaction
            }

            let synced = try await syncSignedTransactions([jwsRepresentation], forceEmptySync: false)
            try requireCurrent(ticket)
            recovery.recordVerified(recoveryTicket, proofs: [jwsRepresentation], result: .init(status: synced.status, provider: synced.provider, plan: synced.plan?.rawValue))
            if MembershipFlowPolicy.mayFinishReceipt(status: synced.status) { await transaction.finish() }
            try requireCurrent(ticket)
            if MembershipFlowPolicy.isActive(synced.status), let actualPlan = synced.plan, [.creator, .studio].contains(actualPlan) { return .success(plan: actualPlan) }
            return .received(status: synced.status, plan: synced.plan)
        case .pending:
            return .pending
        case .userCancelled:
            try await admission.cancel(intent)
            try requireCurrent(ticket)
            return .cancelled
        @unknown default:
            throw AISubscriptionSyncError.invalidResponse
        }
    }

    @discardableResult func restorePurchases(forceEmptySync: Bool = false) async throws -> AISubscriptionSyncResult? {
        guard currentConfig.hasProductMapping else { throw AISubscriptionSyncError.productNotConfigured }
        guard currentUserID != nil else { throw AISubscriptionSyncError.missingCurrentUser }
        guard !isSyncing, let ticket = actionGate.begin(context: operationContext, id: UUID().uuidString) else { throw AISubscriptionSyncError.operationBusy }
        guard let restoreTicket = recovery.beginRestore() else { actionGate.end(ticket); throw AISubscriptionSyncError.operationBusy }
        var restored = false
        isSyncing = true
        defer { if !restored { recovery.endPurchase(restoreTicket) }; if actionGate.end(ticket) { isSyncing = false } }
        try await AppStore.sync()
        try requireCurrent(ticket)
        recovery.endPurchase(restoreTicket); restored = true
        lastRecoveryResult = nil
        await recovery.resume(.manual)
        try requireCurrent(ticket)
        switch recoveryState.phase {
        case .retry, .review: throw AISubscriptionSyncError.accountReview
        case .pending, .unresolved: return .init(status: recoveryState.phase.rawValue, plan: nil, provider: "app_store", currentPeriodEndEpochSeconds: nil)
        case .none where forceEmptySync:
            let result = try await syncSignedTransactions([], forceEmptySync: true)
            try requireCurrent(ticket); return result
        default: return lastRecoveryResult
        }
    }

    func manageSubscriptions() async throws {
        guard let scene = currentWindowScene else {
            throw AISubscriptionSyncError.missingWindowScene
        }

        try await AppStore.showManageSubscriptions(in: scene)
    }

    private func observePaymentSettings() {
        settingsCancellable = paymentSettingsStore.$settings
            .sink { [weak self] settings in
                guard let self else { return }
                Task { @MainActor in
                    await self.handleSettingsUpdate(settings)
                }
            }
    }

    private func handleSettingsUpdate(_ settings: PaymentMethodSettings) async {
        let updatedConfig = NativeAISubscriptionConfig(settings: settings)
        guard updatedConfig != currentConfig else {
            return
        }

        currentConfig = updatedConfig
        if !hasSelectedPeriod { selectedPeriod = updatedConfig.defaultAnnual ? .yearly : .monthly }
        configRevision += 1; resetAccountContext()

        if !updatedConfig.isStoreKitReady {
            if !updatedConfig.hasProductMapping { stopTransactionUpdatesListener() }
            loadedProductCatalog = [:]
            products = []
            lastErrorMessage = nil
            startTransactionUpdatesListenerIfNeeded(); await resumeOpenPurchases(); return
        }

        startTransactionUpdatesListenerIfNeeded()
        await refreshProductsIfNeeded(force: true)
        await resumeOpenPurchases()
    }

    private func refreshProductsIfNeeded(force: Bool) async {
        guard currentConfig.isStoreKitReady else {
            loadedProductCatalog = [:]
            products = []
            return
        }

        guard force || Set(loadedProductCatalog.keys) != currentConfig.productIDs else {
            return
        }

        productRevision += 1; let revision = productRevision; let config = currentConfig
        isLoadingProducts = true
        defer { if revision == productRevision { isLoadingProducts = false } }

        do {
            let productIDs = Array(config.productIDs)
            let loadedProducts = try await Product.products(for: productIDs)
            guard !Task.isCancelled, revision == productRevision, config == currentConfig else { return }
            let available = loadedProducts.filter { config.matches($0) }
            guard MembershipCatalogPolicy.safeGroups(available.map { $0.subscription?.subscriptionGroupID ?? "" }) else {
                loadedProductCatalog = [:]; products = []; lastErrorMessage = "Storeangebote fehlen oder liegen nicht in einer gemeinsamen Abo-Gruppe. Konfiguration prüfen; kein Kauf gestartet."; return
            }
            let catalog = Dictionary(uniqueKeysWithValues: available.map { ($0.id, $0) })

            loadedProductCatalog = catalog
            products = currentConfig.displayProducts(from: catalog)
            lastErrorMessage = nil
        } catch {
            guard !Task.isCancelled, revision == productRevision, config == currentConfig else { return }
            loadedProductCatalog = [:]
            products = []
            lastErrorMessage = "StoreKit-Produkte konnten nicht geladen werden: \(error.localizedDescription)"
        }
    }

    private func startTransactionUpdatesListenerIfNeeded() {
        guard currentConfig.hasProductMapping, transactionUpdatesTask == nil else {
            return
        }

        transactionUpdatesTask = Task(priority: .background) { [weak self] in
            guard let self else { return }

            for await result in Transaction.updates {
                await self.handleTransactionUpdate(result)
            }
        }
    }

    private func stopTransactionUpdatesListener() {
        transactionUpdatesTask?.cancel()
        transactionUpdatesTask = nil
    }

    private func handleTransactionUpdate(_ result: VerificationResult<Transaction>) async {
        guard currentConfig.hasProductMapping, currentUserID != nil else {
            return
        }

        let origin = operationContext
        switch result {
        case .verified(let transaction):
            guard currentConfig.plan(for: transaction.productID) != nil,
                  let uid = currentUserID, transaction.appAccountToken == (try? Self.deterministicAppAccountToken(for: uid)),
                  let jwsRepresentation = result.jwsRepresentation.trimmedNonEmpty else {
                return
            }

            _ = jwsRepresentation
            guard origin == operationContext else { return }
            await recovery.resume(.event)
        case .unverified:
            lastErrorMessage = "Eine StoreKit-Transaktion konnte nicht verifiziert werden."
        }
    }

    private func syncSignedTransactions(
        _ signedTransactions: [String],
        forceEmptySync: Bool
    ) async throws -> AISubscriptionSyncResult {
        guard currentConfig.hasProductMapping else {
            throw AISubscriptionSyncError.productNotConfigured
        }

        guard let currentUserID = currentUserID else {
            throw AISubscriptionSyncError.missingCurrentUser
        }

        if signedTransactions.isEmpty && !forceEmptySync {
            throw AISubscriptionSyncError.missingSignedTransaction
        }

        let signature = ([currentUserID] + signedTransactions.sorted()).joined(separator: "|")
        let origin = operationContext
        let ownsWindow = !syncWindow.isRunning; let activity = UUID()
        if ownsWindow { isSyncing = true; syncActivity = activity }
        defer { if ownsWindow, syncActivity == activity { syncActivity = nil; isSyncing = false } }
        let result = try await syncWindow.run(context: origin, signature: signature, current: { self.operationContext },
            send: { try await self.syncService.syncIOSSubscription(signedTransactions: signedTransactions) })
        guard !Task.isCancelled, origin == operationContext else { throw CancellationError() }
        lastErrorMessage = nil
        if ownsWindow, let onSubscriptionSynced {
            await onSubscriptionSynced()
        }
        guard !Task.isCancelled, origin == operationContext else { throw CancellationError() }
        return result
    }

    private func collectCurrentEntitlementJWS() async throws -> [String] {
        let origin = operationContext
        guard let uid = currentUserID else { throw AISubscriptionSyncError.missingCurrentUser }
        return try await NativeAISubscriptionReceipts.collect(config: currentConfig, uid: uid,
            isCurrent: { MembershipFlowPolicy.sameContext(origin, self.operationContext) }).receipts.map(\.proof)
    }

    private var currentUserID: String? {
        Auth.auth().currentUser?.uid.trimmedNonEmpty
    }
    private var operationContext: String {
        guard let uid = currentUserID else { return "" }
        return "\(uid)|\(accountRevision)|\(configRevision)"
    }
    private func requireCurrent(_ ticket: MembershipOperationGate.Ticket) throws {
        guard !Task.isCancelled, actionGate.accepts(ticket, context: operationContext) else { throw CancellationError() }
    }
    private func resetAccountContext() {
        actionGate.invalidate(); productRevision += 1; activePurchasePlan = nil
        syncWindow.invalidate(); syncActivity = nil
        isSyncing = false; isLoadingProducts = false; lastErrorMessage = nil
        lastRecoveryResult = nil; recovery.invalidate(); recoveryService.invalidate()
    }

    private var currentWindowScene: UIWindowScene? {
        UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .sorted { left, right in
                Self.sceneRank(for: left.activationState) < Self.sceneRank(for: right.activationState)
            }
            .first
    }

    private static func sceneRank(for state: UIScene.ActivationState) -> Int {
        switch state {
        case .foregroundActive: return 0
        case .foregroundInactive: return 1
        case .background: return 2
        case .unattached: return 3
        @unknown default: return 4
        }
    }

    private static func deterministicAppAccountToken(for userID: String) throws -> UUID {
        try NativeAISubscriptionReceipts.accountToken(userID)
    }
}


private extension String {
    var trimmed: String {
        trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var trimmedNonEmpty: String? {
        let value = trimmed
        return value.isEmpty ? nil : value
    }
}
