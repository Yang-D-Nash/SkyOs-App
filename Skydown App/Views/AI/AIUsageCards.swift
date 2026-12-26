import SwiftUI

/// Exceptional server feedback stays visible; ordinary quota detail remains optional.
struct AIQuotaExceptionNotice: View {
    let usage: AIChatViewModel.RevenueUsageState
    let colorScheme: ColorScheme

    private var lines: [String] {
        let warning = usage.warningLevel == "critical"
            ? AppLocalized.text("ai.usage.warning.critical", fallback: "Quota is almost used up.")
            : usage.warningLevel == "high"
                ? AppLocalized.text("ai.usage.warning.high", fallback: "Usage is approaching the limit.") : ""
        let retry = usage.retryAfterSeconds > 0
            ? "\(AppLocalized.text("ai.retry_in", fallback: "Please retry in about")) \(usage.retryAfterSeconds)s." : ""
        guard !warning.isEmpty || !usage.userFacingReason.isEmpty || !retry.isEmpty || !usage.lowerCostOption.isEmpty else { return [] }
        return [warning, usage.userFacingReason, retry, usage.lowerCostOption, usage.resetHint]
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }.filter { !$0.isEmpty }
    }

    var body: some View {
        if !lines.isEmpty {
            Text(lines.joined(separator: "\n"))
                .font(.inter(.caption)).foregroundStyle(AppColors.text(for: colorScheme))
                .fixedSize(horizontal: false, vertical: true).textSelection(.enabled)
                .frame(maxWidth: .infinity, alignment: .leading).padding(10)
                .background(AppColors.accent(for: colorScheme).opacity(0.08), in: RoundedRectangle(cornerRadius: 12))
                .accessibilityIdentifier("ai.usage.exception")
        }
    }
}

struct AIRevenueUsageCard: View {
    let usage: AIChatViewModel.RevenueUsageState
    let colorScheme: ColorScheme

    var body: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingMicro) {
            HStack {
                Text("\(AppLocalized.text("ai.membership.current_plan", fallback: "Plan")): \(usage.planTitle)")
                    .font(.inter(.caption).weight(.bold))
                    .foregroundColor(AppColors.accentMystic(for: colorScheme))
                Spacer()
                Text(AIUsageQuota.summary(remaining: usage.remaining, limit: usage.limit, unit: usage.unit, period: usage.period,
                    legacyWord: AppLocalized.text("ai.membership.available", fallback: "available")))
                    .font(.inter(.caption2).weight(.bold))
                    .foregroundColor(AppColors.secondaryText(for: colorScheme))
            }

            if let fraction = AIUsageQuota.remainingFraction(remaining: usage.remaining, limit: usage.limit, unit: usage.unit) {
                HStack(spacing: 14) {
                    AIUsageRing(fraction: fraction, warningLevel: usage.warningLevel, colorScheme: colorScheme,
                        size: 64, lineWidth: 6, showsPercent: true)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("\(usage.remaining)")
                            .font(.inter(.title2).weight(.bold)).monospacedDigit()
                            .foregroundStyle(AppColors.text(for: colorScheme))
                        Text(AIUsageQuota.summary(remaining: usage.remaining, limit: usage.limit, unit: usage.unit, period: usage.period,
                            legacyWord: AppLocalized.text("ai.membership.available", fallback: "available")))
                            .font(.inter(.caption)).monospacedDigit()
                            .foregroundStyle(AppColors.secondaryText(for: colorScheme))
                            .lineLimit(1).minimumScaleFactor(0.8)
                    }
                }
                .accessibilityElement(children: .combine)
            }

            if usage.warningLevel != "ok" {
                Text(
                    usage.warningLevel == "critical"
                        ? AppLocalized.text("ai.usage.warning.critical", fallback: "Quota is almost used up.")
                        : AppLocalized.text("ai.usage.warning.high", fallback: "Usage is approaching the limit.")
                )
                    .font(.inter(.caption).weight(.semibold))
                    .foregroundColor(AppColors.secondaryText(for: colorScheme))
            }

            if !usage.userFacingReason.isEmpty {
                AIUsageReasonCard(reason: usage.userFacingReason, colorScheme: colorScheme)
            }

            if !usage.lowerCostOption.isEmpty {
                AILowerCostNotice(option: usage.lowerCostOption, colorScheme: colorScheme)
            }

            if usage.retryAfterSeconds > 0 {
                AIRetryNotice(retryAfterSeconds: usage.retryAfterSeconds, colorScheme: colorScheme)
            }

            if !usage.suggestedUpgrade.isEmpty {
                Text("\(AppLocalized.text("ai.membership.upgrade_hint", fallback: "Upgrade hint")): \(usage.suggestedUpgrade.uppercased())")
                    .font(.inter(.caption2).weight(.bold))
                    .foregroundColor(AppColors.accent(for: colorScheme))
            }

            if !usage.resetHint.isEmpty {
                Text(usage.resetHint)
                    .font(.inter(.caption2))
                    .foregroundColor(AppColors.secondaryText(for: colorScheme))
            }
        }
        .padding(12)
        .background(AppColors.secondaryBackground(for: colorScheme))
        .overlay(
            RoundedRectangle(cornerRadius: SkydownLayout.cardCornerRadius, style: .continuous)
                .stroke(AppColors.hairline(for: colorScheme), lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: SkydownLayout.cardCornerRadius, style: .continuous))
    }
}
