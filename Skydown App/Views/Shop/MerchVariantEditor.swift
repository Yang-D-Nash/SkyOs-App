import SwiftUI

/// Variant draft UI only; final validation and persistence remain with the product editor/store.
struct MerchVariantEditor: View {
    @Binding var variant: MerchandiseVariant
    @Binding var priceText: String
    @Binding var costText: String
    @Binding var stockText: String
    let tracksInventory: Bool
    let colorScheme: ColorScheme
    let onRemove: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingMicro) {
            SkydownTextInput(title: "Titel", text: $variant.title, colorScheme: colorScheme, placeholder: "Titel", showsKeyboardDone: false)
            SkydownActionGroup {
                SkydownTextInput(title: "Größe", text: Binding(get: { variant.size ?? "" }, set: { variant.size = $0 }), colorScheme: colorScheme, placeholder: "Größe", showsKeyboardDone: false)
                SkydownTextInput(title: "Farbe", text: Binding(get: { variant.color ?? "" }, set: { variant.color = $0 }), colorScheme: colorScheme, placeholder: "Farbe", showsKeyboardDone: false)
            }
            SkydownActionGroup {
                SkydownTextInput(title: "Bruttopreis", text: $priceText, colorScheme: colorScheme, placeholder: "0,00", keyboardType: .decimalPad, errorMessage: priceText.adminMoneyInputError, showsKeyboardDone: false)
                SkydownTextInput(title: "Stückkosten", text: $costText, colorScheme: colorScheme, placeholder: "Unbekannt", keyboardType: .decimalPad, errorMessage: costText.adminMoneyInputError, showsKeyboardDone: false)
            }
            if tracksInventory {
                SkydownTextInput(title: "Variantenbestand", text: $stockText, colorScheme: colorScheme, placeholder: "Bestand", keyboardType: .numberPad, errorMessage: stockText.adminStockInputError, showsKeyboardDone: false)
            }
            SkydownTextInput(title: "SKU", text: Binding(get: { variant.sku ?? "" }, set: { variant.sku = $0 }), colorScheme: colorScheme, placeholder: "SKU", keyboardType: .asciiCapable, showsKeyboardDone: false)
            TextField(AppLocalized.text("shop.merch_variant_editor.variant_images_one_https", fallback: "Variantenbilder: eine HTTPS-Adresse pro Zeile"), text: Binding(
                get: { (variant.imageURLs ?? []).joined(separator: "\n") },
                set: { variant.imageURLs = $0.components(separatedBy: .newlines) }
            ), axis: .vertical)
            .textInputAutocapitalization(.never)
            .autocorrectionDisabled()
            .keyboardType(.URL)
            .lineLimit(2...6)
            .accessibilityLabel(AppLocalized.text("shop.merch_variant_editor.image_addresses_for_this", fallback: "Bildadressen dieser Größen- und Farbvariante"))
            Text(AppLocalized.text("shop.merch_variant_editor.only_real_images_of", fallback: "Nur echte Bilder dieser Variante. Leer lassen, wenn noch keine passende Vorschau vorliegt. Allgemeine Produktbilder bleiben als gekennzeichneter Ersatz sichtbar."))
                .font(.inter(.caption))
                .foregroundStyle(.secondary)
            SkydownToggleRow(title: "Verkäuflich", isOn: $variant.availableForSale, colorScheme: colorScheme)
            Button(AppLocalized.text("shop.merch_variant_editor.remove_variant", fallback: "Variante entfernen"), role: .destructive, action: onRemove)
                .frame(minHeight: SkydownLayout.minimumTouchTarget)
        }
    }
}
