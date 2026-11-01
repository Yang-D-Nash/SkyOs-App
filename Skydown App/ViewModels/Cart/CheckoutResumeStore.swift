import Foundation
import Combine

/// Owns local persistence and server reconciliation; no contact/address data stored.
@MainActor
final class CheckoutResumeStore: ObservableObject {
    @Published private(set) var pending = false
    @Published private(set) var canRestore = false
    @Published private(set) var checking = false
    @Published private(set) var starting = false
    @Published private(set) var message: String?
    @Published private(set) var storageBlocked = false
    @Published private(set) var resumeURL: URL?
    private var record: CheckoutResumeRecord?
    private(set) var uid: String?
    private let persistence: any CheckoutResumePersisting
    private let verification: any CheckoutResumeVerifying
    private let requestRecovery: any CheckoutRequestRecovering
    private var generation = UUID()
    private var deletionObservation: AnyCancellable?

    var canCloseUnknownRequest: Bool {
        pending && !checking && !starting && !storageBlocked && !canRestore &&
        record?.orderID == nil && record?.checkoutRequestID != nil && record?.requestProtocolVersion == 2
    }

    init(persistence: (any CheckoutResumePersisting)? = nil,
         verification: (any CheckoutResumeVerifying)? = nil,
         requestRecovery: (any CheckoutRequestRecovering)? = nil) {
        self.persistence = persistence ?? KeychainCheckoutResumePersistence()
        self.verification = verification ?? FirebaseCheckoutResumeVerification()
        self.requestRecovery = requestRecovery ?? FirebaseCheckoutRequestRecovery()
        deletionObservation = NotificationCenter.default.publisher(for: .skydownAccountDeletionConfirmed)
            .sink { [weak self] notification in
                guard let uid = notification.object as? String else { return }
                self?.removeDeletedAccount(uid)
            }
    }

    func activate(uid: String?) -> [CartItem] {
        generation = UUID()
        self.uid = uid
        record = nil
        pending = false
        canRestore = false
        checking = false
        starting = false
        storageBlocked = false
        message = nil
        resumeURL = nil
        guard let uid else { return [] }
        do {
            record = try persistence.load(uid: uid)
            let cart = try (record?.cart ?? []).map { try $0.selection() }
            _ = try record?.pending?.map { try $0.selection() }
            pending = record?.pending != nil
            if pending { message = "Ein früherer Checkout ist noch offen. Prüfe zuerst seinen Zahlungsstatus." }
            return cart
        } catch { blockStorage(error); return [] }
    }

    func saveCart(_ items: [CartItem]) {
        guard let uid, !storageBlocked else { return }
        guard items.count <= 100 else { blockStorage(CheckoutResumeFailure.invalidRecord); return }
        var updated = record ?? CheckoutResumeRecord(ownerUID: uid, cart: [])
        updated.cart = items.map(CheckoutResumeLine.init)
        record = updated
        do { try persistence.save(updated) } catch { blockStorage(error) }
    }

    /// Publish an addition only after the device adapter accepts the save (not a crash/fsync guarantee).
    /// A failed save leaves both the prior record and prior visible cart unchanged.
    func commitCartAddition(_ items: [CartItem], expectedUID: String) throws {
        guard uid == expectedUID, !expectedUID.isEmpty, !pending, !storageBlocked,
              !starting, items.count <= 100 else { throw CheckoutResumeFailure.unverified }
        let additionGeneration = generation
        var updated = record ?? CheckoutResumeRecord(ownerUID: expectedUID, cart: [])
        updated.cart = items.map(CheckoutResumeLine.init)
        try persistence.save(updated)
        guard generation == additionGeneration, uid == expectedUID, !pending, !storageBlocked,
              !starting else { throw CheckoutResumeFailure.account }
        record = updated
    }

    /// Persist intent BEFORE the network request: unknown outcomes cannot silently be resubmitted.
    @discardableResult
    func reserve(_ items: [CartItem]) throws -> String {
        guard let uid, !pending, !storageBlocked, !items.isEmpty, items.count <= 100 else { throw CheckoutResumeFailure.unverified }
        var updated = CheckoutResumeRecord(ownerUID: uid, cart: [])
        updated.pending = items.map(CheckoutResumeLine.init)
        let requestID = UUID().uuidString
        updated.checkoutRequestID = requestID
        updated.requestProtocolVersion = 2
        try persistence.save(updated)
        record = updated
        pending = true
        starting = true
        message = "Checkout wird vorbereitet. Bei unklarem Ausgang bitte zuerst deine Bestellungen prüfen."
        return requestID
    }

    func attach(_ session: HostedCheckoutSession) {
        guard var record else { return }
        record.orderID = session.orderID
        record.sessionID = session.sessionID
        record.checkoutURL = session.checkoutURL.absoluteString
        self.record = record
        starting = false
        do { try persistence.save(record) } catch { blockStorage(error) }
        resumeURL = record.validatedCheckoutURL
        message = "Dein Checkout ist gespeichert. Prüfe den Status, bevor du erneut bestellst."
    }

    func accepts(_ event: HostedCheckoutRedirectEvent) -> Bool {
        guard let id = record?.orderID else { return false }
        return HostedCheckoutReturnContext(orderID: id, sessionID: record?.sessionID).accepts(event)
    }

    func refresh() async {
        guard !checking, !starting, pending, let uid else { return }
        let identity = generation
        checking = true
        defer { if generation == identity { checking = false } }
        do {
            if record?.orderID == nil, let requestID = record?.checkoutRequestID {
                let result = try await requestRecovery.recover(uid: uid, requestID: requestID)
                guard generation == identity else { return }
                switch result {
                case .session(let session): attach(session)
                case .closedWithoutOrder:
                    guard record?.requestProtocolVersion == 2 else { throw CheckoutResumeFailure.unverified }
                    offerClosedSelection()
                    return
                case .notFound:
                    message = record?.requestProtocolVersion == 2
                        ? "Noch keine Bestellung zugeordnet. Schließe die ungeklärte Anfrage zuerst sicher ab, bevor du neu beginnst."
                        : "Die frühere Anfrage ist nicht eindeutig zugeordnet. Bitte Bestellungen oder Support prüfen."
                    return // Absence is not a terminal state. Explicit closure serializes against a late start.
                case .orderExists: throw CheckoutResumeFailure.unverified
                }
            }
            guard let id = record?.orderID else { throw CheckoutResumeFailure.unverified }
            let state = try await verification.verify(uid: uid, orderID: id, sessionID: record?.sessionID)
            guard generation == identity else { return }
            switch state {
            case .paid:
                do {
                    try finish()
                    message = "Die Zahlung wurde serverseitig bestätigt. Deine Bestellung findest du unter Bestellungen."
                } catch {
                    blockStorage(error)
                    canRestore = false; resumeURL = nil
                    message = "Die Zahlung wurde serverseitig bestätigt, aber die Gerätesicherung konnte noch nicht aktualisiert werden. Bitte Bestellungen ansehen und keine zweite Bestellung starten."
                }
            case .terminalUnpaid:
                resumeURL = nil
                canRestore = true
                message = "Der Server meldet den Checkout als abgelaufen oder fehlgeschlagen. Du kannst deine Auswahl zurückholen."
            case .unresolved:
                canRestore = false
                resumeURL = record?.validatedCheckoutURL
                message = "Die Zahlung ist noch offen oder wird geprüft. Bitte keine zweite Bestellung aufgeben."
            }
        } catch {
            guard generation == identity else { return }
            canRestore = false
            resumeURL = nil
            message = "Der Zahlungsstatus konnte nicht bestätigt werden. Deine Auswahl bleibt gesichert. Bitte erneut prüfen."
        }
    }

    func markStartReturned() { starting = false }

    func closeUnknownRequest() async {
        guard canCloseUnknownRequest, let uid, let requestID = record?.checkoutRequestID else { return }
        let identity = generation
        checking = true
        defer { if generation == identity { checking = false } }
        do {
            let result = try await requestRecovery.closeWithoutOrder(uid: uid, requestID: requestID)
            guard generation == identity, record?.checkoutRequestID == requestID, record?.orderID == nil else { return }
            switch result {
            case .closedWithoutOrder: offerClosedSelection()
            case .orderExists:
                message = "Die Anfrage wurde bereits als Bestellung angenommen. Bitte Zahlungsstatus prüfen; es wurde nichts storniert."
            default: throw CheckoutResumeFailure.unverified
            }
        } catch {
            guard generation == identity else { return }
            canRestore = false
            message = "Der Anfrageabschluss ist nicht bestätigt. Bitte erneut prüfen. Deine Auswahl bleibt gesichert."
        }
    }

    private func offerClosedSelection() {
        resumeURL = nil
        canRestore = true
        message = "Der Server hat diese Anfrage ohne Bestellung geschlossen. Du kannst deine Auswahl zurückholen und erneut prüfen."
    }

    func restored(alongside cart: [CartItem]) throws -> [CartItem] {
        guard canRestore, !checking, !starting, !storageBlocked,
              let pending = record?.pending else { throw CheckoutResumeFailure.unverified }
        let result = try CartCheckoutRecovery.restore(pending: pending.map { try $0.selection() }, alongside: cart)
        try finish(cart: result)
        return result
    }

    private func finish(cart: [CartItem]? = nil) throws {
        guard var record else { throw CheckoutResumeFailure.invalidRecord }
        record.pending = nil
        record.orderID = nil
        record.sessionID = nil
        record.checkoutURL = nil
        record.checkoutRequestID = nil
        record.requestProtocolVersion = nil
        if let cart { record.cart = cart.map(CheckoutResumeLine.init) }
        try persistence.save(record)
        self.record = record
        pending = false
        canRestore = false
        storageBlocked = false
        resumeURL = nil
    }

    private func blockStorage(_ error: Error) {
        storageBlocked = true
        message = "Die sichere Gerätespeicherung benötigt eine Prüfung. Bitte keine neue Bestellung starten und den Support kontaktieren."
    }

    private func removeDeletedAccount(_ deletedUID: String) {
        do {
            try persistence.remove(uid: deletedUID)
        } catch {
            skydownDebugLog("Checkout local deletion cleanup could not complete.")
        }
        if uid == deletedUID { _ = activate(uid: nil) }
    }
}
