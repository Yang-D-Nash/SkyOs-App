import Foundation

/// Restkontingent als eine verständliche Zeile (Owner 04.12.: gewichtete Tages-Credits statt Anfragen je Art).
enum AIUsageQuota {
    static let creditsUnit = "credits"

    static let unlimitedUnit = "unlimited"

    static func summary(remaining: Int, limit: Int, unit: String, period: String = "day", legacyWord: String) -> String {
        if unit == unlimitedUnit { return AppLocalized.text("ai.credits.unlimited", fallback: "Unlimited") }
        guard unit == creditsUnit else { return "\(remaining)/\(limit) \(legacyWord)" }
        if period == "month" {
            return String(format: AppLocalized.text("ai.credits.remaining_month_format",
                fallback: "%1$d of %2$d credits this month"), remaining, limit)
        }
        return String(format: AppLocalized.text("ai.credits.remaining_format", fallback: "%1$d of %2$d credits today"),
                      remaining, limit)
    }

    /// Hinweis vor teuren Aktionen, z. B. „Kostet 4 Credits“.
    static func costLabel(_ credits: Int) -> String {
        String(format: AppLocalized.text("ai.credits.cost_format", fallback: "Costs %d credits"), credits)
    }
}
