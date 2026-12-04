import Foundation

enum MembershipRecoveryPhase: String { case idle, checking, none, pending, unresolved, confirmed, review, retry }
/// `foreground` re-checks at most every 5 min while nothing is open; purchase/store events stay immediate.
enum MembershipRecoveryReason { case automatic, event, foreground, manual }
struct MembershipRecoveryContext: Equatable {
    let accountID: String
    let revision: String
    static func == (l: Self, r: Self) -> Bool { l.accountID.utf16.elementsEqual(r.accountID.utf16) && l.revision.utf16.elementsEqual(r.revision.utf16) }
}
struct MembershipRecoveryAdmission { let status: String; let provider: String; let productID: String }
struct MembershipRecoveryReceipt: Equatable { let productID: String; let proof: String; let binding: String?; let pending: Bool }
enum MembershipRecoveryIssue: Error { case review }
struct MembershipRecoveryConfirmation { let status: String; let provider: String?; let plan: String? }
struct MembershipRecoveryState: Equatable {
    var phase: MembershipRecoveryPhase = .idle
    var blocksPurchase: Bool { phase != .none }
    var title: String {
        switch phase {
        case .idle, .checking: return "Kaufstatus wird geprüft"
        case .none: return "Kein offener Kauf gefunden"
        case .pending: return "Bestätigung steht aus"
        case .unresolved: return "Offenen Kauf weiter prüfen"
        case .confirmed: return "Abo serverseitig bestätigt"
        case .review: return "Storekonto prüfen"
        case .retry: return "Status gerade nicht verfügbar"
        }
    }
    var message: String {
        switch phase {
        case .idle, .checking: return "Wir prüfen vorhandene Käufe. Es wird keine neue Zahlung gestartet."
        case .none: return "Kein offener Kaufstart sichtbar. Dein geprüfter Kontostatus bleibt maßgeblich."
        case .pending: return "Der Store meldet eine ausstehende Zahlung. Nach Bestätigung wird beim nächsten Öffnen erneut geprüft. Bitte nicht erneut kaufen."
        case .unresolved: return "Der Kaufstatus ist noch nicht eindeutig. Es wird kein weiterer Kauf gestartet. Status aktualisieren oder im ursprünglichen Store bzw. über Support prüfen."
        case .confirmed: return "Der Storebeleg wurde serverseitig abgeglichen. Deinen Zugang zeigt der aktualisierte Kontostatus."
        case .review: return "Kauf, Produkt oder Storekonto sind nicht eindeutig zugeordnet. Bitte ursprüngliches Konto oder Support prüfen; keine zweite Zahlung starten."
        case .retry: return "Verbindung oder Abgleich ist fehlgeschlagen. Dein bisheriger Zugang bleibt unverändert. Status erneut prüfen, nicht erneut bezahlen."
        }
    }
}

@MainActor protocol MembershipRecoveryServing {
    func inspect(accountID: String) async throws -> MembershipRecoveryAdmission?
    func owned() async throws -> [MembershipRecoveryReceipt]
    func sync(_ receipts: [MembershipRecoveryReceipt], accountID: String) async throws -> MembershipRecoveryConfirmation
    func refresh(context: MembershipRecoveryContext) async throws
}
