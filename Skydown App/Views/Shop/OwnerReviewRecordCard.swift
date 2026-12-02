import SwiftUI

/// Value-only owner reading surface. No provider links, writes or delivery decisions.
struct OwnerReviewRecordCard: View {
    let record: OwnerReviewRecord
    let projectOutbox: Bool
    let date: Date?
    var due: Date? = nil
    var attempts: Int? = nil
    @Binding var expanded: Bool
    @Environment(\.colorScheme) private var scheme

    private func copy(_ key: String, _ fallback: String) -> String { AppLocalized.text(key, fallback: fallback) }
    private var unknown: String { copy("owner.review.unknown", "Not provided") }
    var body: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingCompact) {
            Label(copy("owner.review.read_only", "Read-only record"), systemImage: "lock.doc")
                .font(AppTypography.bodyCaption).foregroundStyle(AppColors.secondaryText(for: scheme))
            Text(projectOutbox ? copy("project.outbox.\(record.outboxToken)", "Review required")
                : record.text("eventType") ?? copy("owner.review.event_unknown", "Event type not provided"))
                .font(AppTypography.sectionHeadline).accessibilityAddTraits(.isHeader)
            if !projectOutbox {
                Text(copy("billing.review.reason.\(record.reasonToken)", "Review required")).font(AppTypography.bodyCaption)
                Text(record.mode == nil ? copy("billing.review.filter.unknown", "Unknown environment")
                    : copy("owner.review.mode.\(record.mode == true ? "live" : "test")", "Unknown environment"))
                    .font(AppTypography.bodyCaption).foregroundStyle(AppColors.secondaryText(for: scheme))
                metadata(copy("billing.review.field.status", "Review status"), record.text("status") ?? unknown)
            }
            if let date { Text(date, format: .dateTime).font(AppTypography.bodyCaption).foregroundStyle(.secondary) }
            if projectOutbox, let attempts {
                Text(String(format: copy("project.outbox.attempts", "%d transport attempts"), attempts)).font(AppTypography.bodyCaption)
            }
            SkydownDisclosureSection(title: copy("owner.review.details", "References and details"), systemImage: "doc.text.magnifyingglass",
                colorScheme: scheme, isExpanded: $expanded) {
                VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingCompact) {
                    metadata(copy("owner.review.record_reference", "Record reference"), record.id)
                    ForEach(projectOutbox ? OwnerReviewRecord.outboxFields : OwnerReviewRecord.billingFields, id: \.self) { key in
                        metadata(key == "requestId" ? copy("project.outbox.reference", "Request reference")
                            : copy("billing.review.field.\(key)", key), record.text(key) ?? unknown)
                    }
                    if !projectOutbox { metadata(copy("owner.review.raw_reason", "Original review reason"), record.text("reason") ?? unknown) }
                    if let due {
                        Text(copy("project.outbox.check_after", "Next processing check / lease deadline")).font(AppTypography.bodyCaption)
                        Text(due, format: .dateTime).font(AppTypography.bodyCaption)
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading).padding(16)
        .skydownPanelSurface(colorScheme: scheme, appearance: .quiet)
        .accessibilityIdentifier("\(projectOutbox ? "project.outbox" : "billing.review").entry.\(record.id)")
    }

    private func metadata(_ label: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(label).font(AppTypography.bodyCaption).foregroundStyle(AppColors.secondaryText(for: scheme))
            Text(value).font(AppTypography.bodyCaption.monospaced()).textSelection(.enabled)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}
