import Foundation

/// Local selection recovery only. Does not confirm payment or cancel a provider session.
enum CartCheckoutRecovery {
    enum Failure: Error { case quantityLimit, changedVariant }

    static func restore(pending: [CartItem], alongside current: [CartItem]) throws -> [CartItem] {
        var result = current
        for item in pending {
            guard (1...10).contains(item.quantity) else { throw Failure.quantityLimit }
            if let index = result.firstIndex(where: { sameSelection($0, item) }) {
                guard result[index].sku == item.sku,
                      result[index].effectiveUnitPrice == item.effectiveUnitPrice,
                      result[index].item.currency == item.item.currency else { throw Failure.changedVariant }
                guard (1...10).contains(result[index].quantity),
                      item.quantity <= 10 - result[index].quantity else { throw Failure.quantityLimit }
                result[index].quantity += item.quantity
            } else {
                result.append(item)
            }
        }
        return result
    }

    private static func sameSelection(_ left: CartItem, _ right: CartItem) -> Bool {
        guard let productID = left.item.id, !productID.isEmpty else { return left.id == right.id }
        return productID == right.item.id && left.catalogVariantId == right.catalogVariantId &&
            left.size == right.size && left.color?.lowercased() == right.color?.lowercased()
    }
}
