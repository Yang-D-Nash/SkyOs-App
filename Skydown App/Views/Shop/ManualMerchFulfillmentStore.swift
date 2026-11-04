import Foundation
import Combine
import FirebaseAuth

@MainActor
final class ManualMerchFulfillmentStore: ObservableObject {
    enum FeedbackKind { case information, success, error }
    typealias HistoryEntry = ManualMerchFulfillmentHistoryEntry
    @Published private(set) var history: [HistoryEntry] = []
    @Published private(set) var historyMessage: String?
    @Published private(set) var historyBusy = false
    @Published private(set) var notificationSummary = "Benachrichtigungsstatus noch nicht geladen."
    @Published private(set) var notificationBusy = false
    let orderID: String
    @Published var revision = 0
    @Published var status = "preparing"
    @Published var supplierReference = ""
    @Published var trackingNumber = ""
    @Published var trackingURL = ""
    @Published var shippingCarrier = ""
    var savedStatus: String { savedEditSnapshot?.first ?? "preparing" }
    var statusChoices: [String] { ManualFulfillmentPresentation.choices(after: savedStatus) }
    @Published var currency = "EUR"
    @Published var production = ""
    @Published var shipping = ""
    @Published var other = ""
    @Published var busy = false
    @Published var loaded = false
    @Published var message: String?
    @Published private(set) var feedbackKind: FeedbackKind = .information
    @Published private(set) var savedEditSnapshot: [String]?
    private var editSnapshot: [String] {
        [status, supplierReference, trackingNumber, trackingURL, currency, production, shipping, other, shippingCarrier]
    }
    var hasUnsavedChanges: Bool { savedEditSnapshot.map { $0 != editSnapshot } ?? false }

    private let repository: any ManualMerchFulfillmentRepository
    private let sessionUID: String?
    private var authListener: AuthStateDidChangeListenerHandle?
    @Published private(set) var invalidated = false
    private let ownerRevision = OwnerSessionContext.revision
    private var ownerObserver: NSObjectProtocol?
    private var contextValid: Bool { !invalidated && ownerRevision == OwnerSessionContext.revision }
    private var operationGeneration: UInt64 = 0
    private var historyRequestID: UUID?
    private var notificationRequestID: UUID?

    init(orderID: String, repository: (any ManualMerchFulfillmentRepository)? = nil) {
        self.repository = repository ?? FirebaseManualMerchFulfillmentRepository()
        self.orderID = orderID
        sessionUID = Auth.auth().currentUser?.uid
        ownerObserver = OwnerSessionContext.observe { [weak self] in self?.invalidateSession() }
        authListener = Auth.auth().addStateDidChangeListener { [weak self] _, user in
            let uid = user?.uid
            Task { @MainActor [weak self] in
                guard let self, uid != self.sessionUID else { return }
                self.invalidateSession()
            }
        }
    }

    deinit {
        if let authListener { Auth.auth().removeStateDidChangeListener(authListener) }
        if let ownerObserver { NotificationCenter.default.removeObserver(ownerObserver) }
    }

    private func invalidateSession() {
        operationGeneration &+= 1; historyRequestID = nil; notificationRequestID = nil
        invalidated = true; loaded = false; busy = false; historyBusy = false; notificationBusy = false
        revision = 0; status = "preparing"; currency = "EUR"
        supplierReference = ""; trackingNumber = ""; trackingURL = ""; shippingCarrier = ""
        production = ""; shipping = ""; other = ""; history = []; historyMessage = nil
        notificationSummary = "Konto oder Berechtigung geändert."
        savedEditSnapshot = nil; message = "Konto oder Berechtigung geändert. Ansicht schließen und neu öffnen."
        feedbackKind = .information
    }

    private func sessionIsCurrent() -> Bool {
        guard contextValid else { return false }
        guard let sessionUID, Auth.auth().currentUser?.uid == sessionUID else {
            invalidateSession(); return false
        }
        return true
    }

    private func isCurrent(_ generation: UInt64) -> Bool {
        sessionIsCurrent() && operationGeneration == generation
    }

    private func beginPrimaryOperation() -> UInt64 {
        operationGeneration &+= 1
        historyRequestID = nil; notificationRequestID = nil
        historyBusy = false; notificationBusy = false
        busy = true
        return operationGeneration
    }

    func load() async {
        guard !busy, sessionIsCurrent(), !Task.isCancelled else { return }
        let submittedSnapshot = editSnapshot
        let generation = beginPrimaryOperation()
        loaded = false
        defer { if isCurrent(generation) { busy = false } }
        do {
            let data = try await repository.load(orderID: orderID)
            guard isCurrent(generation) else { return }
            if Task.isCancelled {
                message = "Abgleich unterbrochen. Deine Eingaben bleiben erhalten. Bitte den Serverstand erneut laden."
                feedbackKind = .information; return
            }
            guard editSnapshot == submittedSnapshot else {
                message = "Neuere Eingaben bleiben erhalten. Der geladene Stand wurde nicht übernommen. Bitte den Entwurf prüfen und den Serverstand ausdrücklich erneut laden."
                feedbackKind = .information; return
            }
            revision = data.revision
            status = data.status
            supplierReference = data.supplierReference
            trackingNumber = data.trackingNumber
            trackingURL = data.trackingURL
            shippingCarrier = data.shippingCarrier
            currency = data.currency
            func amount(_ minor: Int?) -> String { minor.map { (Double($0) / 100).adminDecimal } ?? "" }
            production = amount(data.productionMinor); shipping = amount(data.shippingMinor); other = amount(data.otherMinor)
            savedEditSnapshot = editSnapshot
            loaded = true; message = "Serverstand geladen · Revision \(revision)"
            feedbackKind = .information
            busy = false
            async let history: Void = refreshHistory()
            async let notification: Void = refreshNotificationStatus()
            _ = await (history, notification)
        } catch is CancellationError {
            guard isCurrent(generation) else { return }
            message = "Abgleich unterbrochen. Deine Eingaben bleiben erhalten. Bitte den Serverstand erneut laden."
            feedbackKind = .information
        } catch {
            guard isCurrent(generation) else { return }
            if MerchOwnerAccessFailure.isDenied(error) { OwnerSessionContext.invalidate(); return }
            if Task.isCancelled {
                message = "Abgleich unterbrochen. Deine Eingaben bleiben erhalten. Bitte den Serverstand erneut laden."
                feedbackKind = .information; return
            }
            message = error.localizedDescription; feedbackKind = .error
        }
    }

    func save() async {
        guard loaded, !busy, sessionIsCurrent(), !Task.isCancelled else { return }
        let costs: [Int?]
        do { costs = try [production, shipping, other].map(ManualFulfillmentCostInput.minorUnits) }
        catch { message = error.localizedDescription; feedbackKind = .error; return }
        let fulfillment = ManualMerchFulfillment(revision: revision, status: status,
            supplierReference: supplierReference, trackingNumber: trackingNumber, trackingURL: trackingURL, shippingCarrier: shippingCarrier,
            currency: currency, productionMinor: costs[0], shippingMinor: costs[1], otherMinor: costs[2])
        let submittedSnapshot = editSnapshot
        let generation = beginPrimaryOperation()
        defer { if isCurrent(generation) { busy = false } }
        do {
            let next = try await repository.save(orderID: orderID, fulfillment: fulfillment)
            guard isCurrent(generation) else { return }
            savedEditSnapshot = submittedSnapshot
            revision = next; message = "Dokumentiert · Revision \(next). Keine Produktion oder Zahlung ausgelöst."
            feedbackKind = .success
            busy = false
            guard !Task.isCancelled else { return }
            async let history: Void = refreshHistory()
            async let notification: Void = refreshNotificationStatus()
            _ = await (history, notification)
        } catch is CancellationError {
            guard isCurrent(generation) else { return }
            loaded = false
            message = "Speicherbestätigung unterbrochen. Deine Eingaben bleiben erhalten. Bitte zuerst den Serverstand neu laden; nicht erneut beim Lieferanten bestellen."
            feedbackKind = .information
        } catch {
            guard isCurrent(generation) else { return }
            if MerchOwnerAccessFailure.isDenied(error) { OwnerSessionContext.invalidate(); return }
            loaded = false
            if Task.isCancelled {
                message = "Speicherbestätigung unterbrochen. Deine Eingaben bleiben erhalten. Bitte zuerst den Serverstand neu laden; nicht erneut beim Lieferanten bestellen."
                feedbackKind = .information; return
            }
            if contextValid { message = "Nicht bestätigt: \(error.localizedDescription) Bitte zuerst neu laden."; feedbackKind = .error }
        }
    }

    func refreshNotificationStatus() async {
        guard !busy, !notificationBusy, sessionIsCurrent(), !Task.isCancelled else { return }
        let request = UUID(), generation = operationGeneration, requestedRevision = revision
        notificationRequestID = request
        notificationBusy = true
        defer { if notificationRequestID == request, isCurrent(generation) { notificationBusy = false } }
        do {
            let notification = try await repository.notificationStatus(orderID: orderID)
            guard notificationRequestID == request, isCurrent(generation), revision == requestedRevision else { return }
            if Task.isCancelled {
                notificationSummary = "Prüfung des Benachrichtigungsstatus unterbrochen. Bitte bei Bedarf erneut prüfen; es wurde keine Nachsendung ausgelöst."
                return
            }
            guard let notification else {
                notificationSummary = "Keine Benachrichtigung dokumentiert. Backend-/Zustellkonfiguration prüfen; keine automatische Nachsendung."; return
            }
            if notification.status == "processing" {
                notificationSummary = "Versand gestartet, Abschluss nicht bestätigt. Bei längerem Stillstand Zustellung manuell prüfen, nicht blind erneut senden."
            } else {
                let email = notification.email
                let push = notification.push
                notificationSummary = "E-Mail: \(Self.deliveryLabel(email)) · Push: \(Self.deliveryLabel(push)). Das ist ein Versandprotokoll, keine Lesebestätigung."
            }
        } catch is CancellationError {
            guard notificationRequestID == request, isCurrent(generation), revision == requestedRevision else { return }
            notificationSummary = "Prüfung des Benachrichtigungsstatus unterbrochen. Bitte bei Bedarf erneut prüfen; es wurde keine Nachsendung ausgelöst."
        } catch {
            guard notificationRequestID == request, isCurrent(generation), revision == requestedRevision else { return }
            if MerchOwnerAccessFailure.isDenied(error) { OwnerSessionContext.invalidate(); return }
            if Task.isCancelled {
                notificationSummary = "Prüfung des Benachrichtigungsstatus unterbrochen. Bitte bei Bedarf erneut prüfen; es wurde keine Nachsendung ausgelöst."
                return
            }
            notificationSummary = "Benachrichtigungsstatus nicht abrufbar. Backend/Rules und Verbindung prüfen."
        }
    }

    private static func deliveryLabel(_ value: String) -> String {
        switch value {
        case "sent": return "an Anbieter übergeben"
        case "partial": return "teilweise fehlgeschlagen"
        case "skipped_missing_smtp": return "Mailversand nicht eingerichtet"
        case "skipped_no_tokens": return "kein Push-Gerät hinterlegt"
        case "skipped_missing_owner": return "Empfänger nicht bestimmt"
        case "failed": return "fehlgeschlagen"
        default: return "ungeklärt"
        }
    }

    func refreshHistory() async {
        guard !busy, !historyBusy, sessionIsCurrent(), !Task.isCancelled else { return }
        let request = UUID(), generation = operationGeneration, requestedRevision = revision
        historyRequestID = request
        historyBusy = true
        historyMessage = nil
        defer { if historyRequestID == request, isCurrent(generation) { historyBusy = false } }
        do {
            let entries = try await repository.history(orderID: orderID)
            guard historyRequestID == request, isCurrent(generation), revision == requestedRevision else { return }
            if Task.isCancelled { historyMessage = "Historienabgleich unterbrochen. Angezeigte Einträge können veraltet sein."; return }
            history = entries
            if entries.count == 25 { historyMessage = "Die letzten 25 Änderungen. Ältere Revisionen bleiben gespeichert." }
        } catch is CancellationError {
            guard historyRequestID == request, isCurrent(generation), revision == requestedRevision else { return }
            historyMessage = "Historienabgleich unterbrochen. Angezeigte Einträge können veraltet sein."
        } catch {
            guard historyRequestID == request, isCurrent(generation), revision == requestedRevision else { return }
            if MerchOwnerAccessFailure.isDenied(error) { OwnerSessionContext.invalidate(); return }
            if Task.isCancelled { historyMessage = "Historienabgleich unterbrochen. Angezeigte Einträge können veraltet sein."; return }
            historyMessage = "Historie nicht aktualisiert: \(error.localizedDescription). Angezeigte Einträge können veraltet sein."
        }
    }
}
