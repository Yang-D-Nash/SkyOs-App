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
    private let records: CheckoutResumeRecordStore
    private var record: CheckoutResumeRecord? { records.record }
    var uid: String? { records.uid }
    private let verification: any CheckoutResumeVerifying
    private let requestRecovery: any CheckoutRequestRecovering
    private var generation: UUID { records.generation }
    private var deletionObservation: AnyCancellable?
    var actionContext: String { "\(generation)|\(record?.checkoutRequestID ?? "")|\(record?.orderID ?? "")" }

    var canCloseUnknownRequest: Bool {
        pending && !checking && !starting && !storageBlocked && !canRestore &&
        record?.orderID == nil && record?.checkoutRequestID != nil && record?.requestProtocolVersion == 2
    }

    init(persistence: (any CheckoutResumePersisting)? = nil,
         verification: (any CheckoutResumeVerifying)? = nil,
         requestRecovery: (any CheckoutRequestRecovering)? = nil) {
        self.records = CheckoutResumeRecordStore(persistence: persistence ?? KeychainCheckoutResumePersistence())
        self.verification = verification ?? FirebaseCheckoutResumeVerification()
        self.requestRecovery = requestRecovery ?? FirebaseCheckoutRequestRecovery()
        deletionObservation = NotificationCenter.default.publisher(for: .skydownAccountDeletionConfirmed)
            .sink { [weak self] notification in
                guard let uid = notification.object as? String else { return }
                self?.removeDeletedAccount(uid)
            }
    }

    func activate(uid: String?) -> [CartItem] {
        let identity = records.begin(uid: uid)
        pending = false; canRestore = false
        checking = false; starting = false
        storageBlocked = false; message = nil; resumeURL = nil
        do {
            let record = try records.load(generation: identity)
            let cart = try (record?.cart ?? []).map { try $0.selection() }
            _ = try record?.pending?.map { try $0.selection() }
            pending = record?.pending != nil
            if pending { message = "Ein früherer Checkout ist noch offen. Prüfe zuerst seinen Zahlungsstatus." }
            return cart
        } catch { if generation == identity { blockStorage(error) }; return [] }
    }

    func saveCart(_ items: [CartItem]) {
        guard let uid, !storageBlocked else { return }
        guard items.count <= 100 else { blockStorage(CheckoutResumeFailure.invalidRecord); return }
        var updated = record ?? CheckoutResumeRecord(ownerUID: uid, cart: [])
        updated.cart = items.map(CheckoutResumeLine.init)
        let identity = generation
        do { try records.save(updated) }
        catch { if generation == identity { blockStorage(error) } }
    }

    /// Publish an addition only after the device adapter accepts the save (not a crash/fsync guarantee).
    /// A failed save leaves both the prior record and prior visible cart unchanged.
    func commitCartAddition(_ items: [CartItem], expectedUID: String) throws {
        guard uid == expectedUID, !expectedUID.isEmpty, !pending, !storageBlocked,
              !starting, items.count <= 100 else { throw CheckoutResumeFailure.unverified }
        var updated = record ?? CheckoutResumeRecord(ownerUID: expectedUID, cart: [])
        updated.cart = items.map(CheckoutResumeLine.init)
        try records.save(updated)
        guard uid == expectedUID, !pending, !storageBlocked,
              !starting else { throw CheckoutResumeFailure.account }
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
        try records.save(updated)
        pending = true; starting = true
        message = "Checkout wird vorbereitet. Bei unklarem Ausgang bitte zuerst deine Bestellungen prüfen."
        return requestID
    }

    @discardableResult
    func attach(_ session: HostedCheckoutSession) -> Bool {
        guard var record, pending else { return false }
        let identity = generation
        record.orderID = session.orderID
        record.sessionID = session.sessionID
        record.checkoutURL = session.checkoutURL.absoluteString
        do { try records.save(record) }
        catch {
            guard generation == identity else { return false }
            starting = false
            blockStorage(error)
            return false
        }
        starting = false; storageBlocked = false
        resumeURL = record.validatedCheckoutURL
        message = "Dein Checkout ist gespeichert. Prüfe den Status, bevor du erneut bestellst."
        return true
    }

    func accepts(_ event: HostedCheckoutRedirectEvent) -> Bool {
        guard let id = record?.orderID else { return false }
        return HostedCheckoutReturnContext(orderID: id, sessionID: record?.sessionID).accepts(event)
    }

    func refresh() async {
        guard !Task.isCancelled, !checking, !starting, pending, let uid else { return }
        let identity = generation
        checking = true
        defer { if generation == identity { checking = false } }
        do {
            if record?.orderID == nil, let requestID = record?.checkoutRequestID {
                let result = try await requestRecovery.recover(uid: uid, requestID: requestID)
                guard generation == identity, !Task.isCancelled else { return }
                switch result {
                case .session(let session): guard attach(session) else { return }
                case .closedWithoutOrder:
                    guard record?.requestProtocolVersion == 2 else { throw CheckoutResumeFailure.unverified }
                    offerClosedSelection()
                    return
                case .notFound:
                    message = AppLocalized.text("checkout.notice.no_order",
                        fallback: "No order is linked yet. Check your orders or contact support before trying again.")
                    return // Absence is not a terminal state. Explicit closure serializes against a late start.
                case .orderExists: throw CheckoutResumeFailure.unverified
                }
            }
            guard let id = record?.orderID else { throw CheckoutResumeFailure.unverified }
            let state = try await verification.verify(uid: uid, orderID: id, sessionID: record?.sessionID)
            guard generation == identity, !Task.isCancelled else { return }
            switch state {
            case .paid:
                do {
                    try finish()
                    message = AppLocalized.text("checkout.notice.paid", fallback: "The server confirmed your payment. See your orders for details.")
                } catch {
                    guard generation == identity else { return }
                    blockStorage(error)
                    canRestore = false; resumeURL = nil
                    message = AppLocalized.text("checkout.notice.paid_local", fallback: "Payment was confirmed, but the device backup could not be updated. Check your orders; do not order again.")
                }
            case .terminalUnpaid:
                resumeURL = nil
                canRestore = true
                message = AppLocalized.text("checkout.notice.expired", fallback: "The server reports that checkout expired or failed. Review your saved selection before ordering again.")
            case .unresolved:
                canRestore = false
                resumeURL = record?.validatedCheckoutURL
                message = AppLocalized.text("checkout.notice.pending", fallback: "Payment is still pending or under review. Do not place another order.")
            }
        } catch {
            guard generation == identity, !Task.isCancelled else { return }
            canRestore = false
            resumeURL = nil
            message = AppLocalized.text("checkout.notice.check_unknown", fallback: "Payment status could not be verified. Your selection is saved. Check your orders before starting again.")
        }
    }

    func markStartReturned() { starting = false }

    func closeUnknownRequest() async {
        guard !Task.isCancelled, canCloseUnknownRequest, let uid, let requestID = record?.checkoutRequestID else { return }
        let identity = generation
        checking = true
        defer { if generation == identity { checking = false } }
        do {
            let result = try await requestRecovery.closeWithoutOrder(uid: uid, requestID: requestID)
            guard generation == identity, !Task.isCancelled, record?.checkoutRequestID == requestID, record?.orderID == nil else { return }
            switch result {
            case .closedWithoutOrder: offerClosedSelection()
            case .orderExists:
                message = "Die Anfrage wurde bereits als Bestellung angenommen. Bitte Zahlungsstatus prüfen; es wurde nichts storniert."
            default: throw CheckoutResumeFailure.unverified
            }
        } catch {
            guard generation == identity, !Task.isCancelled else { return }
            canRestore = false
            message = AppLocalized.text("checkout.notice.close_unknown", fallback: "Closure could not be confirmed. Your selection is saved. Check again before starting another order.")
        }
    }

    private func offerClosedSelection() {
        resumeURL = nil
        canRestore = true
        message = AppLocalized.text("checkout.notice.closed", fallback: "The server closed this request without creating an order. You can recover your saved selection.")
    }

    func restored(alongside cart: [CartItem]) throws -> [CartItem] {
        guard canRestore, !checking, !starting, !storageBlocked,
              let pending = record?.pending else { throw CheckoutResumeFailure.unverified }
        let result = try CartCheckoutRecovery.restore(pending: pending.map { try $0.selection() }, alongside: cart)
        try finish(cart: result)
        return result
    }

    func discardRestorableSelection() throws {
        guard canRestore, !checking, !starting, !storageBlocked else { throw CheckoutResumeFailure.unverified }
        try finish(); message = "Die gesicherte Auswahl wurde entfernt. Bestehende Bestellungen oder Zahlungen wurden nicht storniert."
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
        try records.save(record)
        pending = false
        canRestore = false
        storageBlocked = false
        resumeURL = nil
    }

    private func blockStorage(_ error: Error) {
        storageBlocked = true
        message = AppLocalized.text("checkout.notice.local", fallback: "Secure device storage could not be updated. Check your orders before starting again.")
    }

    private func removeDeletedAccount(_ deletedUID: String) {
        records.remove(uid: deletedUID)
        if uid == deletedUID { _ = activate(uid: nil) }
    }
}
