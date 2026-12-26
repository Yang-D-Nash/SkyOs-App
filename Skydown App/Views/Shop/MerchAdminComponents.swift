import SwiftUI

struct MerchAdminProductRow: View {
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    let product: MerchandiseItem
    var body: some View {
        let layout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 12))
            : AnyLayout(HStackLayout(spacing: 12))
        layout {
            MerchAdminImage(urlString: product.customImageOverride.trimmedAdmin.isEmpty
                            ? (product.imageURLs.first ?? "") : product.customImageOverride)
                .frame(width: 64, height: 76)
            VStack(alignment: .leading, spacing: 3) {
                Text(product.name.isEmpty ? "Neues Piece" : product.name).font(AppTypography.cardTitle)
                Text(product.isVisibleInApp ? "Sichtbar · Position \(product.sortOrder)" : "Ausgeblendet · Position \(product.sortOrder)")
                    .font(.inter(.subheadline)).foregroundStyle(.secondary)
                Text("\(product.category.isEmpty ? "Ohne Kategorie" : product.category) · \(product.price, format: .currency(code: product.currency))")
                    .font(.inter(.subheadline)).foregroundStyle(.secondary)
                if product.unitCost == nil {
                    Label(AppLocalized.text("shop.merch_admin_components.costs_missing", fallback: "Kosten fehlen"), systemImage: "exclamationmark.circle")
                        .font(.inter(.subheadline)).foregroundStyle(.orange)
                }
                if !product.isLegacyShopifyImport, let issue = product.adminPublicationIssues.first {
                    Text(issue).font(.inter(.subheadline)).foregroundStyle(.orange)
                }
            }
            if !dynamicTypeSize.isAccessibilitySize { Spacer() }
            Text(product.isArchived ? "Archiv" : (product.isLegacyShopifyImport ? "Altbestand" : (!product.isVisibleInApp ? "Entwurf" : (!product.adminPublicationIssues.isEmpty ? "Prüfen" : (product.availableForSale && product.available ? "Angebot" : "Pause")))))
                .font(.inter(.caption)).foregroundStyle(.secondary)
        }
        .contentShape(Rectangle())
    }
}

struct MerchAdminImage: View {
    let urlString: String
    var imageLabel = "Produktbild"

    static var coverLabel: String {
        AppLocalized.text("shop.admin.cover_image", fallback: "Current cover image")
    }

    static func label(at index: Int) -> String {
        if index == 0 { return coverLabel }
        return String(format: AppLocalized.text("shop.admin.product_image", fallback: "Product image %1$d"), index + 1)
    }

    var body: some View {
        AsyncImage(url: URL(string: urlString)) { phase in
            if let image = phase.image {
                image.resizable().scaledToFit()
            } else {
                Image(systemName: phase.error == nil ? "photo" : "photo.badge.exclamationmark")
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.secondary.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 10))
        .accessibilityLabel(imageLabel)
    }
}

struct MerchAdminCategoryRow: View {
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    let category: MerchandiseCategory
    let ownPieceCount: Int
    let legacyPieceCount: Int
    var body: some View {
        let layout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 12))
            : AnyLayout(HStackLayout(spacing: 12))
        layout {
            MerchAdminImage(urlString: category.imageURL).frame(width: 56, height: 64)
            VStack(alignment: .leading, spacing: 3) {
                Text(category.name).font(.inter(.headline))
                Text(category.subtitle.isEmpty ? category.slug : category.subtitle).font(.inter(.subheadline)).foregroundStyle(.secondary)
                Text(AppLocalized.format("shop.merch_admin_components.own_pieces_position", fallback: "%1$@ eigene Pieces · Position %2$@", "\(ownPieceCount)", "\(category.sortOrder)"))
                    .font(.inter(.caption2)).foregroundStyle(.secondary)
                if legacyPieceCount > 0 {
                    Text(AppLocalized.format("shop.merch_admin_components.old_imports_also_assigned", fallback: "%@ alte Importe zusätzlich zugeordnet", "\(legacyPieceCount)"))
                        .font(.inter(.caption2)).foregroundStyle(.secondary)
                }
            }
            if !dynamicTypeSize.isAccessibilitySize { Spacer() }
            Label(category.isVisibleInApp ? "Sichtbar" : "Entwurf", systemImage: category.isVisibleInApp ? "eye.fill" : "eye.slash")
                .font(.inter(.caption)).foregroundStyle(.secondary)
        }
        .contentShape(Rectangle())
    }
}
