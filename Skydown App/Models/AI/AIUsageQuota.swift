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

    /// Remaining share 0…1 for the usage ring; nil when unlimited or no limit is known (no invented progress).
    static func remainingFraction(remaining: Int, limit: Int, unit: String) -> Double? {
        guard unit != unlimitedUnit, limit > 0 else { return nil }
        return max(0, min(1, Double(remaining) / Double(limit)))
    }

    /// Whole percent, rounded down so "100 %" only shows when nothing is used.
    static func remainingPercent(remaining: Int, limit: Int, unit: String) -> Int? {
        remainingFraction(remaining: remaining, limit: limit, unit: unit).map { Int(($0 * 100).rounded(.down)) }
    }

    /// Hinweis vor teuren Aktionen, z. B. „Kostet 4 Credits“.
    static func costLabel(_ credits: Int) -> String {
        String(format: AppLocalized.text("ai.credits.cost_format", fallback: "Costs %d credits"), credits)
    }
}

/// Skydown Godai: the five elements as AI tiers, ascending by plan (Owner-Entscheidung 06.12.2026).
/// Kū (空, sky/void) is the highest element and stays reserved for the owner.
enum AIGodaiTier: Int, CaseIterable {
    case chi, sui, ka, fu, ku

    static let systemName = "Skydown Godai"

    init(plan: UserQuotaPlan) {
        switch plan {
        case .free: self = .chi
        case .creator: self = .sui
        case .studio: self = .ka
        case .internalTeam: self = .fu
        case .ownerUnlimited: self = .ku
        }
    }

    var name: String {
        switch self {
        case .chi: return "Chi"
        case .sui: return "Sui"
        case .ka: return "Ka"
        case .fu: return "Fū"
        case .ku: return "Kū"
        }
    }

    var kanji: String {
        switch self {
        case .chi: return "地"
        case .sui: return "水"
        case .ka: return "火"
        case .fu: return "風"
        case .ku: return "空"
        }
    }
}
