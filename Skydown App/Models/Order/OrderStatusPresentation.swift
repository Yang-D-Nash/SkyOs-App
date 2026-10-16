import Foundation

extension String {
    func orderDetailValue() -> String? {
        let trimmed = trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? nil : trimmed
    }

    var orderStatusLabel: String {
        switch lowercased() {
        case "manual_preparing":
            return AppLocalized.text("orders.status.manual_preparing", fallback: "Preparing your order")
        case "manual_ordered":
            return AppLocalized.text("orders.status.manual_ordered", fallback: "Ordered from production partner")
        case "manual_shipped":
            return AppLocalized.text("orders.status.fulfilled", fallback: "Shipped")
        case "manual_completed":
            return AppLocalized.text("orders.card.completed", fallback: "Completed")
        case "pending":
            return AppLocalized.text("orders.status.pending", fallback: "Pending")
        case "open":
            return AppLocalized.text("orders.status.open", fallback: "Open")
        case "confirmed":
            return AppLocalized.text("orders.status.confirmed", fallback: "Confirmed")
        case "paid":
            return AppLocalized.text("orders.status.paid", fallback: "Paid")
        case "processing":
            return AppLocalized.text("orders.status.processing", fallback: "Processing")
        case "fulfilled":
            return AppLocalized.text("orders.status.fulfilled", fallback: "Shipped")
        case "unfulfilled":
            return AppLocalized.text("orders.status.unfulfilled", fallback: "Not shipped")
        case "success", "succeeded":
            return AppLocalized.text("orders.status.success", fallback: "Completed")
        case "failed":
            return AppLocalized.text("orders.status.failed", fallback: "Failed")
        case "expired":
            return AppLocalized.text("orders.status.expired", fallback: "Expired")
        case "canceled", "cancelled":
            return AppLocalized.text("orders.status.canceled", fallback: "Canceled")
        default:
            return replacingOccurrences(of: "_", with: " ").capitalized
        }
    }
}
