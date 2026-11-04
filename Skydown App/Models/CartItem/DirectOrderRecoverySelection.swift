import Foundation
import CoreFoundation

/// Saved intent display/identity only, never current price or payment authority.
enum DirectOrderRecoverySelection {
    static func payload(_ intent: DirectOrderIntent) throws -> [String: Any] {
        guard let data = try JSONSerialization.jsonObject(with: intent.payload) as? [String: Any],
              let items = data["items"] as? [[String: Any]], !items.isEmpty, items.count <= 100 else {
            throw DirectOrderJournalFailure.conflictingIntent
        }
        for line in items {
            guard let quantity = line["quantity"] as? NSNumber, CFGetTypeID(quantity) != CFBooleanGetTypeID(),
                  quantity.doubleValue == Double(quantity.intValue), (1...10).contains(quantity.intValue),
                  let product = line["productId"] as? String, !product.isEmpty, !product.contains("/"),
                  let size = line["size"] as? String, !size.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
                throw DirectOrderJournalFailure.conflictingIntent
            }
        }
        return data
    }
    static func summary(_ intent: DirectOrderIntent) throws -> String {
        let data = try payload(intent)
        let items = (data["items"] as? [[String: Any]] ?? []).map {
            "\(($0["quantity"] as? NSNumber)?.intValue ?? 0) × \(($0["name"] as? String ?? "Piece").prefix(120))"
        }.joined(separator: "\n")
        let details = ["customerName", "customerEmail", "shippingAddress", "paymentMethod"].compactMap { key -> String? in
            guard let value = data[key] as? String, !value.isEmpty else { return nil }
            return String(value.prefix(1000))
        }.joined(separator: "\n")
        return details.isEmpty ? items : items + "\n\nGesicherte Angaben:\n" + details
    }
    static func matches(_ intent: DirectOrderIntent, cart: [CartItem]) throws -> Bool {
        let lines = try payload(intent)["items"] as? [[String: Any]] ?? []
        if cart.isEmpty { return true }
        guard lines.count == cart.count else { return false }
        var remaining = cart
        for line in lines {
            guard let index = remaining.firstIndex(where: {
                $0.item.id == line["productId"] as? String && $0.catalogVariantId == line["catalogVariantId"] as? String &&
                $0.size == line["size"] as? String && $0.color == line["color"] as? String &&
                $0.quantity == (line["quantity"] as? NSNumber)?.intValue
            }) else { return false }
            remaining.remove(at: index)
        }
        return remaining.isEmpty
    }
}
