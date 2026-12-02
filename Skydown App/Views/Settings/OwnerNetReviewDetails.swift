import SwiftUI

/// Private supplied values only; no monetary input, provider navigation or write authority.
struct OwnerNetReviewDetails: View {
    let review: OwnerNetReview
    @Environment(\.colorScheme) private var scheme
    @State private var details = false
    var body: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingCompact) {
            Text(review.reportMonth).font(AppTypography.sectionHeadline)
            Text(netCopy("not_bank", "Reported proceeds · not bank payout or profit")).font(AppTypography.bodyCaption)
            if review.status == "blocked" {
                SkydownStatePanel(title: netCopy("blocked", "Approval blocked"), message: reason, colorScheme: scheme, tone: .warning)
            } else {
                if review.status == "approved" { Label(netCopy("already", "Pool already approved"), systemImage: "checkmark.shield") }
                amount("net", "Reported EUR net", review.reportNetEurMicros)
                amount("reserve", "Report reserve", review.reserveEurMicros)
                amount("limit", "Pool limit", review.limitEurMicros)
                amount("allocated", "Already allocated", review.allocatedEurMicros)
                amount("remaining", "Not yet allocated", review.remainingEurMicros)
                Text(Date(timeIntervalSince1970: Double(review.reviewedAtMillis) / 1000), format: .dateTime)
                    .font(AppTypography.bodyCaption).foregroundStyle(.secondary)
                if let until = review.validUntilMillis {
                    Text(netCopy("new_until", "Source deadline for new allocations"))
                    Text(Date(timeIntervalSince1970: Double(until) / 1000), format: .dateTime).font(AppTypography.bodyCaption)
                }
            }
            DisclosureGroup(netCopy("details", "Products and source references"), isExpanded: $details) {
                VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingCompact) {
                    ForEach(review.products, id: \.productId) { row in
                        Text(row.productId).font(AppTypography.bodyCaption.monospaced()).textSelection(.enabled)
                        amount("net", "Reported EUR net", row.netEurMicros)
                        amount("limit", "Pool limit", row.limitEurMicros)
                        amount("allocated", "Already allocated", row.allocatedEurMicros)
                    }
                    Text(review.reportKey).font(AppTypography.bodyCaption.monospaced()).textSelection(.enabled)
                    if let revision = review.policyRevision { Text(revision).font(AppTypography.bodyCaption) }
                }
            }.frame(minHeight: SkydownActionTokens.minimumTarget)
        }
        .padding(16).skydownPanelSurface(colorScheme: scheme, appearance: .quiet)
        .id(review.reportKey)
    }
    private var reason: String {
        switch review.reason {
        case "source_too_old_or_invalid_date": return netCopy("reason_old", "This source is too old for new allocations or its fiscal date is invalid.")
        case "net_unavailable": return netCopy("reason_net", "Verified EUR net does not cover the required reserve.")
        case "fiscal_source_already_claimed": return netCopy("reason_claimed", "This fiscal source has already been used. Reconcile it instead of creating another pool.")
        case "policy_missing_or_unreviewed", "ai_policy_missing_or_unreviewed": return netCopy("reason_policy", "Financing or AI policy is missing, inactive or not reviewed.")
        default: return netCopy("reason_review", "The source or policy requires review. No funds are released.")
        }
    }
    private func amount(_ key: String, _ fallback: String, _ value: Int64?) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(netCopy(key, fallback)).font(AppTypography.bodyCaption).foregroundStyle(.secondary)
            Text(Self.money(value)).font(AppTypography.body.monospacedDigit()).textSelection(.enabled)
        }
    }
    static func money(_ value: Int64?) -> String {
        guard let value else { return netCopy("unknown", "Not available") }
        let f = NumberFormatter(); f.numberStyle = .currency; f.currencyCode = "EUR"; f.minimumFractionDigits = 2; f.maximumFractionDigits = 6
        return f.string(from: NSDecimalNumber(decimal: Decimal(value) / 1_000_000)) ?? netCopy("unknown", "Not available")
    }
}
