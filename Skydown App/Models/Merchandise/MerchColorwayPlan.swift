import Foundation

/// Color controls read from each signed-in template's designer, 2026-10-16.
/// These are supported base colors, NOT confirmed in-stock size/color SKUs.
struct MerchColorwayPlan: Sendable {
    let proposedColors: [String]
    let note: String?

    static func reviewed(collectionID: String, key: String) -> Self {
        if collectionID == "horizon" {
            return key == "sweatshirt"
                ? .init(proposedColors: ["Faded Black"], note: "Dieses Modell gibt es nur in gewaschenem Schwarz. Farbwirkung vor Freigabe prüfen.")
                : .init(proposedColors: ["Black"], note: nil)
        }
        if collectionID == "hentai" {
            return .init(proposedColors: [key == "t-shirt" ? "Off White" : "White", "Black"], note: nil)
        }
        switch key {
        case "t-shirt":
            return .init(proposedColors: ["Black", "Off White", "Heather Gray"], note: nil)
        case "crop-top":
            return .init(proposedColors: ["Black", "White", "Light Gray"], note: nil)
        case "hoodie":
            return .init(proposedColors: ["Black", "Rice Apricot", "Charcoal Grey"], note: "Rice Apricot ist ein warmer heller Ton, kein identisches Off-White.")
        case "pants":
            return .init(proposedColors: ["Black", "Rice Apricot", "Heather Gray"], note: nil)
        case "shorts":
            return .init(proposedColors: ["Black", "Beige", "Charcoal Gray"], note: nil)
        case "snapback":
            return .init(proposedColors: ["Black", "Navy", "Black/White"], note: "Die drei angebotenen Cap-Colorways weichen von der Bekleidungspalette ab.")
        case "sweatshirt":
            return .init(proposedColors: ["Faded Black"], note: "Nur eine Stofffarbe verfügbar. Keine drei Colorways ohne anderes Grundprodukt.")
        case "full-zip":
            return .init(proposedColors: ["Light Gray", "Grey Blue", "Red"], note: "Owner-Auswahl: Hellgrau, Graublau und Rot. Pink ausgeschlossen. Lieferfähigkeit je Größe vor Freigabe prüfen.")
        default:
            return .init(proposedColors: [], note: "Farbauswahl noch nicht geprüft.")
        }
    }
}
