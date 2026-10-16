import SwiftUI

/// Product browsing remains available while checkout is paused; no purchase authority here.
struct MerchBuyerSelection: View {
    let sizes: [String]
    let colors: [String]
    @Binding var size: String
    @Binding var color: String
    @Binding var quantity: Int
    let colorScheme: ColorScheme

    var body: some View {
        SkydownSectionCard(title: "Deine Auswahl", colorScheme: colorScheme) {
            if sizes.isEmpty {
                Text("Für dieses Piece fehlen noch Größenangaben.")
                    .foregroundStyle(.secondary)
            } else {
                Picker("Größe", selection: $size) {
                    ForEach(sizes, id: \.self) { Text($0).tag($0) }
                }
                .pickerStyle(.menu)
                .frame(minHeight: SkydownLayout.minimumTouchTarget)
                .accessibilityIdentifier("shop.detail.size_picker")
            }
            if !colors.isEmpty {
                Picker("Farbe", selection: $color) {
                    ForEach(colors, id: \.self) { Text($0).tag($0) }
                }
                .pickerStyle(.menu)
                .frame(minHeight: SkydownLayout.minimumTouchTarget)
                .accessibilityIdentifier("shop.detail.color_picker")
                if colors.count == 1 {
                    Text("Dieses Piece ist in einer Farbe vorgesehen.")
                        .font(AppTypography.bodyCaption).foregroundStyle(.secondary)
                }
            }
            Stepper(value: $quantity, in: 1...10) {
                Text("Anzahl: \(quantity)").monospacedDigit()
            }
            .frame(minHeight: SkydownLayout.minimumTouchTarget)
            .accessibilityIdentifier("shop.detail.quantity_stepper")
        }
        .accessibilityIdentifier("shop.detail.buyer_selection")
    }
}
