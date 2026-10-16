import Foundation

extension MerchandiseItem {
    var adminVariantReleaseIssues: [String] {
        var issues: [String] = []
        if isArchived || isLegacyShopifyImport { issues.append("Archivierte oder alte Import-Pieces nicht freigeben.") }
        if variants.isEmpty { issues.append("Zuerst Größen und Farben anlegen.") }
        if unitCost.map({ $0.isFinite && $0 >= 0 }) != true { issues.append("Basis-Stückkosten fehlen.") }
        if currency.trimmedAdmin.uppercased() != costCurrency.trimmedAdmin.uppercased() {
            issues.append("Verkaufs- und Kostenwährung stimmen nicht überein.")
        }
        let ids = variants.map(\.id)
        let skus = variants.map { $0.sku?.trimmedAdmin.uppercased() ?? "" }
        if ids.contains("") || Set(ids).count != ids.count || skus.contains("") || Set(skus).count != skus.count {
            issues.append("Varianten brauchen eindeutige IDs und SKUs.")
        }
        if variants.contains(where: { $0.title.trimmedAdmin.isEmpty || !$0.price.isFinite || $0.price <= 0 }) {
            issues.append("Alle Varianten brauchen Titel und positiven Bruttopreis.")
        }
        if variants.contains(where: { $0.unitCost.map { !$0.isFinite || $0 < 0 } == true }) {
            issues.append("Variantenkosten sind ungültig.")
        }
        if trackInventory && variants.contains(where: { ($0.stockQuantity ?? 0) <= 0 }) {
            issues.append("Nicht alle Varianten haben positiven Bestand. Diese einzeln freigeben.")
        }
        return issues
    }

    var adminNewDraftCopy: MerchandiseItem {
        var copy = self
        copy.id = nil
        copy.adminVersion = nil
        copy.adminCostVersion = nil
        copy.isArchived = false
        copy.name = name + " – Kopie"
        copy.sku = nil
        copy.source = "manual"
        copy.shopifyProductId = nil
        copy.shopifyHandle = nil
        copy.shopifyCollectionHandles = []
        copy.shopifySyncActive = false
        copy.isVisibleInApp = false
        copy.availableForSale = false
        copy.available = false
        copy.featured = false
        copy.stockQuantity = nil
        copy.trackInventory = false
        copy.unitCost = nil
        copy.pricingPlan = nil
        copy.costReference = nil
        copy.minimumProfitAmount = nil
        copy.variants = variants.map { original in
            var variant = original
            variant.id = UUID().uuidString
            variant.sku = nil
            variant.shopifyVariantId = nil
            variant.availableForSale = false
            variant.stockQuantity = nil
            variant.unitCost = nil
            return variant
        }
        return copy
    }

    var adminPublicationIssues: [String] {
        var issues: [String] = []
        if isArchived { issues.append("Piece ist archiviert.") }
        if name.trimmedAdmin.isEmpty { issues.append("Produktname fehlt.") }
        if !price.isFinite || price <= 0 { issues.append("Positiver Bruttopreis fehlt.") }
        let imageCandidates = imageURLs + [customImageOverride]
        if !imageCandidates.contains(where: { value in
            guard let url = URL(string: value.trimmedAdmin) else { return false }
            return url.scheme?.lowercased() == "https" && url.host != nil
        }) { issues.append("Mindestens ein gültiger HTTPS-Bildlink fehlt.") }
        if unitCost.map({ $0.isFinite && $0 >= 0 }) != true { issues.append("Basis-Stückkosten fehlen oder sind ungültig.") }
        if currency.trimmedAdmin.uppercased() != costCurrency.trimmedAdmin.uppercased() {
            issues.append("Verkaufs- und Kostenwährung stimmen nicht überein.")
        }
        if fulfillmentProvider != "manual" { issues.append("POD-Abwicklung ist noch nicht freigegeben.") }
        let selling = variants.filter(\.availableForSale)
        let variantIDs = variants.map { $0.id.trimmedAdmin }
        if variantIDs.contains("") || Set(variantIDs).count != variantIDs.count {
            issues.append("Varianten brauchen dauerhaft gespeicherte, eindeutige IDs.")
        }
        if !variants.isEmpty && selling.isEmpty { issues.append("Keine Variante ist verkäuflich.") }
        if selling.contains(where: { $0.title.trimmedAdmin.isEmpty || ($0.sku?.trimmedAdmin ?? "").isEmpty || !$0.price.isFinite || $0.price <= 0 }) {
            issues.append("Verkäufliche Varianten brauchen Titel, SKU und positiven Preis.")
        }
        if trackInventory {
            if variants.isEmpty {
                if stockQuantity == nil || (stockQuantity ?? 0) < 0 { issues.append("Basisbestand fehlt oder ist ungültig.") }
            } else if variants.contains(where: { $0.stockQuantity == nil || ($0.stockQuantity ?? 0) < 0 }) {
                issues.append("Variantenbestände fehlen oder sind ungültig.")
            }
        }
        return issues
    }
}
