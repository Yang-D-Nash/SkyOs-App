import Foundation

extension Notification.Name {
    /// Posted only after server-confirmed account deletion. Object is the deleted UID.
    static let skydownAccountDeletionConfirmed = Notification.Name("skydown.accountDeletionConfirmed")
}
