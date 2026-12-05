import SwiftUI

struct HomeSectionBanner: View {
    let title: String
    let subtitle: String
    let icon: String
    let colorScheme: ColorScheme
    let accent: Color

    var body: some View {
        HStack(spacing: SkydownLayout.stackSpacingPill) {
            ZStack {
                Circle().fill(accent.opacity(colorScheme == .dark ? 0.16 : 0.14))
                Image(systemName: icon).font(.caption.weight(.bold)).foregroundColor(accent)
            }
            .frame(width: 24, height: 24)
            VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingNano) {
                Text(title).font(.inter(.subheadline).weight(.bold)).foregroundColor(AppColors.text(for: colorScheme))
                Text(subtitle).font(.inter(.caption)).foregroundColor(AppColors.secondaryText(for: colorScheme))
            }
            Spacer()
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 8)
        .background(RoundedRectangle(cornerRadius: SkydownLayout.compactRadius, style: .continuous).fill(AppColors.secondaryBackground(for: colorScheme).opacity(0.72)))
        .overlay(RoundedRectangle(cornerRadius: SkydownLayout.compactRadius, style: .continuous).stroke(accent.opacity(0.14), lineWidth: 1))
    }
}

struct HomeLiveSignalSurface: View {
    let colorScheme: ColorScheme
    let hasTrackSignal: Bool
    let hasVideoSignal: Bool
    let trackName: String?
    let videoName: String?
    let aiUsageWarning: String?
    let agentRunning: Bool?
    let commerceHint: String?
    let syncPaused: Bool?
    let creatorLimitZone: Bool?
    let workflowWaiting: Bool?
    let recoverableError: String?
    let contentSignal: String?

    private var missingCount: Int { [hasTrackSignal, hasVideoSignal].filter { !$0 }.count }
    private var nowText: String {
        if hasTrackSignal, let trackName, !trackName.isEmpty {
            return String(
                format: AppLocalized.text("home.live.now.music", fallback: "Now: Music live - %@"),
                trackName
            )
        }
        if hasVideoSignal, let videoName, !videoName.isEmpty {
            return String(
                format: AppLocalized.text("home.live.now.visual", fallback: "Now: Visual live - %@"),
                videoName
            )
        }
        return AppLocalized.text("home.live.now.empty", fallback: "Now: No core signal live yet.")
    }
    private var nextText: String {
        if !hasTrackSignal {
            return AppLocalized.text("home.live.next.track", fallback: "Next: Finalize the music signal.")
        }
        if !hasVideoSignal {
            return AppLocalized.text("home.live.next.video", fallback: "Next: Finalize the video signal.")
        }
        return AppLocalized.text("home.live.next.focus", fallback: "Next: Keep focus and work directly in content.")
    }
    private var riskText: String? {
        guard missingCount > 0 else { return nil }
        return String(
            format: AppLocalized.text("home.live.risk", fallback: "Risk: %d core signal(s) missing right now."),
            missingCount
        )
    }
    private var federatedSignals: [String] {
        var signals: [String] = []
        if let aiUsageWarning, !aiUsageWarning.isEmpty { signals.append("AI: \(aiUsageWarning)") }
        if creatorLimitZone == true { signals.append("AI: Creator limit zone reached.") }
        if agentRunning == true { signals.append("AI: Agent currently running.") }
        if workflowWaiting == true { signals.append("AI: Workflow waiting for next step.") }
        if let commerceHint, !commerceHint.isEmpty { signals.append("Commerce: \(commerceHint)") }
        if syncPaused == true { signals.append("System: Sync currently paused.") }
        if let recoverableError, !recoverableError.isEmpty { signals.append("System: \(recoverableError)") }
        if let contentSignal, !contentSignal.isEmpty {
            signals.append(
                String(
                    format: AppLocalized.text("home.federated.content", fallback: "Content: %@"),
                    contentSignal
                )
            )
        }
        return signals
    }
    var body: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingDense) {
            Text(
                AppLocalized.text("home.status.signals", fallback: "Status / signals")
            )
                .font(.inter(.caption2).weight(.medium))
                .foregroundColor(AppColors.text(for: colorScheme).opacity(0.5))
            Text(nowText)
                .font(.inter(.footnote))
                .foregroundColor(AppColors.text(for: colorScheme).opacity(0.66))
            Text(nextText)
                .font(.inter(.footnote))
                .foregroundColor(AppColors.text(for: colorScheme).opacity(0.55))
            if let riskText {
                Text(riskText)
                    .font(.inter(.footnote))
                    .foregroundColor(AppColors.text(for: colorScheme).opacity(0.5))
            }
            ForEach(federatedSignals, id: \.self) { signal in
                Text(signal)
                    .font(.inter(.footnote))
                    .foregroundColor(AppColors.secondaryText(for: colorScheme).opacity(0.9))
            }
        }
        .padding(.vertical, 6)
        .padding(.horizontal, 2)
    }
}
