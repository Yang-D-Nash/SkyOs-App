import Foundation
import FirebaseRemoteConfig

enum AIAccessMode: String {
    case off = "off"
    case adminOnly = "admin_only"
    case signedIn = "signed_in"
}

@MainActor
final class FeatureFlagsService: ObservableObject {
    private enum Keys {
        static let aiEnabled = "ai_enabled"
        static let aiAccessMode = "ai_access_mode"
    }

    @Published private(set) var isAIEnabled = true
    @Published private(set) var aiAccessMode: AIAccessMode = .signedIn
    @Published private(set) var requiresAppUpdate = false

    private let remoteConfig: RemoteConfig

    init(remoteConfig: RemoteConfig = .remoteConfig()) {
        self.remoteConfig = remoteConfig

        let settings = RemoteConfigSettings()
        settings.minimumFetchInterval = 3600
        remoteConfig.configSettings = settings
        remoteConfig.setDefaults([
            Keys.aiEnabled: true as NSObject,
            Keys.aiAccessMode: AIAccessMode.signedIn.rawValue as NSObject
        ])
        #if DEBUG
        if let fixture = ProcessInfo.processInfo.environment["SKYDOWN_UI_TEST_UPDATE_BUILDS"] {
            let builds = fixture.split(separator: ":", omittingEmptySubsequences: false)
            if builds.count == 2 {
                requiresAppUpdate = AppUpdatePolicy.requiresUpdate(
                    installed: Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? "",
                    minimum: String(builds[0]), storeAvailable: String(builds[1]))
            }
            return
        }
        #endif
        if usesWelcomeTestFixture { return }
        applyRemoteConfig()

        Task {
            await refresh()
        }
    }

    func refresh() async {
        #if DEBUG
        guard ProcessInfo.processInfo.environment["SKYDOWN_UI_TEST_UPDATE_BUILDS"] == nil else { return }
        #endif
        guard !usesWelcomeTestFixture else { return }
        do {
            _ = try await remoteConfig.fetchAndActivate()
        } catch {
            skydownDebugLog("Remote Config konnte nicht aktualisiert werden: \(error.localizedDescription)")
        }

        applyRemoteConfig()
    }

    private var usesWelcomeTestFixture: Bool {
        UITestRuntime.usesIsolatedAuthService && ProcessInfo.processInfo.arguments.contains("-ui_test_ai_welcome")
    }

    func allowsAIAccess(for user: User?) -> Bool {
        guard isAIEnabled else { return false }

        guard let user else { return false }

        guard user.hasAIDataSharingConsent else {
            return false
        }

        switch aiAccessMode {
        case .off:
            return false
        case .adminOnly:
            return user.hasStaffAccess
        case .signedIn:
            return true
        }
    }

    func aiAccessMessage(for user: User?) -> String {
        guard isAIEnabled else {
            return "Die KI ist gerade pausiert."
        }

        switch aiAccessMode {
        case .off:
            return "Die KI ist gerade pausiert."
        case .adminOnly:
            if user == nil {
                return "Bitte melde dich an. Die KI ist aktuell nur für freigegebene Konten sichtbar."
            }

            if user?.hasAIDataSharingConsent == false {
                return "KI-Datenfreigabe ist für dein Konto derzeit nicht aktiv."
            }

            return "Die KI ist gerade nur für Staff-Konten freigeschaltet."
        case .signedIn:
            if user?.hasAIDataSharingConsent == false {
                return "KI-Datenfreigabe ist für dein Konto derzeit nicht aktiv."
            }
            return "Melde dich an, um Bot, Agent und Visuals zu nutzen."
        }
    }

    private func applyRemoteConfig() {
        isAIEnabled = remoteConfig.configValue(forKey: Keys.aiEnabled).boolValue
        aiAccessMode = AIAccessMode(
            rawValue: remoteConfig.configValue(forKey: Keys.aiAccessMode).stringValue
        ) ?? .signedIn
        let minimum = remoteConfig.configValue(forKey: "app_ios_minimum_build")
        let available = remoteConfig.configValue(forKey: "app_ios_store_available_build")
        requiresAppUpdate = minimum.source == .remote && available.source == .remote &&
            AppUpdatePolicy.requiresUpdate(
                installed: Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? "",
                minimum: minimum.stringValue, storeAvailable: available.stringValue)
    }
}
