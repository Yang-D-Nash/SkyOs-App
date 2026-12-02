import Foundation

enum MembershipBillingPeriod: String, CaseIterable, Codable, Hashable {
    case monthly, yearly
    var suffix: String { self == .yearly ? "/ Jahr" : "/ Monat" }
    func matches(unit: String, value: Int) -> Bool {
        self == .monthly ? unit == "month" && value == 1 : (unit == "year" && value == 1) || (unit == "month" && value == 12)
    }
}
struct MembershipOfferIdentity: Hashable {
    let plan: String
    let period: MembershipBillingPeriod
}
enum MembershipCatalogPolicy {
    static func validAppID(_ value: String) -> Bool {
        !value.isEmpty && value.utf8.allSatisfy { (48...57).contains($0) } && (Int64(value) ?? 0) > 0
    }
    static func uniqueIDs(_ ids: [String]) -> Bool { !ids.isEmpty && ids.allSatisfy { !$0.isEmpty } && Set(ids).count == ids.count }
    static func safeGroups(_ groups: [String]) -> Bool { !groups.isEmpty && groups.allSatisfy { !$0.isEmpty } && Set(groups).count == 1 }
}
