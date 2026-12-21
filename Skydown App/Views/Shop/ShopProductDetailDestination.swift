import SwiftUI

/// Borrows the catalog owner. A presented selection is an identity, never an old price authority.
struct ShopProductDetailDestination: View {
    let selectedItem: MerchandiseItem
    @ObservedObject var viewModel: MerchandiseViewModel
    let restoredChoice: MerchDetailChoice?
    let onOpenCart: (MerchDetailChoice) -> Void
    let onAddedToCart: () -> Void
    @EnvironmentObject private var authManager: AuthManager
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme

    private var currentItem: MerchandiseItem? {
        guard let id = selectedItem.id, !id.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return nil }
        let matches = viewModel.merchandiseItems.filter { $0.id == id }
        return matches.count == 1 ? matches.first : nil
    }

    var body: some View {
        let sessionIdentity = authManager.currentSessionIdentity
        Group {
            if let item = currentItem {
                MerchandiseDetailView(
                    item: item,
                    storeIsOpen: viewModel.isStoreOpen,
                    isContextCurrent: {
                        guard authManager.currentSessionIdentity == sessionIdentity,
                              let current = currentItem else { return false }
                        return viewModel.isStoreOpen && MerchProductOptions.samePurchaseSource(item, current)
                    },
                    restoredChoice: restoredChoice,
                    onOpenCart: { choice in
                        guard authManager.currentSessionIdentity == sessionIdentity else { return }
                        onOpenCart(choice)
                    },
                    onAddedToCart: {
                        guard authManager.currentSessionIdentity == sessionIdentity else { return }
                        onAddedToCart()
                    }
                )
                .id(sessionIdentity)
            } else {
                SkydownStatePanel(
                    title: AppLocalized.text("shop.detail.catalog_changed.title", fallback: "Piece wurde aktualisiert"),
                    message: AppLocalized.text("shop.detail.catalog_changed.body", fallback: "Diese Auswahl ist im aktuellen Katalog nicht eindeutig verfügbar. Geh zur Kollektion zurück und wähle dein Piece erneut. Dein Warenkorb bleibt unverändert."),
                    colorScheme: colorScheme, systemImage: "bag.badge.questionmark",
                    actionTitle: AppLocalized.text("shop.detail.catalog_changed.back", fallback: "Zur Kollektion"),
                    action: { dismiss() }
                )
                .padding(SkydownLayout.screenTopPadding)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(AppColors.primaryBackground(for: colorScheme))
                .accessibilityIdentifier("shop.detail.catalog_changed")
            }
        }
    }
}
