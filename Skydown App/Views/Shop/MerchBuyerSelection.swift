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
        // Ohne Box: Die Chips sind die einzigen Flächen, die Überschrift trägt die Gliederung.
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingComfortable) {
            Text(AppLocalized.text("shop.selection.title", fallback: "Deine Auswahl"))
                .font(AppTypography.sectionHeadline)
                .foregroundColor(AppColors.text(for: colorScheme))
                .accessibilityAddTraits(.isHeader)
            if !colors.isEmpty {
                options(AppLocalized.text("shop.selection.color", fallback: "Farbe"), values: colors, selection: $color)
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
                options(AppLocalized.text("shop.selection.size", fallback: "Größe"), values: sizes, selection: $size)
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

    private func options(_ title: String, values: [String], selection: Binding<String>) -> some View {
        let isWide = (values.map(\.count).max() ?? 0) > MerchBuyerChoiceTokens.wideOptionCharacters
        return VStack(alignment: .leading, spacing: 8) {
            // „Größe: M“ – ohne Wahl nur „Größe“; die Kaufleiste nennt den offenen Schritt.
            Text(selection.wrappedValue.isEmpty ? title : title + ": " + selection.wrappedValue)
                .font(AppTypography.buttonLabel).fixedSize(horizontal: false, vertical: true)
            LazyVGrid(columns: typeSize.isAccessibilitySize ? [GridItem(.flexible())]
                      : [GridItem(.adaptive(minimum: isWide ? MerchBuyerChoiceTokens.wideMinimumWidth : MerchBuyerChoiceTokens.minimumWidth))],
                      spacing: MerchBuyerChoiceTokens.gap) {
                ForEach(values, id: \.self) { option in
                    MerchBuyerChoiceButton(title: title, option: option, selected: selection.wrappedValue == option,
                        colorScheme: colorScheme) { selection.wrappedValue = option }
                }
            }
        }
    }
}
