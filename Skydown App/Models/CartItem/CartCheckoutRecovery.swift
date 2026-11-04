import Foundation

/// Local selection recovery only. Does not confirm payment or cancel a provider session.
enum CartCheckoutRecovery {
    enum Failure: Error { case quantityLimit, changedVariant, capacityLimit, invalidSelection }

    static func restore(pending: [CartItem], alongside current: [CartItem]) throws -> [CartItem] {
        guard current.count <= 100, pending.count <= 100 else { throw Failure.capacityLimit }
        var result = current
        for item in pending {
            guard (1...10).contains(item.quantity) else { throw Failure.quantityLimit }
            guard item.effectiveUnitPrice.isFinite, item.effectiveUnitPrice >= 0,
                  (item.effectiveUnitPrice * Double(item.quantity)).isFinite else { throw Failure.invalidSelection }
            if let index = result.firstIndex(where: { sameSelection($0, item) }) {
                guard result[index].sku == item.sku,
                      result[index].effectiveUnitPrice == item.effectiveUnitPrice,
                      result[index].item.currency.trimmingCharacters(in: .whitespacesAndNewlines).uppercased() ==
                        item.item.currency.trimmingCharacters(in: .whitespacesAndNewlines).uppercased() else { throw Failure.changedVariant }
                guard (1...10).contains(result[index].quantity),
                      item.quantity <= 10 - result[index].quantity else { throw Failure.quantityLimit }
                let quantity = result[index].quantity + item.quantity
                guard (item.effectiveUnitPrice * Double(quantity)).isFinite else { throw Failure.invalidSelection }
                result[index].quantity = quantity
            } else {
                guard result.count < 100 else { throw Failure.capacityLimit }
                result.append(item)
            }
        }
        return result
    }

    private static func sameSelection(_ left: CartItem, _ right: CartItem) -> Bool {
        guard let productID = left.item.id, !productID.isEmpty else { return left.id == right.id }
        return productID == right.item.id && left.catalogVariantId == right.catalogVariantId &&
            normalized(left.size) == normalized(right.size) && normalized(left.color) == normalized(right.color)
    }

    private static func normalized(_ value: String?) -> String? {
        value?.trimmingCharacters(in: .whitespacesAndNewlines).lowercased().nilIfEmpty
    }
}

private extension String { var nilIfEmpty: String? { isEmpty ? nil : self } }
