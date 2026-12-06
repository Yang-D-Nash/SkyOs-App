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

/// Remaining quota as a ring: full = everything left. Colour shifts with the server warning level.
struct AIUsageRing: View {
    let fraction: Double
    let warningLevel: String
    let colorScheme: ColorScheme
    var size: CGFloat = 18
    var lineWidth: CGFloat = 3
    var showsPercent = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var tint: Color {
        switch warningLevel {
        case "critical": return AppColors.error(for: colorScheme)
        case "high": return AppColors.accentHighlight(for: colorScheme)
        default: return AppColors.accent(for: colorScheme)
        }
    }

    var body: some View {
        ZStack {
            Circle().stroke(AppColors.secondaryText(for: colorScheme).opacity(0.18), lineWidth: lineWidth)
            Circle().trim(from: 0, to: fraction)
                .stroke(tint, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .rotationEffect(.degrees(-90))
            if showsPercent {
                Text("\(Int((fraction * 100).rounded(.down))) %")
                    .font(.system(size: size * 0.24, weight: .bold).monospacedDigit())
                    .foregroundStyle(AppColors.text(for: colorScheme))
                    .lineLimit(1).minimumScaleFactor(0.6)
            }
        }
        .frame(width: size, height: size)
        .animation(reduceMotion ? nil : .spring(response: 0.6, dampingFraction: 0.85), value: fraction)
        .accessibilityHidden(true)
    }
}
