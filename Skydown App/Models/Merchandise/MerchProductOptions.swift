import Foundation

/// Buyer presentation only. A preview, known price or image never authorizes a purchase.
enum MerchProductOptions {
    static func colors(for item: MerchandiseItem) -> [String] {
        MerchandiseVariantResolver.availableColors(for: item, size: nil, includeUnavailable: true)
    }

    static func sizes(for item: MerchandiseItem, color: String) -> [String] {
        MerchandiseVariantResolver.availableSizes(for: item, color: normalized(color), includeUnavailable: true)
    }

    /// Preserve the actual choice through label casing changes, never substitute another option.
    static func retained(_ value: String, in options: [String]) -> String {
        guard let key = normalized(value) else { return "" }
        return options.first { normalized($0) == key } ?? ""
    }

    static func preview(for item: MerchandiseItem, size: String, color: String) -> MerchandiseVariant? {
        try? MerchandiseVariantResolver.resolveVariant(for: item, size: size, color: normalized(color),
            requiresAvailability: false)
    }

    static func colorImages(for item: MerchandiseItem, size: String, color: String) -> [String] {
        let matching = item.variants.filter { !$0.id.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
            normalized($0.color) == normalized(color) }
        let candidates = matching.filter { normalized($0.size) == normalized(size) } + matching
        for variant in candidates {
            let images = validatedImages(variant.imageURLs ?? [])
            if !images.isEmpty { return images }
        }
        return []
    }

    static func genericImages(for item: MerchandiseItem) -> [String] {
        validatedImages([item.customImageOverride] + item.imageURLs)
    }

    /// Recheck the displayed purchase source against existing loaded data, not a new server read.
    static func samePurchaseSource(_ shown: MerchandiseItem, _ current: MerchandiseItem) -> Bool {
        guard let id = shown.id, !id.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
              id == current.id else { return false }
        return shown.price == current.price && normalized(shown.currency) == normalized(current.currency) &&
            shown.available == current.available && shown.availableForSale == current.availableForSale &&
            shown.isArchived == current.isArchived && shown.isVisibleInApp == current.isVisibleInApp &&
            shown.variants == current.variants
    }

    private static func normalized(_ value: String?) -> String? {
        guard let value = value?.trimmingCharacters(in: .whitespacesAndNewlines), !value.isEmpty else { return nil }
        return value.lowercased()
    }

    private static func validatedImages(_ values: [String]) -> [String] {
        var seen = Set<String>()
        return Array(values.compactMap { value -> String? in
            let value = value.trimmingCharacters(in: .whitespacesAndNewlines)
            guard let url = URL(string: value), url.scheme?.lowercased() == "https",
                  let host = url.host, !host.isEmpty, url.user == nil, url.password == nil,
                  seen.insert(value).inserted else { return nil }
            return value
        }.prefix(8))
    }
}
