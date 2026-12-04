import Foundation
import Combine
import Network
import UIKit
import FirebaseAuth
import FirebaseFunctions
import FirebaseMessaging

@MainActor
final class AppServices: ObservableObject {
    let authService: AuthServicing
    let aiChatService: AIChatServicing
    let agentChatService: AgentChatServicing
    let featureFlags: FeatureFlagsService
    let merchandiseService: MerchandiseServicing
    let orderService: OrderServicing
    let musicService: MusicServicing
    let musicPreviewSession: MusicPreviewSession
    let mediaForegroundLifecycle: MediaForegroundLifecycle
    let youTubePlaybackSession: YouTubePlaybackSession
    let directChatWorkspace: DirectChatWorkspace
    let hostedCheckoutRedirectStore: HostedCheckoutRedirectStore
    let aiSubscriptionStore: NativeAISubscriptionStore
    let networkStatusMonitor: NetworkStatusMonitor
    let notificationPermissionStore: NotificationPermissionStore
    let pushTokenSyncService: PushTokenSyncServicing

    let authManager: AuthManager
    let cartViewModel: CartViewModel

    init(
        authService: AuthServicing = FirebaseAuthService(),
        aiChatService: AIChatServicing = FirebaseFunctionsAIChatService(),
        agentChatService: AgentChatServicing = FirebaseFunctionsAgentService(),
        merchandiseService: MerchandiseServicing? = nil,
        orderService: OrderServicing = FirebaseOrderService(),
        musicService: MusicServicing = SpotifyMusicService()
    ) {
        let launchArguments = ProcessInfo.processInfo.arguments
        let resolvedAuthService: AuthServicing = {
            if UITestRuntime.usesIsolatedAuthService {
                return UITestAuthService.shared
            }
            return authService
        }()
        let resolvedMerchandiseService = merchandiseService ?? {
            if launchArguments.contains("-ui_test_merch_flow") {
                return UITestMerchandiseService()
            }
            return FirebaseMerchandiseService()
        }()

        self.authService = resolvedAuthService
        self.aiChatService = aiChatService
        self.agentChatService = agentChatService
        self.featureFlags = FeatureFlagsService()
        self.merchandiseService = resolvedMerchandiseService
        self.orderService = orderService
        self.musicService = musicService
        let musicPreview = MusicPreviewSession()
        self.musicPreviewSession = musicPreview
        self.mediaForegroundLifecycle = .application { active in
            SkydownMediaPlaybackCoordinator.shared.setForeground(active)
            musicPreview.setAppActive(active)
        }
        self.youTubePlaybackSession = YouTubePlaybackSession()
        self.directChatWorkspace = DirectChatWorkspace { uid in
            DirectChatStore(service: FirebaseDirectChatService(uid: uid),
                liveService: FirebaseDirectChatLiveService(uid: uid))
        }
        self.hostedCheckoutRedirectStore = HostedCheckoutRedirectStore()
        self.networkStatusMonitor = NetworkStatusMonitor.shared
        self.notificationPermissionStore = NotificationPermissionStore.shared
        self.pushTokenSyncService = PushTokenSyncService.shared

        let authManager = AuthManager(authService: resolvedAuthService)
        self.authManager = authManager
        self.musicPreviewSession.bindAccounts(authManager.$userSession.map { $0?.id }.eraseToAnyPublisher())
        self.aiSubscriptionStore = NativeAISubscriptionStore(
            onSubscriptionSynced: { [weak authManager] in
                guard let authManager else { return }
                _ = await authManager.refreshCurrentUser()
            }
        )
        self.cartViewModel = CartViewModel(
            authManager: authManager,
            orderService: orderService
        )
        self.directChatWorkspace.bindAccounts(authManager.sessionIdentityChanges)
        self.youTubePlaybackSession.bindAccounts(authManager.sessionIdentityChanges)
    }
}

@MainActor
final class NetworkStatusMonitor: ObservableObject {
    static let shared = NetworkStatusMonitor()

    @Published private(set) var isOnline = true

    private let monitor: NWPathMonitor
    private let monitorQueue = DispatchQueue(label: "com.skydown.network-monitor")

    init(monitor: NWPathMonitor = NWPathMonitor()) {
        self.monitor = monitor
        monitor.pathUpdateHandler = { [weak self] path in
            Task { @MainActor in
                self?.isOnline = path.status == .satisfied
            }
        }
        monitor.start(queue: monitorQueue)
    }

    deinit {
        monitor.cancel()
    }
}

protocol PushTokenSyncServicing {
    func cacheAPNSToken(_ tokenData: Data)
    func syncIfPossible(userID: String?) async
}

final class PushTokenSyncService: NSObject, PushTokenSyncServicing, MessagingDelegate {
    static let shared = PushTokenSyncService()

    private let functions: Functions
    private let defaults: UserDefaults
    private let tokenDefaultsKey = "skydown.push.fcm.token"
    // Persisted so a cold start does not re-send an unchanged token; refreshed weekly to keep updatedAt fresh.
    private let syncedFingerprintKey = "skydown.push.synced.fingerprint"
    private let syncedAtKey = "skydown.push.synced.at"
    private static let resyncInterval: TimeInterval = 7 * 24 * 60 * 60
    private var didConfigureMessaging = false

    init(
        functions: Functions = Functions.functions(region: "us-central1"),
        defaults: UserDefaults = .standard
    ) {
        self.functions = functions
        self.defaults = defaults
        super.init()
    }

    func cacheAPNSToken(_ tokenData: Data) {
        configureMessagingIfNeeded()
        Messaging.messaging().apnsToken = tokenData
        Messaging.messaging().token { [weak self] token, error in
            guard error == nil else { return }
            self?.cacheFCMToken(token)
        }
    }

    func messaging(_ messaging: Messaging, didReceiveRegistrationToken fcmToken: String?) {
        cacheFCMToken(fcmToken)
    }

    private func configureMessagingIfNeeded() {
        guard !didConfigureMessaging else { return }
        didConfigureMessaging = true
        Messaging.messaging().delegate = self
    }

    private func cacheFCMToken(_ token: String?) {
        let normalizedToken = token?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        guard !normalizedToken.isEmpty else { return }
        defaults.set(normalizedToken, forKey: tokenDefaultsKey)
        Task { @MainActor in await AppNotificationCoordinator.shared.syncDevice() }
        let uid = Auth.auth().currentUser?.uid.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        guard !uid.isEmpty else { return }
        Task {
            await self.syncIfPossible(userID: uid)
        }
    }

    func syncIfPossible(userID: String?) async {
        let uid = userID?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        guard !uid.isEmpty else { return }
        let token = defaults.string(forKey: tokenDefaultsKey)?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        guard !token.isEmpty else { return }
        let appVersion = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? ""
        let fingerprint = "\(uid)|\(token)|\(appVersion)"
        let syncedAt = Date(timeIntervalSince1970: defaults.double(forKey: syncedAtKey))
        if fingerprint == defaults.string(forKey: syncedFingerprintKey),
           Date().timeIntervalSince(syncedAt) < Self.resyncInterval { return }
        do {
            _ = try await functions.invokeCallable("upsertPushToken", payload: [
                "uid": uid,
                "token": token,
                "platform": "ios",
                "appVersion": appVersion
            ])
            defaults.set(fingerprint, forKey: syncedFingerprintKey)
            defaults.set(Date().timeIntervalSince1970, forKey: syncedAtKey)
        } catch {
            // Keep silent; next session refresh retries.
        }
    }
}

enum AppLanguageSupport {
    static let supportedLanguageCodes = ["de", "en", "es", "fr", "it", "pt", "nl", "pl", "tr", "ja"]

    static var supportedLanguagesSummary: String {
        AppLocalized.text(
            "settings.supported_languages_summary",
            fallback: "10 languages: DE, EN, ES, FR, IT, PT, NL, PL, TR, JA"
        )
    }

    static func currentSystemLanguageDisplayName(locale: Locale = .current) -> String {
        let code = normalizedLanguageCode()
        let resolvedLocale = Locale(identifier: code)
        let displayName = locale.localizedString(forLanguageCode: code)
            ?? resolvedLocale.localizedString(forLanguageCode: code)
            ?? code.uppercased()
        return displayName.prefix(1).uppercased() + displayName.dropFirst()
    }

    static func normalizedLanguageCode() -> String {
        guard let rawIdentifier = Locale.preferredLanguages.first, !rawIdentifier.isEmpty else {
            return "de"
        }
        let code = Locale(identifier: rawIdentifier).language.languageCode?.identifier
            ?? rawIdentifier.components(separatedBy: "-").first
            ?? "de"
        let normalizedCode = code.lowercased()
        if supportedLanguageCodes.contains(normalizedCode) {
            return normalizedCode
        }
        return "en"
    }
}
