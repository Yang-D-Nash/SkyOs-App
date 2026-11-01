import Foundation

@main struct OwnerSessionContextChecks {
    @MainActor static func main() {
        let opening = OwnerSessionContext.revision
        var resets = 0
        let observer = OwnerSessionContext.observe { resets += 1 }
        OwnerSessionContext.invalidate()
        precondition(resets == 1 && OwnerSessionContext.revision != opening)
        let revoked = OwnerSessionContext.revision
        OwnerSessionContext.invalidate()
        precondition(resets == 2 && OwnerSessionContext.revision != opening && OwnerSessionContext.revision != revoked)
        NotificationCenter.default.removeObserver(observer)
        OwnerSessionContext.invalidate()
        precondition(resets == 2)
        print("Production owner context: synchronous reset notification, irreversible old revision across revoke/restore, observer cleanup passed. No Auth SDK or editor integration proof.")
    }
}
