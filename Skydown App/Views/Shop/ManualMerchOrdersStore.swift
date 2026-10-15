import Foundation
import Combine
import FirebaseAuth
import FirebaseFirestore

@MainActor
final class ManualMerchOrdersStore: ObservableObject {
    struct Entry: Identifiable {
        let id: String
        let customer: String
        let address: String
        let items: [String]
        let payment: String
        let provider: String
        let fulfillment: String
        var fulfillmentLabel: String {
            switch fulfillment {
            case "manual_preparing": return "In Vorbereitung"
            case "manual_ordered": return "Bei PODpartner bestellt"
            case "manual_shipped": return "Versendet"
            case "manual_completed": return "Abgeschlossen"
            default: return fulfillment == "unknown" ? "Noch nicht dokumentiert" : fulfillment
            }
        }
    }
    @Published private(set) var entries: [Entry] = []
    @Published var search = ""
    @Published private(set) var hasMore = false
    @Published private(set) var isLoading = false
    @Published private(set) var errorMessage: String?
    private var lastDocument: DocumentSnapshot?
    private var authListener: AuthStateDidChangeListenerHandle?
    private var accountID: String?
    private var generation = UUID()

    init() {
        accountID = Auth.auth().currentUser?.uid
        authListener = Auth.auth().addStateDidChangeListener { [weak self] _, user in
            let uid = user?.uid
            Task { @MainActor [weak self] in
                guard let self, Auth.auth().currentUser?.uid == uid, self.accountID != uid else { return }
                self.accountID = uid
                self.generation = UUID()
                self.entries = []
                self.lastDocument = nil
                self.hasMore = false
                self.isLoading = false
                self.search = ""
                self.errorMessage = "Konto geändert. Bestellungen neu laden."
            }
        }
    }

    deinit {
        if let authListener { Auth.auth().removeStateDidChangeListener(authListener) }
    }
    var filteredEntries: [Entry] {
        let query = search.trimmingCharacters(in: .whitespacesAndNewlines)
        return entries.filter { query.isEmpty || $0.id.localizedStandardContains(query) || $0.customer.localizedStandardContains(query) }
    }

    func load(append: Bool = false) async {
        guard !isLoading else { return }
        guard let uid = Auth.auth().currentUser?.uid else {
            generation = UUID(); entries = []; lastDocument = nil; hasMore = false
            errorMessage = "Bitte anmelden."; return
        }
        if accountID != uid {
            accountID = uid; generation = UUID(); entries = []; lastDocument = nil; hasMore = false
        }
        let requestGeneration = generation
        isLoading = true
        errorMessage = nil
        defer { if generation == requestGeneration { isLoading = false } }
        do {
            var query: Query = Firestore.firestore().collection("orders")
                .order(by: "timestamp", descending: true)
                .order(by: FieldPath.documentID(), descending: true).limit(to: 50)
            if append, let lastDocument { query = query.start(afterDocument: lastDocument) }
            let snapshot = try await query.getDocuments(source: .server)
            guard generation == requestGeneration, Auth.auth().currentUser?.uid == uid else { return }
            let page = snapshot.documents.map { document in
                let data = document.data()
                let items = (data["items"] as? [[String: Any]] ?? []).map { item in
                    let quantity = (item["quantity"] as? NSNumber)?.intValue ?? 0
                    return "\(quantity) × \(item["name"] as? String ?? "Unbekanntes Piece") · \(item["size"] as? String ?? "–") · \(item["color"] as? String ?? "–") · SKU: \(item["sku"] as? String ?? "fehlt")"
                }
                let address = data["shippingAddressData"] as? [String: Any] ?? [:]
                let addressParts: [Any?] = [address["address1"], address["address2"],
                    [address["zip"] as? String ?? "", address["city"] as? String ?? ""].filter { !$0.isEmpty }.joined(separator: " "),
                    address["countryName"] ?? address["countryCode"]]
                let structured = addressParts.compactMap { $0 as? String }
                    .filter { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }.joined(separator: "\n")
                return Entry(id: document.documentID, customer: data["customerName"] as? String ?? "",
                             address: structured.isEmpty ? (data["shippingAddress"] as? String ?? "") : structured, items: items,
                             payment: data["paymentStatus"] as? String ?? "unknown",
                             provider: data["fulfillmentProvider"] as? String ?? "unknown",
                             fulfillment: data["fulfillmentStatus"] as? String ?? "unknown")
            }
            let existing = append ? entries : []
            let ids = Set(existing.map(\.id))
            entries = existing + page.filter { !ids.contains($0.id) }
            lastDocument = snapshot.documents.last
            hasMore = snapshot.documents.count == 50
        } catch {
            guard generation == requestGeneration, Auth.auth().currentUser?.uid == uid else { return }
            if !append { entries = []; lastDocument = nil; hasMore = false }
            errorMessage = error.localizedDescription
        }
    }
}
