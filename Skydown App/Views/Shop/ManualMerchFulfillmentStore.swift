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
        invalidated = true; loaded = false; busy = false; historyBusy = false; notificationBusy = false
        revision = 0; status = "preparing"; currency = "EUR"
        supplierReference = ""; trackingNumber = ""; trackingURL = ""; shippingCarrier = ""
        production = ""; shipping = ""; other = ""; history = []; historyMessage = nil
        notificationSummary = "Konto oder Berechtigung geändert."
        savedEditSnapshot = nil; message = "Konto oder Berechtigung geändert. Ansicht schließen und neu öffnen."
        feedbackKind = .information
    }

    func load() async {
        guard !busy, contextValid, let uid = Auth.auth().currentUser?.uid, uid == sessionUID else { return }
        busy = true; loaded = false
        defer { busy = false }
        do {
            let data = try await repository.load(orderID: orderID)
            guard contextValid, Auth.auth().currentUser?.uid == uid else { return }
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
            await refreshHistory()
            await refreshNotificationStatus()
        } catch {
            guard contextValid else { return }
            if MerchOwnerAccessFailure.isDenied(error) { OwnerSessionContext.invalidate(); return }
            message = error.localizedDescription; feedbackKind = .error
        }
    }

    func save() async {
        guard loaded, !busy, contextValid, let uid = Auth.auth().currentUser?.uid, uid == sessionUID else { return }
        let costs: [Int?]
        do { costs = try [production, shipping, other].map(ManualFulfillmentCostInput.minorUnits) }
        catch { message = error.localizedDescription; feedbackKind = .error; return }
        let fulfillment = ManualMerchFulfillment(revision: revision, status: status,
            supplierReference: supplierReference, trackingNumber: trackingNumber, trackingURL: trackingURL, shippingCarrier: shippingCarrier,
            currency: currency, productionMinor: costs[0], shippingMinor: costs[1], otherMinor: costs[2])
        let submittedSnapshot = editSnapshot
        busy = true
        defer { busy = false }
        do {
            let next = try await repository.save(orderID: orderID, fulfillment: fulfillment)
            guard contextValid, Auth.auth().currentUser?.uid == uid else { return }
            savedEditSnapshot = submittedSnapshot
            revision = next; message = "Dokumentiert · Revision \(next). Keine Produktion oder Zahlung ausgelöst."
            feedbackKind = .success
            await refreshHistory()
        } catch {
            guard contextValid else { return }
            if MerchOwnerAccessFailure.isDenied(error) { OwnerSessionContext.invalidate(); return }
            loaded = false
            if contextValid { message = "Nicht bestätigt: \(error.localizedDescription) Bitte zuerst neu laden."; feedbackKind = .error }
        }
    }

    func refreshNotificationStatus() async {
        guard !notificationBusy, contextValid, let uid = Auth.auth().currentUser?.uid, uid == sessionUID else { return }
        notificationBusy = true
        defer { notificationBusy = false }
        do {
            let notification = try await repository.notificationStatus(orderID: orderID)
            guard contextValid, Auth.auth().currentUser?.uid == uid else { return }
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
        } catch {
            guard contextValid, Auth.auth().currentUser?.uid == uid else { return }
            if MerchOwnerAccessFailure.isDenied(error) { OwnerSessionContext.invalidate(); return }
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
        guard !historyBusy, contextValid, let uid = Auth.auth().currentUser?.uid, uid == sessionUID else { return }
        historyBusy = true
        historyMessage = nil
        defer { historyBusy = false }
        do {
            let entries = try await repository.history(orderID: orderID)
            guard contextValid, Auth.auth().currentUser?.uid == uid else { return }
            history = entries
            if entries.count == 25 { historyMessage = "Die letzten 25 Änderungen. Ältere Revisionen bleiben gespeichert." }
        } catch {
            guard contextValid, Auth.auth().currentUser?.uid == uid else { return }
            if MerchOwnerAccessFailure.isDenied(error) { OwnerSessionContext.invalidate(); return }
            historyMessage = "Historie nicht aktualisiert: \(error.localizedDescription). Angezeigte Einträge können veraltet sein."
        }
    }
}
