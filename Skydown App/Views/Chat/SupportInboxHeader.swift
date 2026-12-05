import SwiftUI

struct SupportInboxHeader: View {
    let queue: Bool
    let assigned: Bool
    let compact: Bool
    @Environment(\.colorScheme) private var scheme
    private var title: String {
        queue ? AppLocalized.text("support.inbox.queue", fallback: "Support inbox")
            : assigned ? AppLocalized.text("support.inbox.assigned", fallback: "Assigned to me")
            : AppLocalized.text("support.inbox.contact", fallback: "Contact & support")
    }
    var body: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingCompact) {
            SkydownCinemaHorizon(colorScheme: scheme, world: queue || assigned ? .administration : .connection)
            SkydownWorkspaceHeader(section: AppLocalized.text("support.app_support_request_sheet.support", fallback: "Support"), title: title,
                message: compact ? AppLocalized.text("support.inbox.compact", fallback: "Latest 30 requests · refresh to update. A request does not guarantee immediate live assistance.")
                    : queue || assigned ? AppLocalized.text("support.inbox.team_body", fallback: "Review and respond to support requests. Private user chats are not accessible here.")
                    : AppLocalized.text("support.inbox.contact_body", fallback: "Tell us what you need. You can request live assistance; we will confirm when someone can help."),
                colorScheme: scheme, world: queue || assigned ? .administration : .connection)
        }
    }
}
