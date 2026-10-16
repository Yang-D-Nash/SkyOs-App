//
//  MerchandiseItem.swift
//  Skydown App
//
//  Created by Yang D. Nash on 23.07.25.
//

import Foundation
import FirebaseFirestore

struct MerchandiseVariant: Codable, Hashable, Identifiable {
    var id: String = UUID().uuidString
    var title: String = ""
    var size: String?
    var color: String?
    var shopifyVariantId: String?
    var sku: String?
    var price: Double = 0
    var currency: String = "EUR"
    var availableForSale: Bool = true
    var unitCost: Double?
    var stockQuantity: Int?
    var imageURLs: [String]?

}

struct MerchandiseCategory: Codable, Hashable, Identifiable {
    var adminVersion: String?
    var id: String = UUID().uuidString
    var name: String
    var slug: String = ""
    var subtitle: String = ""
    var imageURL: String = ""
    var isVisibleInApp: Bool = true
    var sortOrder: Int = 0

    enum CodingKeys: String, CodingKey {
        case id, name, slug, subtitle, imageURL, isVisibleInApp, sortOrder
    }
}

struct MerchandiseItem: Codable, Identifiable {
    var adminVersion: String?
    var adminCostVersion: String?
    @DocumentID var id: String?
    var name: String
    var price: Double
    var description: String
    var imageURLs: [String]
    var available: Bool
    var currency: String = "EUR"
    var sku: String?
    var shopifyProductId: String?
    var shopifyHandle: String?
    var availableForSale: Bool = true
    var shopifySyncActive: Bool = false
    var variants: [MerchandiseVariant] = []
    var source: String = "manual"
    var isVisibleInApp: Bool = true
    var featured: Bool = false
    var sortOrder: Int = 0
    var customBadge: String = ""
    var customImageOverride: String = ""
    var categoryId: String = ""
    var category: String = ""
    var collabPartner: String = ""
    var shopifyCollectionHandles: [String] = []
    var fulfillmentProvider: String = "manual"
    var unitCost: Double?
    var costCurrency: String = "EUR"
    var minimumProfitAmount: Double?
    var trackInventory: Bool = false
    var stockQuantity: Int?
    var isArchived: Bool = false
    var sizeGuide: MerchSizeGuide?
    // Joined exclusively from owner-only merchandiseCosts; omitted from CodingKeys.
    var pricingPlan: MerchPricingPlan?
    // Private provenance, joined from merchandiseCosts, never customer Codable.
    var costReference: String?

    enum CodingKeys: String, CodingKey {
        case name
        case isArchived
        case sizeGuide
        case price
        case description
        case imageURLs
        case imageUrls
        case available
        case currency
        case sku
        case shopifyProductId
        case shopifyHandle
        case availableForSale
        case shopifySyncActive
        case variants
        case source
        case isVisibleInApp
        case featured
        case sortOrder
        case customBadge
        case customImageOverride
        case categoryId
        case category
        case collabCategory
        case collabPartner
        case collab
        case collection
        case shopifyCollectionHandles
        case fulfillmentProvider
        case unitCost
        case costCurrency
        case minimumProfitAmount
        case trackInventory
        case stockQuantity
    }

    init(
        id: String? = nil,
        name: String,
        price: Double,
        description: String,
        imageURLs: [String],
        available: Bool,
        currency: String = "EUR",
        sku: String? = nil,
        shopifyProductId: String? = nil,
        shopifyHandle: String? = nil,
        availableForSale: Bool = true,
        shopifySyncActive: Bool = false,
        variants: [MerchandiseVariant] = [],
        source: String = "manual",
        isVisibleInApp: Bool = true,
        featured: Bool = false,
        sortOrder: Int = 0,
        customBadge: String = "",
        customImageOverride: String = "",
        categoryId: String = "",
        category: String = "",
        collabPartner: String = "",
        shopifyCollectionHandles: [String] = [],
        fulfillmentProvider: String = "manual",
        unitCost: Double? = nil,
        costCurrency: String = "EUR",
        minimumProfitAmount: Double? = nil,
        trackInventory: Bool = false,
        stockQuantity: Int? = nil,
        isArchived: Bool = false,
        sizeGuide: MerchSizeGuide? = nil
    ) {
        self.id = id
        self.sizeGuide = sizeGuide
        self.name = name
        self.price = price
        self.description = description
        self.imageURLs = imageURLs
        self.available = available
        self.currency = currency
        self.sku = sku
        self.shopifyProductId = shopifyProductId
        self.shopifyHandle = shopifyHandle
        self.availableForSale = availableForSale
        self.shopifySyncActive = shopifySyncActive
        self.variants = variants
        self.source = source
        self.isVisibleInApp = isVisibleInApp
        self.featured = featured
        self.sortOrder = sortOrder
        self.customBadge = customBadge
        self.customImageOverride = customImageOverride
        self.categoryId = categoryId
        self.category = category
        self.collabPartner = collabPartner
        self.shopifyCollectionHandles = shopifyCollectionHandles
        self.fulfillmentProvider = fulfillmentProvider
        self.unitCost = unitCost
        self.costCurrency = costCurrency
        self.minimumProfitAmount = minimumProfitAmount
        self.trackInventory = trackInventory
        self.stockQuantity = stockQuantity
        self.isArchived = isArchived
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        isArchived = try container.decodeIfPresent(Bool.self, forKey: .isArchived) ?? false
        sizeGuide = try container.decodeIfPresent(MerchSizeGuide.self, forKey: .sizeGuide)
        name = try container.decode(String.self, forKey: .name)
        price = try container.decode(Double.self, forKey: .price)
        description = try container.decodeIfPresent(String.self, forKey: .description) ?? ""
        imageURLs = try container.decodeIfPresent([String].self, forKey: .imageURLs)
            ?? container.decodeIfPresent([String].self, forKey: .imageUrls)
            ?? []
        available = try container.decodeIfPresent(Bool.self, forKey: .available) ?? true
        currency = try container.decodeIfPresent(String.self, forKey: .currency) ?? "EUR"
        sku = try container.decodeIfPresent(String.self, forKey: .sku)
        shopifyProductId = try container.decodeIfPresent(String.self, forKey: .shopifyProductId)
        shopifyHandle = try container.decodeIfPresent(String.self, forKey: .shopifyHandle)
        availableForSale = try container.decodeIfPresent(Bool.self, forKey: .availableForSale) ?? available
        shopifySyncActive = try container.decodeIfPresent(Bool.self, forKey: .shopifySyncActive) ?? false
        variants = try container.decodeIfPresent([MerchandiseVariant].self, forKey: .variants) ?? []
        source = try container.decodeIfPresent(String.self, forKey: .source) ?? "manual"
        isVisibleInApp = try container.decodeIfPresent(Bool.self, forKey: .isVisibleInApp) ?? true
        featured = try container.decodeIfPresent(Bool.self, forKey: .featured) ?? false
        sortOrder = try container.decodeIfPresent(Int.self, forKey: .sortOrder) ?? 0
        customBadge = try container.decodeIfPresent(String.self, forKey: .customBadge) ?? ""
        customImageOverride = try container.decodeIfPresent(String.self, forKey: .customImageOverride) ?? ""
        categoryId = try container.decodeIfPresent(String.self, forKey: .categoryId) ?? ""
        let decodedCategory = try container.decodeIfPresent(String.self, forKey: .category)
        let decodedCollabCategory = try container.decodeIfPresent(String.self, forKey: .collabCategory)
        let decodedCollection = try container.decodeIfPresent(String.self, forKey: .collection)
        let decodedCollabPartner = try container.decodeIfPresent(String.self, forKey: .collabPartner)
        let decodedCollab = try container.decodeIfPresent(String.self, forKey: .collab)
        shopifyCollectionHandles = try container.decodeIfPresent([String].self, forKey: .shopifyCollectionHandles) ?? []
        fulfillmentProvider = try container.decodeIfPresent(String.self, forKey: .fulfillmentProvider)
            ?? (shopifyProductId?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty != false ? "manual" : "podpartner")
        unitCost = try container.decodeIfPresent(Double.self, forKey: .unitCost)
        costCurrency = try container.decodeIfPresent(String.self, forKey: .costCurrency) ?? currency
        minimumProfitAmount = try container.decodeIfPresent(Double.self, forKey: .minimumProfitAmount)
        trackInventory = try container.decodeIfPresent(Bool.self, forKey: .trackInventory) ?? false
        stockQuantity = try container.decodeIfPresent(Int.self, forKey: .stockQuantity)

        category = decodedCategory ?? decodedCollabCategory ?? decodedCollection ?? ""
        collabPartner = decodedCollabPartner ?? decodedCollab ?? ""
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(isArchived, forKey: .isArchived)
        try container.encodeIfPresent(sizeGuide, forKey: .sizeGuide)
        try container.encode(name, forKey: .name)
        try container.encode(price, forKey: .price)
        try container.encode(description, forKey: .description)
        try container.encode(imageURLs, forKey: .imageURLs)
        try container.encode(imageURLs, forKey: .imageUrls)
        try container.encode(available, forKey: .available)
        try container.encode(currency, forKey: .currency)
        try container.encodeIfPresent(sku, forKey: .sku)
        try container.encodeIfPresent(shopifyProductId, forKey: .shopifyProductId)
        try container.encodeIfPresent(shopifyHandle, forKey: .shopifyHandle)
        try container.encode(availableForSale, forKey: .availableForSale)
        try container.encode(shopifySyncActive, forKey: .shopifySyncActive)
        try container.encode(variants, forKey: .variants)
        try container.encode(source, forKey: .source)
        try container.encode(isVisibleInApp, forKey: .isVisibleInApp)
        try container.encode(featured, forKey: .featured)
        try container.encode(sortOrder, forKey: .sortOrder)
        try container.encode(customBadge, forKey: .customBadge)
        try container.encode(customImageOverride, forKey: .customImageOverride)
        try container.encode(categoryId, forKey: .categoryId)
        try container.encode(category, forKey: .category)
        try container.encode(collabPartner, forKey: .collabPartner)
        try container.encode(shopifyCollectionHandles, forKey: .shopifyCollectionHandles)
        try container.encode(fulfillmentProvider, forKey: .fulfillmentProvider)
        try container.encodeIfPresent(unitCost, forKey: .unitCost)
        try container.encode(costCurrency, forKey: .costCurrency)
        try container.encodeIfPresent(minimumProfitAmount, forKey: .minimumProfitAmount)
        try container.encode(trackInventory, forKey: .trackInventory)
        try container.encodeIfPresent(stockQuantity, forKey: .stockQuantity)
    }

    var isLegacyShopifyImport: Bool {
        source.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() == "shopify"
            || shopifyProductId?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false
            || variants.contains { $0.shopifyVariantId?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false }
    }

    var hasCuratedMerchCategory: Bool {
        category.trimmedNonEmpty != nil || collabPartner.trimmedNonEmpty != nil
    }

    var merchCategoryTitle: String {
        if shopifyProductId.orEmpty.isEmpty == false {
            return category.trimmedNonEmpty
                ?? collabPartner.trimmedNonEmpty
                ?? "Sky22 Essentials"
        }

        return collabPartner.trimmedNonEmpty
            ?? category.trimmedNonEmpty
            ?? "Sky22 Essentials"
    }

    var merchCategorySubtitle: String {
        if let collabPartner = collabPartner.trimmedNonEmpty,
           let category = category.trimmedNonEmpty,
           collabPartner.caseInsensitiveCompare(category) != .orderedSame {
            return category
        }

        if collabPartner.trimmedNonEmpty != nil {
            return "Collab lane"
        }

        if !shopifyProductId.orEmpty.isEmpty {
            return "Archive drop"
        }

        return "House line"
    }

    var merchCategoryKey: String {
        merchCategoryTitle.slugifiedMerchCategory
    }
}

private extension Optional where Wrapped == String {
    var orEmpty: String {
        self ?? ""
    }
}

private extension String {
    var trimmedNonEmpty: String? {
        let value = trimmingCharacters(in: .whitespacesAndNewlines)
        return value.isEmpty ? nil : value
    }

    var slugifiedMerchCategory: String {
        let ascii = folding(options: [.diacriticInsensitive, .caseInsensitive], locale: .current)
            .lowercased()
        let parts = ascii.components(separatedBy: CharacterSet.alphanumerics.inverted)
            .filter { !$0.isEmpty }
        return parts.isEmpty ? "all-drops" : parts.joined(separator: "-")
    }
}
