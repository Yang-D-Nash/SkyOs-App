import Foundation

/// Local editor comparison only; not a profile revision, entitlement or permission grant.
enum SettingsManagedUserSnapshot {
    static func signature(_ user: User) -> String {
        [
            user.resolvedRole.rawValue,
            user.resolvedQuotaPlan.rawValue,
            String(user.aiAccessEnabled),
            String(max(1, user.aiTextRequestsPerDay)),
            String(max(1, user.aiVisualRequestsPerDay)),
            String(max(1, user.aiAgentRequestsPerDay)),
            String(user.resolvedAIHistoryRetentionDays),
            String(user.canManageMusicCatalog),
            String(user.canManageVideoCatalog),
            String(user.canModerateProfiles),
        ].joined(separator: "|")
    }
}
