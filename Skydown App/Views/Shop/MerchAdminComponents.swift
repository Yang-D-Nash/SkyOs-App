import SwiftUI

struct MerchAdminProductRow: View {
    let product: MerchandiseItem
    var body: some View {
        HStack(spacing: 12) {
            MerchAdminImage(urlString: product.customImageOverride.trimmedAdmin.isEmpty
                            ? (product.imageURLs.first ?? "") : product.customImageOverride)
                .frame(width: 64, height: 76)
            VStack(alignment: .leading, spacing: 3) {
                Text(product.name.isEmpty ? "Neues Piece" : product.name).font(.headline)
                Text(product.isVisibleInApp ? "Sichtbar · Position \(product.sortOrder)" : "Ausgeblendet · Position \(product.sortOrder)")
                    .font(.caption2).foregroundStyle(.secondary)
                Text("\(product.category.isEmpty ? "Ohne Kategorie" : product.category) · \(product.price, format: .currency(code: product.currency))")
                    .font(.caption).foregroundStyle(.secondary)
                if product.unitCost == nil {
                    Text("Kosten fehlen").font(.caption2.weight(.semibold)).foregroundStyle(.orange)
                }
                if !product.isLegacyShopifyImport, let issue = product.adminPublicationIssues.first {
                    Text(issue).font(.caption2).foregroundStyle(.orange)
                }
            }
            Spacer()
            Text(product.isArchived ? "Archiv" : (product.isLegacyShopifyImport ? "Altbestand" : (!product.isVisibleInApp ? "Entwurf" : (!product.adminPublicationIssues.isEmpty ? "Prüfen" : (product.availableForSale && product.available ? "Angebot" : "Pause")))))
                .font(.caption).foregroundStyle(.secondary)
        }
        .contentShape(Rectangle())
    }
}

struct MerchAdminImage: View {
    let urlString: String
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
        .accessibilityLabel("Produktbild")
    }
}

struct MerchAdminCategoryRow: View {
    let category: MerchandiseCategory
    let ownPieceCount: Int
    let legacyPieceCount: Int
    var body: some View {
        HStack {
            MerchAdminImage(urlString: category.imageURL).frame(width: 56, height: 64)
            VStack(alignment: .leading, spacing: 3) {
                Text(category.name).font(.headline)
                Text(category.subtitle.isEmpty ? category.slug : category.subtitle).font(.caption).foregroundStyle(.secondary)
                Text("\(ownPieceCount) eigene Pieces · Position \(category.sortOrder)")
                    .font(.caption2).foregroundStyle(.secondary)
                if legacyPieceCount > 0 {
                    Text("\(legacyPieceCount) alte Importe zusätzlich zugeordnet")
                        .font(.caption2).foregroundStyle(.secondary)
                }
            }
            Spacer()
            Label(category.isVisibleInApp ? "Sichtbar" : "Entwurf", systemImage: category.isVisibleInApp ? "eye.fill" : "eye.slash")
                .font(.caption).foregroundStyle(.secondary)
        }
        .contentShape(Rectangle())
    }
}
