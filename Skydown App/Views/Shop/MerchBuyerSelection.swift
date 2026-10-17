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
        SkydownSectionCard(title: AppLocalized.text("shop.selection.title", fallback: "Deine Auswahl"), colorScheme: colorScheme) {
            if !colors.isEmpty {
                Picker(AppLocalized.text("shop.selection.color", fallback: "Farbe"), selection: $color) {
                    ForEach(colors, id: \.self) { Text($0).tag($0) }
                }
                .pickerStyle(.menu)
                .frame(minHeight: SkydownLayout.minimumTouchTarget)
                .accessibilityIdentifier("shop.detail.color_picker")
                if colors.count == 1 {
                    Text(AppLocalized.text("shop.selection.one_color", fallback: "Aktuell ist eine Farbe hinterlegt."))
                        .font(AppTypography.bodyCaption).foregroundStyle(.secondary)
                }
            }
            if sizes.isEmpty {
                Text(AppLocalized.text("shop.selection.no_sizes", fallback: "Für diese Auswahl sind noch keine Größen hinterlegt."))
                    .foregroundStyle(.secondary)
            } else {
                Picker(AppLocalized.text("shop.selection.size", fallback: "Größe"), selection: $size) {
                    Text(AppLocalized.text("shop.selection.choose_size", fallback: "Größe wählen")).tag("")
                    ForEach(sizes, id: \.self) { Text($0).tag($0) }
                }
                .pickerStyle(.menu)
                .frame(minHeight: SkydownLayout.minimumTouchTarget)
                .accessibilityIdentifier("shop.detail.size_picker")
            }
            Stepper(value: $quantity, in: 1...10) {
                Text(AppLocalized.text("shop.selection.quantity", fallback: "Anzahl") + ": \(quantity)").monospacedDigit()
            }
            .frame(minHeight: SkydownLayout.minimumTouchTarget)
            .accessibilityIdentifier("shop.detail.quantity_stepper")
        }
        .accessibilityIdentifier("shop.detail.buyer_selection")
    }
}
