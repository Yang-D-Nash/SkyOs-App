import Foundation

enum MerchCartAddFailure: Error, Equatable {
    case stateChanged, unavailable, quantityLimit, capacityLimit, storage, priceChanged
    case selection(String)
}

enum MerchCartAddState: Equatable {
    case idle, adding, added
    case failed(String)
}

struct MerchCartSelection {
    let size: String
    let color: String?
    let quantity: Int
}

/// Local selection only. Checkout still revalidates price, availability and payment server-side.
enum MerchCartAddition {
    static func prepare(items: [CartItem], item: MerchandiseItem,
                        selection: MerchCartSelection) -> Result<[CartItem], MerchCartAddFailure> {
        guard item.available, item.availableForSale, !item.isArchived else { return .failure(.unavailable) }
        guard (1...10).contains(selection.quantity) else { return .failure(.quantityLimit) }
        let size = selection.size.trimmingCharacters(in: .whitespacesAndNewlines)
        let color = selection.color?.trimmingCharacters(in: .whitespacesAndNewlines)
        let normalizedColor = color.flatMap { $0.isEmpty ? nil : $0 }
        guard !size.isEmpty else { return .failure(.unavailable) }
        let variant: MerchandiseVariant?
        do {
            variant = item.variants.isEmpty ? nil : try MerchandiseVariantResolver.resolveVariant(
                for: item, size: size, color: normalizedColor)
        } catch { return .failure(.selection(error.localizedDescription)) }
        let price = variant?.price ?? item.price
        let currency = (variant?.currency ?? item.currency).trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        guard price.isFinite, price > 0, (price * Double(selection.quantity)).isFinite,
              currency == item.currency.trimmingCharacters(in: .whitespacesAndNewlines).uppercased() else {
            return .failure(.unavailable)
        }
        var updated = items
        if let index = updated.firstIndex(where: {
            $0.item.id == item.id && $0.catalogVariantId == variant?.id &&
                $0.size.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() == size.lowercased() &&
                $0.color?.lowercased() == normalizedColor?.lowercased()
        }) {
            guard updated[index].effectiveUnitPrice == price,
                  updated[index].item.currency.trimmingCharacters(in: .whitespacesAndNewlines).uppercased() == currency else {
                return .failure(.priceChanged)
            }
            guard (1...10).contains(updated[index].quantity), updated[index].quantity <= 10 - selection.quantity else {
                return .failure(.quantityLimit)
            }
            guard (price * Double(updated[index].quantity + selection.quantity)).isFinite else { return .failure(.unavailable) }
            updated[index].quantity += selection.quantity
        } else {
            guard updated.count < 100 else { return .failure(.capacityLimit) }
            updated.append(CartItem(item: item, size: size, color: normalizedColor, quantity: selection.quantity,
                shopifyVariantId: variant?.shopifyVariantId, sku: variant?.sku, unitPrice: variant?.price,
                catalogVariantId: variant?.id))
        }
        return .success(updated)
    }
}
