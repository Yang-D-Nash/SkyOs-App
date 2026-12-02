import CryptoKit
import Foundation

enum SandboxPolicy {
    static let bundleID = "com.skydown.ios"
    static let appAppleID: UInt64 = 6761268946
    static let productID = "com.skydown.ai.creator"
    static let storefront = "DEU"
    static let maximumJWSBytes = 16_384
    static let maximumEnvelopeBytes = 32_768
    static let maximumObservations = 32

    // No UI, URL, runtime environment variable or remote flag can arm the default build.
    static var compiledForPurchase: Bool {
        #if DEBUG && SKYOS_APPROVED_SANDBOX_CAPTURE && !targetEnvironment(simulator)
        true
        #else
        false
        #endif
    }

    static func authorize(bundle: Bundle = .main, now: Date = .now) throws -> CaptureContext {
        guard compiledForPurchase else { throw CaptureFailure.sealedBuild }
        return try validateAuthorization(bundleID: bundle.bundleIdentifier,
            runID: bundle.object(forInfoDictionaryKey: "SandboxApprovedRunID") as? String,
            expiry: bundle.object(forInfoDictionaryKey: "SandboxApprovedUntil") as? String,
            buyer: bundle.object(forInfoDictionaryKey: "SandboxOwnedBuyerConfirmed") as? String, now: now)
    }

    // Pure contract shared with local tests. This does not arm or instantiate a device adapter.
    static func validateAuthorization(bundleID candidate: String?, runID raw: String?, expiry: String?,
                                      buyer: String?, now: Date) throws -> CaptureContext {
        guard candidate == bundleID else { throw CaptureFailure.appIdentity }
        guard let raw, let runID = UUID(uuidString: raw), let expiry,
              let until = ISO8601DateFormatter().date(from: expiry),
              until > now, until.timeIntervalSince(now) <= 86_400,
              buyer == "YES"
        else { throw CaptureFailure.approvalMissing }
        return CaptureContext(runID: runID, approvedUntil: until)
    }

    // Same UUID-v5 contract as NativeAISubscriptionReceipts, without importing the app.
    static func accountToken(for accountID: String) -> UUID {
        let namespace = UUID(uuid: (0x8f, 0xad, 0xb2, 0xbe, 0xb2, 0xa4, 0x4c, 0xd4,
                                    0xb1, 0x7d, 0x7a, 0xa3, 0xc3, 0xdd, 0xf4, 0xe5))
        var source = namespace.uuid
        var bytes = withUnsafeBytes(of: &source) { Data($0) }
        bytes.append(contentsOf: accountID.utf8)
        var digest = Array(Insecure.SHA1.hash(data: bytes).prefix(16))
        digest[6] = (digest[6] & 0x0f) | 0x50
        digest[8] = (digest[8] & 0x3f) | 0x80
        return UUID(uuid: (digest[0], digest[1], digest[2], digest[3], digest[4], digest[5], digest[6], digest[7],
                           digest[8], digest[9], digest[10], digest[11], digest[12], digest[13], digest[14], digest[15]))
    }
}

struct CaptureContext: Equatable, Sendable {
    let runID: UUID
    let approvedUntil: Date
    var accountID: String { "sandbox-capture-" + runID.uuidString.lowercased() }
    var accountToken: UUID { SandboxPolicy.accountToken(for: accountID) }
}

enum CaptureFailure: Error {
    case sealedBuild, approvalMissing, appIdentity, environment, product, existingEntitlement
    case attemptAlreadyReserved, storageUnavailable, invalidReceipt, evidenceConflict, staleContext

    var message: String {
        switch self {
        case .sealedBuild: "Käufe sind in diesem Prüfbuild gesperrt. Keine StoreKit-Anfrage gestartet."
        case .approvalMissing: "Eine gültige lokale Einzelfreigabe fehlt oder ist abgelaufen."
        case .appIdentity: "Die App-Identität passt nicht zum genehmigten Test."
        case .environment: "Echte Apple-Sandbox oder deutsche Storefront nicht nachgewiesen. Abbruch."
        case .product: "Das freigegebene Creator-Monatsprodukt wurde nicht eindeutig gefunden."
        case .existingEntitlement: "Bestehender oder offener Storevorgang: erst prüfen, nicht erneut kaufen."
        case .attemptAlreadyReserved: "Der einmalige Versuch ist bereits reserviert. Nur Wiederaufnahme möglich."
        case .storageUnavailable: "Geschützter Gerätespeicher nicht verfügbar. Kein Kauf bzw. kein Abschluss."
        case .invalidReceipt: "Der Beleg passt nicht eindeutig zu Sandbox, Produkt und Testidentität."
        case .evidenceConflict: "Vorhandener Beleg weicht ab. Nichts überschrieben oder abgeschlossen."
        case .staleContext: "Ansicht, Freigabe oder Vordergrundstatus hat sich geändert. Nur Vorgang prüfen."
        }
    }
}
