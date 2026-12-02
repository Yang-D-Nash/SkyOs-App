import Foundation

/// Presentation/admission only; only the server may grant a subscription entitlement.
enum MembershipFlowPolicy {
    static func mayPurchase(role: String?) -> Bool { role == "user" || role == "subadmin" }
    enum EntitlementDecision { case ignore, include, review }
    static func entitlementDecision(configured: Bool, verified: Bool, accountMatches: Bool, signed: Bool) -> EntitlementDecision {
        guard configured else { return .ignore }
        return verified && accountMatches && signed ? .include : .review
    }
    static func sameContext(_ lhs: String, _ rhs: String) -> Bool { lhs.utf16.elementsEqual(rhs.utf16) }
    static func hasMapping(_ ids: [String]) -> Bool {
        let values = ids.map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
        return !values.isEmpty && values.allSatisfy { !$0.isEmpty } && Set(values).count == values.count
    }
    static func canSell(enabled: Bool, ids: [String]) -> Bool { enabled && hasMapping(ids) }
    static func isActive(_ status: String) -> Bool { status.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() == "active" }
    static func purchaseMessage(status: String, plan: String?) -> String {
        switch status.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() {
        case "active": return "\(plan == "studio" ? "Studio" : plan == "creator" ? "Creator" : "Dein KI-Abo") wurde serverseitig bestätigt."
        case "pending": return "Der Kauf wartet noch auf Bestätigung. Dein bisheriger Zugang bleibt unverändert."
        case "inactive", "expired": return "Kauf erkannt, aber ohne bestätigte aktive Laufzeit."
        case "canceled", "cancelled": return "Kauf erkannt. Der Server meldet keine aktive Freigabe."
        default: return "Kauf übermittelt. Eine aktive Freigabe ist noch nicht bestätigt; Kontostatus prüfen."
        }
    }
    static func restoreMessage(statuses: [String]) -> String {
        if statuses.isEmpty { return "Keine passenden Storekäufe gefunden." }
        if statuses.contains(where: isActive) { return "Storekäufe wurden serverseitig abgeglichen." }
        if statuses.contains(where: { $0.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() == "pending" }) { return purchaseMessage(status: "pending", plan: nil) }
        return "Storestatus abgeglichen. Eine aktive Freigabe ist nicht bestätigt."
    }
    static func mayFinishReceipt(status: String) -> Bool { ["active", "inactive", "expired", "canceled", "cancelled"].contains(status.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()) }
}

/// One synchronous admission with an exact account/configuration lifetime. No account authority.
struct MembershipOperationGate {
    struct Ticket: Equatable { let context: String; let id: String }
    private(set) var active: Ticket?
    mutating func begin(context: String, id: String) -> Ticket? {
        guard !context.isEmpty, !id.isEmpty, active == nil else { return nil }
        let ticket = Ticket(context: context, id: id); active = ticket; return ticket
    }
    func accepts(_ ticket: Ticket, context: String) -> Bool { active == ticket && MembershipFlowPolicy.sameContext(ticket.context, context) }
    @discardableResult mutating func end(_ ticket: Ticket) -> Bool { guard active == ticket else { return false }; active = nil; return true }
    mutating func invalidate() { active = nil }
}
