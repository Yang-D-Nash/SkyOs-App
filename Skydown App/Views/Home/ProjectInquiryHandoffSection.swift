import SwiftUI

/// Explicit user-controlled export, not a server submission or delivery receipt.
struct ProjectInquiryHandoffSection: View {
    let draft: ProjectInquiryDraft
    let serviceTitle: String
    let canShare: Bool

    private func copy(_ key: String, _ fallback: String) -> String {
        AppLocalized.text("project.handoff.\(key)", fallback: fallback)
    }

    private var message: String {
        let fields: [(String, String)] = [
            (copy("service", "Service"), serviceTitle),
            (copy("description", "Project"), draft.description),
            (copy("scope", "Scope"), draft.scope),
            (copy("timing", "Preferred timing"), draft.preferredTiming),
            (copy("budget", "Budget"), draft.budgetNote),
            (copy("name", "Name"), draft.name),
            (copy("email", "Email"), draft.email),
        ]
        return ([copy("subject", "Project inquiry · 22kydwn")] + fields.compactMap { title, value in
            let text = value.trimmingCharacters(in: .whitespacesAndNewlines)
            return text.isEmpty ? nil : "\(title):\n\(text)"
        }).joined(separator: "\n\n")
    }

    var body: some View {
        Section(copy("title", "Review and share")) {
            Text(copy("notice", "Choose the recipient in Mail, WhatsApp or another available app and confirm sending there. Opening the share menu does not send this inquiry, create a booking or confirm receipt."))
                .font(AppTypography.bodyCaption)
                .fixedSize(horizontal: false, vertical: true)
            if canShare {
                DisclosureGroup(copy("preview", "Review inquiry text")) {
                    Text(message)
                        .font(AppTypography.body)
                        .textSelection(.enabled)
                        .fixedSize(horizontal: false, vertical: true)
                }
                ShareLink(item: message, subject: Text(copy("subject", "Project inquiry · 22kydwn"))) {
                    Label(copy("share", "Choose app and recipient"), systemImage: "square.and.arrow.up")
                        .frame(minHeight: SkydownLayout.minimumTouchTarget)
                }
                .accessibilityIdentifier("project.draft.share")
            } else {
                Text(copy("unavailable", "Add a project description within the field limits to share an editable draft. Locked or unconfirmed submissions cannot be shared again here."))
                    .font(AppTypography.bodyCaption)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}
