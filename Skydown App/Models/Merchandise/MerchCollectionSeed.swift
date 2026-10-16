import Foundation

/// Reviewed inventory, not a provider API or a sellable variant matrix.
enum MerchCollectionSeed {
    struct ImportResult: Sendable {
        let createdCount: Int
        let archivedCount: Int
    }
    struct Collection: Identifiable, Sendable {
        let id: String
        let title: String
        var colorwayBrief: String {
            switch id {
            case "horizon": "Nur schwarzer Stoff mit blauem Motiv"
            case "hentai": "Zwei Colorways: Hell und Dunkel"
            default: "Drei neutrale Ziel-Colorways: Schwarz, Off-White und Grau"
            }
        }
    }

    struct Piece: Identifiable, Sendable {
        let collectionID: String
        let key: String
        let title: String
        let description: String
        var id: String { "catalog-\(collectionID)-\(key)" }
        var sku: String { "22-\(collectionID)-\(key)".uppercased() }
        var colorwayPlan: MerchColorwayPlan { .reviewed(collectionID: collectionID, key: key) }
    }

    static let collections: [Collection] = [
        .init(id: "main", title: "MAIN"),
        .init(id: "horizon", title: "HORIZON"),
        .init(id: "hentai", title: "HENTAI")
    ]

    // Source: signed-in PODpartner template inventory reviewed 2026-10-16.
    // DELETE and Duplicate templates are deliberately excluded. Unknown variants,
    // images, selling prices and landed costs remain unset, never fabricated.
    static let pieces: [Piece] = [
        .init(collectionID: "main", key: "hoodie", title: "MAIN Hoodie", description: "380 GSM · Fleece-lined Hoodie"),
        .init(collectionID: "main", key: "full-zip", title: "MAIN Full-Zip Hoodie", description: "440 GSM · Full-Zip Hoodie"),
        .init(collectionID: "main", key: "sweatshirt", title: "MAIN Sweatshirt", description: "440 GSM · Oversized Faded Sweatshirt"),
        .init(collectionID: "main", key: "snapback", title: "MAIN Snapback", description: "Snapback"),
        .init(collectionID: "main", key: "pants", title: "MAIN Pants", description: "380 GSM · Sweatpants"),
        .init(collectionID: "main", key: "shorts", title: "MAIN Shorts", description: "380 GSM · Shorts"),
        .init(collectionID: "main", key: "t-shirt", title: "MAIN T-Shirt", description: "425 GSM · Oversized Crew Neck T-Shirt"),
        .init(collectionID: "main", key: "crop-top", title: "MAIN Crop-Top", description: "200 GSM · Crop-Top T-Shirt"),
        .init(collectionID: "horizon", key: "balloon-zip", title: "HORIZON Balloon Zip", description: "400 GSM · Tapered Full-Zip Balloon Hoodie"),
        .init(collectionID: "horizon", key: "bomber", title: "HORIZON Bomber", description: "400 GSM · Brushed Fleece Bomber Jacket"),
        .init(collectionID: "horizon", key: "pants", title: "HORIZON Pants", description: "380 GSM · Fleece-lined Sweatpants"),
        .init(collectionID: "horizon", key: "tank", title: "HORIZON Tank", description: "240 GSM · Longline Loose Tank"),
        .init(collectionID: "horizon", key: "sweatshirt", title: "HORIZON Sweatshirt", description: "440 GSM · Oversized Faded Sweatshirt"),
        .init(collectionID: "horizon", key: "hoodie", title: "HORIZON Hoodie", description: "380 GSM · Fleece-lined Hoodie"),
        .init(collectionID: "horizon", key: "t-shirt", title: "HORIZON T-Shirt", description: "425 GSM · Oversized Crew Neck T-Shirt"),
        .init(collectionID: "hentai", key: "t-shirt", title: "HENTAI T-Shirt", description: "425 GSM · Oversized Crew Neck T-Shirt"),
        .init(collectionID: "hentai", key: "hoodie", title: "HENTAI Hoodie", description: "380 GSM · Brushed Fleece Hoodie")
    ]
}
