import Foundation

private struct ShopFixture: Decodable {
    let schemaVersion: Int
    let optionCases: [OptionCase]
    let purchaseCases: [PurchaseCase]
    let cartCases: [CartCase]
}
private struct ItemSpec: Decodable {
    let id: String?
    let name: String
    let price: Double
    let description: String
    let imageURLs: [String]
    let available: Bool
    let currency: String
    let availableForSale: Bool
    let isArchived: Bool
    let isVisibleInApp: Bool
    let customImageOverride: String
    let customBadge: String?
    let categoryId: String?
    let featured: Bool?
    let sortOrder: Int?
    let variants: [VariantSpec]

    var actual: MerchandiseItem {
        MerchandiseItem(id: id, name: name, price: price, description: description, imageURLs: imageURLs,
            available: available, currency: currency, availableForSale: availableForSale,
            variants: variants.map(\.actual), isVisibleInApp: isVisibleInApp, featured: featured ?? false,
            sortOrder: sortOrder ?? 0, customBadge: customBadge ?? "", customImageOverride: customImageOverride,
            categoryId: categoryId ?? "", isArchived: isArchived)
    }
}
private struct VariantSpec: Decodable {
    let id: String
    let size: String?
    let color: String?
    let price: Double
    let currency: String
    let availableForSale: Bool
    let imageURLs: [String]
    var actual: MerchandiseVariant {
        MerchandiseVariant(id: id, size: size, color: color, price: price, currency: currency,
            availableForSale: availableForSale, imageURLs: imageURLs)
    }
}
private struct OptionCase: Decodable {
    let id: String
    let item: ItemSpec
    let size: String
    let color: String
    let expected: OptionExpectation
}
private struct OptionExpectation: Decodable {
    let colors: [String]
    let sizes: [String]
    let retainedColor: String
    let retainedSize: String
    let previewID: String?
    let previewPrice: Double?
    let previewCurrency: String?
    let previewAvailable: Bool?
    let colorImages: [String]
    let genericImages: [String]
}
private struct PurchaseCase: Decodable {
    let id: String
    let shown: ItemSpec
    let current: ItemSpec
    let expected: Bool
}
private struct CartCase: Decodable {
    let id: String
    let oldItem: ItemSpec
    let currentItem: ItemSpec
    let oldUnitPrice: Double?
    let initiallyEmpty: Bool?
    let size: String
    let color: String
    let quantity: Int
    let addQuantity: Int
    let expected: String
}

@main private struct MerchProductOptionsChecks {
    private static var assertions = 0
    private static func check(_ value: @autoclosure () -> Bool, _ context: String) {
        precondition(value(), context)
        assertions += 1
    }

    static func main() throws {
        let path = CommandLine.arguments.dropFirst().first ?? "scripts/tests/fixtures/merch-product-options.json"
        let bytes = try Data(contentsOf: URL(fileURLWithPath: path))
        let fixture = try JSONDecoder().decode(ShopFixture.self, from: bytes)
        check(fixture.schemaVersion == 1, "Shared fixture schema")
        check(fixture.optionCases.count == 13 && fixture.purchaseCases.count == 17 && fixture.cartCases.count == 9,
            "Run every shared option, purchase-source and cart case")
        for test in fixture.optionCases { checkOptions(test) }
        for test in fixture.purchaseCases {
            check(MerchProductOptions.samePurchaseSource(test.shown.actual, test.current.actual) == test.expected,
                test.id + "/purchase-source")
        }
        for test in fixture.cartCases { checkCart(test) }
        let finalBytes = try Data(contentsOf: URL(fileURLWithPath: path))
        check(bytes == finalBytes, "Shared fixture remains untouched")
        print("PASS: actual product options/resolver/cart policies, 13 option +17 source +9 cart cases / \(assertions) assertions. Compile-only Firestore DocumentID shim, no SDK, provider, storage, account or payment IO.")
    }

    private static func checkOptions(_ test: OptionCase) {
        let item = test.item.actual, expected = test.expected
        let colors = MerchProductOptions.colors(for: item)
        let sizes = MerchProductOptions.sizes(for: item, color: test.color)
        let preview = MerchProductOptions.preview(for: item, size: test.size, color: test.color)
        check(colors == expected.colors, test.id + "/colors")
        check(sizes == expected.sizes, test.id + "/sizes")
        check(MerchProductOptions.retained(test.color, in: colors) == expected.retainedColor, test.id + "/retained-color")
        check(MerchProductOptions.retained(test.size, in: sizes) == expected.retainedSize, test.id + "/retained-size")
        check(preview?.id == expected.previewID, test.id + "/exact-preview-id")
        check(preview?.price == expected.previewPrice, test.id + "/exact-preview-price")
        check(preview?.currency == expected.previewCurrency, test.id + "/preview-currency")
        check(preview?.availableForSale == expected.previewAvailable, test.id + "/preview-availability")
        check(MerchProductOptions.colorImages(for: item, size: test.size, color: test.color) == expected.colorImages,
            test.id + "/same-color-images")
        check(MerchProductOptions.genericImages(for: item) == expected.genericImages, test.id + "/generic-images")
    }

    private static func checkCart(_ test: CartCase) {
        let old = test.oldItem.actual, current = test.currentItem.actual
        let line = CartItem(item: old, size: test.size, color: test.color, quantity: test.quantity,
            shopifyVariantId: nil, sku: nil, unitPrice: test.oldUnitPrice, catalogVariantId: old.variants.first?.id)
        let original = test.initiallyEmpty == true ? [] : [line]
        let result = MerchCartAddition.prepare(items: original, item: current,
            selection: MerchCartSelection(size: test.size, color: test.color, quantity: test.addQuantity))
        switch (test.expected, result) {
        case ("priceChanged", .failure(let failure)):
            check(failure == .priceChanged, test.id + "/typed-price-change-blocker")
        case ("blocked", .failure):
            check(true, test.id + "/nonfinite-total-blocked")
        case ("added", .success(let updated)):
            check(updated.count == 1 && updated[0].quantity == test.addQuantity, test.id + "/finite-single-line-added")
            check(updated[0].effectiveUnitPrice == current.variants[0].price, test.id + "/no-silent-price-scaling")
        case ("merged", .success(let updated)):
            check(updated.count == 1, test.id + "/single-line")
            check(updated[0].quantity == test.quantity + test.addQuantity, test.id + "/merged-quantity")
            check(updated[0].id == line.id, test.id + "/original-line-id")
            check(updated[0].effectiveUnitPrice == line.effectiveUnitPrice, test.id + "/no-silent-reprice")
        default: preconditionFailure(test.id + "/unexpected cart outcome")
        }
        if test.initiallyEmpty == true {
            check(original.isEmpty, test.id + "/empty-input-unchanged")
            return
        }
        check(original[0].quantity == test.quantity && original[0].id == line.id, test.id + "/input-identity-quantity-unchanged")
        check(original[0].unitPrice == test.oldUnitPrice && original[0].item.price == old.price,
            test.id + "/input-prices-unchanged")
        check(original[0].item.currency == old.currency && original[0].item.variants == old.variants,
            test.id + "/input-currency-variants-unchanged")
    }
}
