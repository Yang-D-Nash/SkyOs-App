import SwiftUI

/// Orientation only: does not infer delivery permission or unread totals.
struct NotificationInboxHeader: View {
    let compact: Bool
    @Environment(\.colorScheme) private var scheme
    var body: some View {
        if compact {
            SkydownScreenHeading(title: AppLocalized.text("notifications.inbox.title", fallback: "Notifications"), colorScheme: scheme)
                .padding(16)
        } else {
            SkydownWorldSectionHeader(colorScheme: scheme, section: "Inbox",
                title: AppLocalized.text("notifications.inbox.title", fallback: "Notifications"),
                message: AppLocalized.text("notifications.inbox.subtitle", fallback: "Chat, order and support updates in one place."),
                world: .connection) {
                EmptyView()
            }
        }
    }
}
