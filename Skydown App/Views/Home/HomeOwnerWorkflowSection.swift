import SwiftUI

struct HomeOwnerWorkflowSection: View {
    let colorScheme: ColorScheme
    let onRequestFounderBriefing: (FounderBriefingMode) -> Void
    let founderBriefingModeInFlight: FounderBriefingMode?
    let founderBriefingFeedbackMessage: String?
    let founderBriefingFeedbackStyle: FounderBriefingFeedbackStyle

    var body: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingMicro) {
            Text(AppLocalized.text("home.owner.workflows.title", fallback: "Founder briefing"))
                .font(.caption.weight(.semibold))
                .foregroundColor(.secondary)
            Text(AppLocalized.text(
                "home.owner.workflows.subtitle",
                fallback: "Readable intelligence from live data - for you or a group."
            ))
                .font(.caption2)
                .foregroundColor(AppColors.text(for: colorScheme).opacity(0.55))
                .fixedSize(horizontal: false, vertical: true)

            if founderBriefingModeInFlight != nil {
                HStack(spacing: 6) {
                    SkydownPremiumCircularProgress(
                        tint: AppColors.accentMystic(for: colorScheme),
                        colorScheme: colorScheme,
                        scale: 0.62
                    )
                    Text(AppLocalized.text("home.owner.founder.progress", fallback: "Composing your intelligence briefing…"))
                        .font(.caption2.weight(.semibold))
                        .foregroundColor(AppColors.accentMystic(for: colorScheme))
                }
            } else if let founderBriefingFeedbackMessage {
                Text(founderBriefingFeedbackMessage)
                    .font(.caption2.weight(.semibold))
                    .foregroundColor(
                        founderBriefingFeedbackStyle == .error ?
                            AppColors.error(for: colorScheme) :
                            AppColors.accentMystic(for: colorScheme)
                    )
            }

            SkydownActionGroup {
                HomeQuickActionButton(
                    title: founderBriefingModeInFlight == .privateBriefing ?
                        AppLocalized.text("home.owner.founder.creating", fallback: "Composing…") :
                        AppLocalized.text("home.owner.workflows.private_analysis", fallback: "Me"),
                    systemImage: "person.crop.circle",
                    colorScheme: colorScheme,
                    isLoading: founderBriefingModeInFlight == .privateBriefing,
                    isDisabled: founderBriefingModeInFlight != nil,
                    onTap: {
                        onRequestFounderBriefing(.privateBriefing)
                    }
                )
                HomeQuickActionButton(
                    title: founderBriefingModeInFlight == .group ?
                        AppLocalized.text("home.owner.founder.creating", fallback: "Composing…") :
                        AppLocalized.text("home.owner.workflows.group_update", fallback: "Group"),
                    systemImage: "person.2",
                    colorScheme: colorScheme,
                    isLoading: founderBriefingModeInFlight == .group,
                    isDisabled: founderBriefingModeInFlight != nil,
                    onTap: {
                        onRequestFounderBriefing(.group)
                    }
                )
            }
        }
    }
}
