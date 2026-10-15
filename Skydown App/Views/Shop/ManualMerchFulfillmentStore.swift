import Foundation
import Combine
import FirebaseAuth
import FirebaseFirestore
import FirebaseFunctions

@MainActor
final class ManualMerchFulfillmentStore: ObservableObject {
    struct HistoryEntry: Identifiable {
        let id: String
        let revision: Int
        let status: String
        let actor: String
        let date: Date?
        let reference: String
        let tracking: String
    }
    @Published private(set) var history: [HistoryEntry] = []
    @Published private(set) var historyMessage: String?
    @Published private(set) var historyBusy = false
    @Published private(set) var notificationSummary = "Benachrichtigungsstatus noch nicht geladen."
    let orderID: String
    @Published var revision = 0
    @Published var status = "preparing"
    @Published var supplierReference = ""
    @Published var trackingNumber = ""
    @Published var trackingURL = ""
    @Published var currency = "EUR"
    @Published var production = ""
    @Published var shipping = ""
    @Published var other = ""
    @Published var busy = false
    @Published var loaded = false
    @Published var message: String?
    @Published private(set) var savedEditSnapshot: [String]?
    private var editSnapshot: [String] {
        [status, supplierReference, trackingNumber, trackingURL, currency, production, shipping, other]
    }
    var hasUnsavedChanges: Bool { savedEditSnapshot.map { $0 != editSnapshot } ?? false }

    private let sessionUID: String?
    private var authListener: AuthStateDidChangeListenerHandle?
    private var invalidated = false

    init(orderID: String) {
        self.orderID = orderID
        sessionUID = Auth.auth().currentUser?.uid
        authListener = Auth.auth().addStateDidChangeListener { [weak self] _, user in
            let uid = user?.uid
            Task { @MainActor [weak self] in
                guard let self, uid != self.sessionUID else { return }
                self.invalidated = true
                self.loaded = false
                self.supplierReference = ""
                self.trackingNumber = ""
                self.trackingURL = ""
                self.production = ""
                self.shipping = ""
                self.other = ""
                self.history = []
                self.historyMessage = nil
                self.notificationSummary = "Konto geändert."
                self.savedEditSnapshot = nil
                self.message = "Konto geändert. Ansicht schließen und neu öffnen."
            }
        }
    }

    deinit {
        if let authListener { Auth.auth().removeStateDidChangeListener(authListener) }
    }

    func load() async {
        guard !busy, !invalidated, let uid = Auth.auth().currentUser?.uid, uid == sessionUID else { return }
        busy = true; loaded = false
        defer { busy = false }
        do {
            let doc = try await Firestore.firestore().collection("manualMerchFulfillment").document(orderID).getDocument(source: .server)
            guard !invalidated, Auth.auth().currentUser?.uid == uid else { return }
            let data = doc.data() ?? [:]
            revision = (data["revision"] as? NSNumber)?.intValue ?? 0
            status = data["status"] as? String ?? "preparing"
            supplierReference = data["supplierReference"] as? String ?? ""
            trackingNumber = data["trackingNumber"] as? String ?? ""
            trackingURL = data["trackingURL"] as? String ?? ""
            currency = data["currency"] as? String ?? "EUR"
            func amount(_ field: String) -> String { (data[field] as? NSNumber).map { ($0.doubleValue / 100).adminDecimal } ?? "" }
            production = amount("productionMinor"); shipping = amount("shippingMinor"); other = amount("otherMinor")
            savedEditSnapshot = editSnapshot
            loaded = true; message = "Serverstand geladen · Revision \(revision)"
            await refreshHistory()
            await refreshNotificationStatus()
        } catch { if !invalidated { message = error.localizedDescription } }
    }

    func save() async {
        guard loaded, !busy, !invalidated, let uid = Auth.auth().currentUser?.uid, uid == sessionUID else { return }
        var payload: [String: Any] = ["orderId": orderID, "expectedRevision": revision, "status": status,
            "supplierReference": supplierReference, "trackingNumber": trackingNumber, "trackingURL": trackingURL, "currency": currency]
        for (key, raw) in [("productionMinor", production), ("shippingMinor", shipping), ("otherMinor", other)] {
            if raw.trimmedAdmin.isEmpty { payload[key] = NSNull(); continue }
            guard let value = raw.adminDouble, value.isFinite, value >= 0, value <= 1_000_000,
                  abs(value * 100 - (value * 100).rounded()) < 0.00001 else {
                message = "Kosten bitte mit höchstens zwei Nachkommastellen und ohne negative Beträge angeben."; return
            }
            payload[key] = Int((value * 100).rounded())
        }
        busy = true
        defer { busy = false }
        do {
            let result = try await Functions.functions(region: "us-central1").httpsCallable("saveManualMerchFulfillment").call(payload)
            guard !invalidated, Auth.auth().currentUser?.uid == uid else { return }
            guard let data = result.data as? [String: Any], data["saved"] as? Bool == true,
                  let next = (data["revision"] as? NSNumber)?.intValue else {
                loaded = false; message = "Antwort unklar. Vor erneutem Speichern neu laden."; return
            }
            savedEditSnapshot = editSnapshot
            revision = next; message = "Dokumentiert · Revision \(next). Keine Produktion oder Zahlung ausgelöst."
            await refreshHistory()
        } catch {
            loaded = false
            if !invalidated { message = "Nicht bestätigt: \(error.localizedDescription) Bitte zuerst neu laden." }
        }
    }

    func refreshNotificationStatus() async {
        guard !invalidated, let uid = Auth.auth().currentUser?.uid, uid == sessionUID else { return }
        do {
            let doc = try await Firestore.firestore().collection("orderAdminNotifications").document(orderID).getDocument(source: .server)
            guard !invalidated, Auth.auth().currentUser?.uid == uid else { return }
            guard let data = doc.data() else {
                notificationSummary = "Keine Benachrichtigung dokumentiert. Backend-/Zustellkonfiguration prüfen; keine automatische Nachsendung."; return
            }
            let state = data["status"] as? String ?? "unknown"
            if state == "processing" {
                notificationSummary = "Versand gestartet, Abschluss nicht bestätigt. Bei längerem Stillstand Zustellung manuell prüfen, nicht blind erneut senden."
            } else {
                let email = data["adminEmailNotificationStatus"] as? String ?? "unknown"
                let push = data["adminPushNotificationStatus"] as? String ?? "unknown"
                notificationSummary = "E-Mail: \(Self.deliveryLabel(email)) · Push: \(Self.deliveryLabel(push)). Das ist ein Versandprotokoll, keine Lesebestätigung."
            }
        } catch {
            guard !invalidated, Auth.auth().currentUser?.uid == uid else { return }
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
        guard !historyBusy, !invalidated, let uid = Auth.auth().currentUser?.uid, uid == sessionUID else { return }
        historyBusy = true
        historyMessage = nil
        defer { historyBusy = false }
        do {
            let snapshot = try await Firestore.firestore().collection("manualMerchFulfillment").document(orderID)
                .collection("history").order(by: "revision", descending: true).limit(to: 25).getDocuments(source: .server)
            guard !invalidated, Auth.auth().currentUser?.uid == uid else { return }
            history = snapshot.documents.map { document in
                let data = document.data()
                return HistoryEntry(id: document.documentID,
                    revision: (data["revision"] as? NSNumber)?.intValue ?? 0,
                    status: data["status"] as? String ?? "unknown",
                    actor: data["updatedBy"] as? String ?? "Unbekannt",
                    date: (data["updatedAt"] as? Timestamp)?.dateValue(),
                    reference: data["supplierReference"] as? String ?? "",
                    tracking: data["trackingNumber"] as? String ?? "")
            }
            if snapshot.documents.count == 25 { historyMessage = "Die letzten 25 Änderungen. Ältere Revisionen bleiben gespeichert." }
        } catch {
            guard !invalidated, Auth.auth().currentUser?.uid == uid else { return }
            historyMessage = "Historie nicht aktualisiert: \(error.localizedDescription). Angezeigte Einträge können veraltet sein."
        }
    }
}
