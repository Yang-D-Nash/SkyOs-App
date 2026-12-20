//
//  SkydownApp.swift
//  Skydown App
//
//  Created by Yang D. Nash on 23.07.25.
//
import SwiftUI
import FirebaseAppCheck
import FirebaseCore
import FirebaseCrashlytics
import FirebaseFirestore
import AVKit
import GoogleSignIn
import UIKit

func skydownDebugLog(_ items: Any..., separator: String = " ", terminator: String = "\n") {
    #if DEBUG
    let message = items.map { String(describing: $0) }.joined(separator: separator)
    print(message, terminator: terminator)
    #endif
}

final class SkydownApplicationDelegate: NSObject, UIApplicationDelegate {
    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil) -> Bool {
        AppNotificationCoordinator.shared.start()
        return true
    }
    func application(_ application: UIApplication, didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data) {
        PushTokenSyncService.shared.cacheAPNSToken(deviceToken)
    }
}

@main
struct SkydownApp: App {
    @UIApplicationDelegateAdaptor(SkydownApplicationDelegate.self) private var appDelegate
    @StateObject private var services: AppServices

    init() {
        AppTypography.configure()
        Self.configureFirebaseIfNeeded()
        _services = StateObject(wrappedValue: AppServices())
    }

    var body: some Scene {
        WindowGroup {
            AppUpdateGate { SkydownLaunchShell() }
                // Inter is the default face for every text without an explicit style (fields, buttons, lists).
                .font(.inter(.body))
                .modifier(NotificationPresentation())
                .environmentObject(services)
                .environmentObject(services.musicPreviewSession)
                .environmentObject(services.featureFlags)
                .environmentObject(services.authManager)
                .environmentObject(services.cartViewModel)
                .environmentObject(services.hostedCheckoutRedirectStore)
                .environmentObject(services.aiSubscriptionStore)
                .environmentObject(services.networkStatusMonitor)
                .environmentObject(services.notificationPermissionStore)
        }
    }
}

private struct SkydownLaunchShell: View {
    @EnvironmentObject private var services: AppServices
    @Environment(\.accessibilityReduceMotion) private var accessibilityReduceMotion
    @Environment(\.scenePhase) private var scenePhase
    @State private var didTrackAppOpen = false
    @State private var productionPackageLink: ProductionPackageLink?
    private let growthTracker = MembershipAnalyticsTracker()

    var body: some View {
        ZStack(alignment: .top) {
            LaunchScreenView()
                .skydownTactileAction()
                .skydownPremiumInputSurface()
                .onOpenURL { url in
                    if services.hostedCheckoutRedirectStore.handle(url) {
                        return
                    }
                    if openProductionPackage(url) { return }

                    _ = GIDSignIn.sharedInstance.handle(url)
                }
                .onContinueUserActivity(NSUserActivityTypeBrowsingWeb) { activity in
                    if let url = activity.webpageURL { _ = openProductionPackage(url) }
                }

            if !services.networkStatusMonitor.isOnline {
                ConnectivityStatusBanner(
                    title: AppLocalized.text("offline.banner.title", fallback: "Offline"),
                    message: AppLocalized.text(
                        "offline.banner.message",
                        fallback: "No connection. You are seeing cached content and can continue navigating."
                    )
                )
                .padding(.top, SkydownLayout.stackSpacingPill)
                .transition(
                    accessibilityReduceMotion
                        ? .opacity
                        : .move(edge: .top)
                        .combined(with: .opacity)
                        .combined(with: .scale(scale: 0.985, anchor: .top))
                )
            }
        }
        .animation(
            SkydownMotion.preferredStatusTransition(accessibilityReduceMotion: accessibilityReduceMotion),
            value: services.networkStatusMonitor.isOnline
        )
        .onAppear {
            services.mediaForegroundLifecycle.setSceneActive(scenePhase == .active)
            guard !didTrackAppOpen else { return }
            didTrackAppOpen = true
            growthTracker.track("app_open", surface: "app_start")
        }
        .task {
            await services.notificationPermissionStore.requestAuthorizationIfNeededOnLaunch()
        }
        .onChange(of: scenePhase) { _, phase in
            services.mediaForegroundLifecycle.setSceneActive(phase == .active)
            if phase == .active { Task { await services.aiSubscriptionStore.resumeOpenPurchases(foreground: true) } }
        }
        .onDisappear { services.mediaForegroundLifecycle.setSceneActive(false) }
        .sheet(item: $productionPackageLink) { link in
            NavigationStack { ProductionPackageView(initialPackageID: link.id) }
        }
    }

    private func openProductionPackage(_ url: URL) -> Bool {
        guard let link = ProductionPackageLink(url: url) else { return false }
        // Avoid replacing an open, possibly edited request with a second link.
        if productionPackageLink == nil { productionPackageLink = link }
        return true
    }
}

private extension SkydownApp {
    static func configureFirebaseIfNeeded() {
        if FirebaseApp.app() == nil {
            AppCheck.setAppCheckProviderFactory(SkydownAppCheckProviderFactory())
            FirebaseApp.configure()
        }

        guard FirebaseApp.app() != nil else { return }
        Crashlytics.crashlytics().setCrashlyticsCollectionEnabled(true)
        configureFirestoreCache()
        AppCheck.appCheck().isTokenAutoRefreshEnabled = true
    }

    static func configureFirestoreCache() {
        let firestore = Firestore.firestore()
        let settings = firestore.settings
        settings.cacheSettings = PersistentCacheSettings(
            // Cleanup threshold, not a hard limit. Keep disk persistence enabled.
            sizeBytes: NSNumber(value: Int64(128 * 1024 * 1024))
        )
        firestore.settings = settings
    }
}

private struct ConnectivityStatusBanner: View {
    let title: String
    let message: String

    var body: some View {
        HStack(alignment: .center, spacing: SkydownLayout.stackSpacingPill) {
            Image(systemName: "wifi.slash")
                .font(.headline)
            VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingHairline) {
                Text(title)
                    .font(.inter(.caption).bold())
                Text(message)
                    .font(.inter(.caption2))
                    .lineLimit(2)
            }
            Spacer(minLength: 0)
        }
        .foregroundColor(Color.white)
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(
            LinearGradient(
                colors: [
                    Color(red: 61 / 255, green: 36 / 255, blue: 12 / 255),
                    Color(red: 22 / 255, green: 33 / 255, blue: 48 / 255),
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .clipShape(RoundedRectangle(cornerRadius: SkydownLayout.compactRadius, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: SkydownLayout.compactRadius, style: .continuous)
                .stroke(Color.white.opacity(0.16), lineWidth: 1)
        )
        .shadow(color: Color.black.opacity(0.16), radius: 18, y: 8)
        .skydownLuminousSweep(
            cornerRadius: SkydownLayout.compactRadius,
            accent: Color(red: 1.0, green: 0.78, blue: 0.42),
            alpha: 0.16
        )
        .padding(.horizontal, 12)
    }
}
