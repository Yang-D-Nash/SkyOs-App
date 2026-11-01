import SwiftUI

/// Product browsing remains available while checkout is paused; no purchase authority here.
struct MerchBuyerSelection: View {
    let sizes: [String]
    let colors: [String]
    @Binding var size: String
    @Binding var color: String
    @Binding var quantity: Int
    let colorScheme: ColorScheme
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        SkydownSectionCard(title: AppLocalized.text("shop.selection.title", fallback: "Deine Auswahl"), colorScheme: colorScheme) {
            if !colors.isEmpty {
                options(AppLocalized.text("shop.selection.color", fallback: "Farbe"), values: colors, selection: $color,
                        prompt: AppLocalized.text("shop.selection.choose_color", fallback: "Choose colour"))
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
                options(AppLocalized.text("shop.selection.size", fallback: "Größe"), values: sizes, selection: $size,
                        prompt: AppLocalized.text("shop.selection.choose_size", fallback: "Choose size"))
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

    private func options(_ title: String, values: [String], selection: Binding<String>, prompt: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title + ": " + (selection.wrappedValue.isEmpty
                ? prompt : selection.wrappedValue))
                .font(AppTypography.buttonLabel).fixedSize(horizontal: false, vertical: true)
            LazyVGrid(columns: typeSize.isAccessibilitySize ? [GridItem(.flexible())]
                      : [GridItem(.adaptive(minimum: MerchBuyerChoiceTokens.minimumWidth))], spacing: MerchBuyerChoiceTokens.gap) {
                ForEach(values, id: \.self) { option in
                    MerchBuyerChoiceButton(title: title, option: option, selected: selection.wrappedValue == option,
                        colorScheme: colorScheme) { selection.wrappedValue = option }
                }
            }
        }
    }
}
