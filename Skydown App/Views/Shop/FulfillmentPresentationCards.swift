import SwiftUI

/// Local presentation only; no external production, payment or notification is triggered here.
struct FulfillmentContextCard: View {
    let orderID: String
    @Environment(\.colorScheme) private var scheme
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            SkydownCinemaHorizon(colorScheme: scheme, world: .shop)
            SkydownWorkspaceHeader(section: "Shop · Bestellungen",
                title: AppLocalized.text("fulfillment.context.title", fallback: "Manage fulfillment"),
                message: AppLocalized.text("fulfillment.context.subtitle", fallback: "Order externally at PODpartner, then document it here. This screen does not order or pay."),
                colorScheme: scheme, world: .shop)
            Text(AppLocalized.text("orders.scene.reference", fallback: "Order reference"))
                .font(AppTypography.bodyCaption).foregroundStyle(AppColors.secondaryText(for: scheme))
                .padding(.horizontal, 16)
            Text(orderID).font(AppTypography.bodyCaption.monospaced()).textSelection(.enabled)
                .fixedSize(horizontal: false, vertical: true)
                .foregroundStyle(AppColors.secondaryText(for: scheme)).padding(.horizontal, 16)
        }
    }
}

struct FulfillmentCustomerPreview: View {
    let statusTitle: String
    let tracking: String
    @Environment(\.colorScheme) private var scheme
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label(AppLocalized.text("fulfillment.preview.title", fallback: "Customer preview"), systemImage: "eye")
                .font(.inter(.caption).weight(.semibold)).foregroundStyle(AppColors.accent(for: scheme))
            Text(statusTitle).font(.inter(.headline))
            if !tracking.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                Text(AppLocalized.text("fulfillment.preview.tracking", fallback: "Tracking number")).font(.inter(.caption))
                Text(tracking).font(.inter(.subheadline).monospaced()).textSelection(.enabled)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Text(AppLocalized.text("fulfillment.preview.body", fallback: "Saving updates the order and may send an enabled notification. Private costs and supplier references are not part of this customer preview."))
                .font(.inter(.caption)).foregroundStyle(AppColors.secondaryText(for: scheme))
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading).padding(16)
        .skydownPanelSurface(colorScheme: scheme, accent: AppColors.accent(for: scheme), cornerRadius: SkydownLayout.elevatedPanelRadius, appearance: .quiet)
    }
}
