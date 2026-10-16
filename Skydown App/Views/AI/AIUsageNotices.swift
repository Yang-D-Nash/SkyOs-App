import SwiftUI

// Shared AI/Agent presentation only: no quotas, timers, billing or provider execution.
struct AIUsageReasonCard: View {
    let reason: String
    let colorScheme: ColorScheme
    var body: some View {
        SkydownStatusCard(
            title: AppLocalized.text("ai.notice.access", fallback: "Access and usage"),
            message: reason, systemImage: "info.circle",
            accent: AppColors.accent(for: colorScheme), colorScheme: colorScheme
        )
    }
}

struct AILowerCostNotice: View {
    let option: String
    let colorScheme: ColorScheme
    var body: some View {
        SkydownStatusCard(
            title: AppLocalized.text("ai.notice.alternative", fallback: "Alternative"),
            message: option, systemImage: "arrow.triangle.branch",
            accent: AppColors.accentMystic(for: colorScheme), colorScheme: colorScheme
        )
    }
}

struct AIRetryNotice: View {
    let retryAfterSeconds: Int
    let colorScheme: ColorScheme
    var body: some View {
        SkydownStatusCard(
            title: AppLocalized.text("ai.notice.wait", fallback: "Please wait"),
            message: "\(AppLocalized.text("ai.retry_in", fallback: "Please retry in about")) \(retryAfterSeconds)s.",
            systemImage: "clock", accent: AppColors.accent(for: colorScheme), colorScheme: colorScheme
        )
    }
}
