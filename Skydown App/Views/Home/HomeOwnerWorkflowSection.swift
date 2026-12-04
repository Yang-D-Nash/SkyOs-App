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
                .font(.inter(.caption).weight(.semibold))
                .foregroundColor(.secondary)
            Text(AppLocalized.text(
                "home.owner.workflows.subtitle",
                fallback: "Readable intelligence from live data - for you or a group."
            ))
                .font(.inter(.caption2))
                .foregroundColor(AppColors.text(for: colorScheme).opacity(0.55))
                .fixedSize(horizontal: false, vertical: true)

            if founderBriefingModeInFlight != nil {
                SkydownStatePanel(title: "Briefing wird vorbereitet",
                    message: "Noch ist kein neuer Bericht bestätigt. Bitte nicht doppelt anfordern.",
                    colorScheme: colorScheme, isLoading: true)
            } else if let founderBriefingFeedbackMessage {
                SkydownStatePanel(title: founderBriefingFeedbackStyle == .error ? "Briefing nicht bestätigt" : "Briefing-Hinweis",
                    message: founderBriefingFeedbackMessage + "\n\nEin Bericht ist eine Momentaufnahme. Prüfe Datum und Datenstatus vor dem Teilen.",
                    colorScheme: colorScheme, tone: founderBriefingFeedbackStyle == .error ? .error : .neutral)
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
