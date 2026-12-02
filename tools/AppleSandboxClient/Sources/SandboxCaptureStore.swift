import Combine
import Foundation

@MainActor final class SandboxCaptureStore: ObservableObject {
    @Published private(set) var status = "Prüfbuild: Käufe und StoreKit-Zugriffe sind standardmäßig gesperrt."
    @Published private(set) var busy = false
    @Published private(set) var ready = false
    @Published private(set) var displayPrice: String?
    @Published private(set) var captured = false
    @Published var buyerConfirmed = false { didSet { if !buyerConfirmed { invalidate() } } }
    private let gateway: any SandboxStoreServing
    private let journal: any SandboxAttemptJournaling
    private let evidence: any SandboxReceiptStoring
    private let authorization: () throws -> CaptureContext
    private let clock: () -> Date
    let buildSealed: Bool
    private var product: SandboxProduct?
    private var context: CaptureContext?
    private var preparedAt: Date?
    private var generation = 0
    private var foreground = false

    init(gateway: any SandboxStoreServing, journal: any SandboxAttemptJournaling,
         evidence: any SandboxReceiptStoring, buildSealed: Bool,
         authorization: @escaping () throws -> CaptureContext, clock: @escaping () -> Date) {
        self.gateway = gateway; self.journal = journal; self.evidence = evidence
        self.buildSealed = buildSealed; self.authorization = authorization; self.clock = clock
    }

    func setVisibility(active: Bool, backgrounded: Bool) {
        foreground = active
        if backgrounded { invalidate() }
        else if !active {
            // A system purchase/authentication sheet may temporarily make the scene inactive.
            // Revoke a prepared new action without discarding the in-flight operation's identity.
            ready = false
            product = nil
            preparedAt = nil
        }
    }

    private func invalidate() {
        generation += 1
        ready = false
        product = nil
        preparedAt = nil
        captured = false
    }

    private func authorize() throws -> CaptureContext {
        let value = try authorization()
        guard foreground, buyerConfirmed, value.approvedUntil > clock() else { throw CaptureFailure.staleContext }
        return value
    }

    private func requireCurrent(_ value: CaptureContext, generation expected: Int) throws {
        guard !Task.isCancelled, generation == expected, try authorize() == value else {
            throw CaptureFailure.staleContext
        }
    }

    func prepare() async {
        guard !busy else { return }
        ready = false
        displayPrice = nil
        captured = false
        product = nil
        busy = true
        defer { busy = false }
        do {
            let value = try authorize(), ticket = generation
            context = value
            guard try !journal.isReserved(value) else { throw CaptureFailure.attemptAlreadyReserved }
            try evidence.prepare(value)
            status = "Sandbox und freigegebenes Monatsprodukt werden geprüft …"
            let found = try await gateway.inspect()
            try requireCurrent(value, generation: ticket)
            guard found.id == SandboxPolicy.productID else { throw CaptureFailure.product }
            try await gateway.assertNoExistingSubscription()
            try requireCurrent(value, generation: ticket)
            product = found
            preparedAt = clock()
            displayPrice = found.displayPrice
            ready = true
            status = "Sandbox geprüft. Noch kein Kauf. Einmalige Bestätigung erforderlich."
        } catch { present(error) }
    }

    func purchaseConfirmed() async {
        guard !busy else { return }
        busy = true
        defer { busy = false; ready = false; product = nil; preparedAt = nil }
        do {
            let value = try authorize(), ticket = generation
            guard ready, context == value, let found = product, found.id == SandboxPolicy.productID, let preparedAt
            else { throw CaptureFailure.staleContext }
            try requireFresh(preparedAt)
            ready = false
            try await gateway.verifyEnvironment()
            try requireCurrent(value, generation: ticket)
            try requireFresh(preparedAt)
            try await gateway.assertNoExistingSubscription()
            try requireCurrent(value, generation: ticket)
            try requireFresh(preparedAt) // Recheck after all awaited IO, immediately before reservation.
            try evidence.prepare(value)
            try requireFresh(preparedAt)
            try journal.reserve(value) // Atomic durable fence BEFORE the only purchase call.
            status = "Einmaliger StoreKit-Versuch. Bei unklarem Ausgang nicht erneut kaufen."
            try requireCurrent(value, generation: ticket)
            let result = try await gateway.purchase(context: value)
            try requireCurrent(value, generation: ticket)
            switch result {
            case .captured(let receipt): try await captureAndFinish(receipt, context: value, ticket: ticket)
            case .pending: status = "Zahlungsversuch ausstehend. Marker bleibt bestehen; später nur offenen Vorgang prüfen."
            case .cancelled: status = "Abgebrochen. Dieser Einmalversuch bleibt gesperrt; kein automatischer neuer Kauf."
            case .unknown: status = "Unbekannter Storezustand. Nur Wiederaufnahme, kein neuer Kauf."
            }
        } catch { present(error) }
    }

    func recover() async {
        guard !busy else { return }
        busy = true
        ready = false
        captured = false
        product = nil
        displayPrice = nil
        preparedAt = nil
        defer { busy = false }
        do {
            let value = try authorize(), ticket = generation
            guard try journal.isReserved(value) else { throw CaptureFailure.existingEntitlement }
            status = "Nur vorhandener eigener Vorgang wird geprüft. Kein Kaufstart."
            try await gateway.verifyEnvironment()
            try requireCurrent(value, generation: ticket)
            let result = try await gateway.unfinished(context: value)
            try requireCurrent(value, generation: ticket)
            try await captureAndFinish(result, context: value, ticket: ticket)
        } catch { present(error) }
    }

    private func captureAndFinish(_ receipt: CapturedReceipt, context: CaptureContext, ticket: Int) async throws {
        try requireCurrent(context, generation: ticket)
        try receipt.validate(context: context)
        try evidence.save(receipt, context: context)
        try requireCurrent(context, generation: ticket)
        captured = true
        status = "Verifizierter Sandboxbeleg geschützt gespeichert. Storeabschluss folgt."
        try await gateway.finish(receipt) // Never finish before verified, protected readback.
        try requireCurrent(context, generation: ticket)
        status = "Sandboxbeleg gesichert und Transaktion abgeschlossen. Keine KI oder Apprechte freigeschaltet."
    }

    private func present(_ error: Error) {
        ready = false
        product = nil
        preparedAt = nil
        displayPrice = nil
        status = (error as? CaptureFailure)?.message ??
            "Vorgang nicht bestätigt. Keine Fehlerdetails oder Belege ausgegeben; nur bestehenden Vorgang prüfen."
    }

    private func requireFresh(_ date: Date) throws {
        let age = clock().timeIntervalSince(date)
        guard age >= 0, age <= 60 else { throw CaptureFailure.staleContext }
    }
}
