import Foundation

extension MerchCollectionSeed.Piece {
    /// Candidate combinations of reviewed model sizes and curated base colors.
    /// No live stock, supplier SKU, selling price or production approval is implied.
    func draftVariants(sizeGuide: MerchSizeGuide) -> [MerchandiseVariant] {
        guard sizeGuide.isValid else { return [] }
        return colorwayPlan.proposedColors.flatMap { color in
            sizeGuide.sizes.map { size in
                let suffix = Self.optionKey(color) + "-" + Self.optionKey(size)
                return MerchandiseVariant(
                    id: id + "-" + suffix,
                    title: color + " / " + size,
                    size: size,
                    color: color,
                    sku: sku + "-" + suffix.uppercased(),
                    price: 0,
                    currency: "EUR",
                    availableForSale: false
                )
            }
        }
    }

    private static func optionKey(_ value: String) -> String {
        value.folding(options: [.diacriticInsensitive], locale: Locale(identifier: "en_US_POSIX"))
            .lowercased()
            .replacingOccurrences(of: "[^a-z0-9]+", with: "-", options: .regularExpression)
    }
}
