import SwiftUI

/// Summary of an explicitly submitted report, never a private-chat browser.
struct ChatModerationReportCard: View {
    let reason: String
    let status: String
    let date: Date
    @Environment(\.colorScheme) private var scheme
    var body: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingCompact) {
            Label(status == "open" ? "Zu prüfen" : status == "resolved" ? "Bearbeitet" : "Status prüfen", systemImage: "shield.lefthalf.filled")
                .font(AppTypography.bodyCaption).foregroundStyle(AppColors.secondaryText(for: scheme))
            Text(reason).font(AppTypography.sectionHeadline).foregroundStyle(AppColors.text(for: scheme))
                .fixedSize(horizontal: false, vertical: true)
            Text(date, format: .dateTime).font(AppTypography.bodyCaption).foregroundStyle(AppColors.secondaryText(for: scheme))
            Text(AppLocalized.text("chat.chat_moderation_report_card.review_report", fallback: "Meldung prüfen")).font(AppTypography.primaryAction).foregroundStyle(AppColors.accent(for: scheme))
                .frame(minHeight: SkydownActionTokens.minimumTarget)
        }
        .frame(maxWidth: .infinity, alignment: .leading).padding(16)
        .skydownPanelSurface(colorScheme: scheme, appearance: .quiet)
    }
}
