import SwiftUI

/// A long request must not replace the message timeline. Status is not a live-availability claim.
struct SupportConversationSummary: View {
    let title: String
    let details: String
    let status: String
    @State private var expanded = false
    @Environment(\.colorScheme) private var scheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    private var statusText: String {
        switch status {
        case "in_progress": return AppLocalized.text("support.summary.active", fallback: "Support has taken the request. Refresh to load messages.")
        case "closed": return AppLocalized.text("support.summary.closed", fallback: "Request closed. You can still read the conversation.")
        case "requested", "assigned": return AppLocalized.text("support.summary.waiting", fallback: "Waiting for support. No live chat has started.")
        default: return AppLocalized.text("support.summary.unknown", fallback: "Status unconfirmed. Refresh to check.")
        }
    }
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title).font(.inter(.headline)).foregroundStyle(AppColors.text(for: scheme))
                .fixedSize(horizontal: false, vertical: true).accessibilityAddTraits(.isHeader)
            Text(statusText).font(.inter(.caption)).foregroundStyle(AppColors.secondaryText(for: scheme))
            DisclosureGroup(isExpanded: $expanded.animation(reduceMotion ? nil : SkydownMotion.statusTransition)) {
                ScrollView { Text(details).font(AppTypography.body).foregroundStyle(AppColors.text(for: scheme))
                    .textSelection(.enabled).frame(maxWidth: .infinity, alignment: .leading) }.frame(maxHeight: 160)
            } label: { Label(expanded ? AppLocalized.text("support.summary.hide", fallback: "Hide request") : AppLocalized.text("support.summary.show", fallback: "Show request"), systemImage: "text.alignleft").frame(minHeight: 44) }
        }
        .padding(16).skydownPanelSurface(colorScheme: scheme, cornerRadius: SkydownLayout.elevatedPanelRadius, appearance: .quiet)
    }
}
