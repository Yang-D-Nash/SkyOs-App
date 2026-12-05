import SwiftUI

struct MerchSizeGuideEditor: View {
    @Binding var guide: MerchSizeGuide?

    var body: some View {
        if let chart = guide {
            Section(AppLocalized.text("shop.merch_size_guide_editor.size_chart_cm", fallback: "Größentabelle · cm")) {
                Text(AppLocalized.text("shop.merch_size_guide_editor.garment_measurements_for_the", fallback: "Modellbezogene Kleidungsmaße, keine Körpermaße. Änderungen werden erst mit dem Piece gespeichert."))
                    .font(.inter(.caption)).foregroundStyle(.secondary)
                ForEach(chart.rows.indices, id: \.self) { row in
                    DisclosureGroup(chart.rows[row].label) {
                        ForEach(chart.rows[row].values.indices.filter { $0 < chart.sizes.count }, id: \.self) { column in
                            TextField(AppLocalized.format("shop.merch_size_guide_editor.cm", fallback: "%@ · cm", "\(chart.sizes[column])"), text: Binding(
                                get: { guide?.rows[row].values[column] ?? "" },
                                set: { guide?.rows[row].values[column] = $0 }
                            ))
                            .accessibilityLabel(AppLocalized.format("shop.merch_size_guide_editor.centimeters", fallback: "%1$@, %2$@, Zentimeter", "\(chart.rows[row].label)", "\(chart.sizes[column])"))
                        }
                    }
                }
                TextField(AppLocalized.text("shop.merch_size_guide_editor.measuring_note", fallback: "Messhinweis"), text: Binding(
                    get: { guide?.note ?? "" }, set: { guide?.note = $0 }
                ), axis: .vertical)
                TextField(AppLocalized.text("shop.merch_size_guide_editor.measurements_checked_on_yyyy", fallback: "Maßangaben geprüft am · JJJJ-MM-TT"), text: Binding(
                    get: { guide?.verifiedOn ?? "" }, set: { guide?.verifiedOn = $0 }
                ))
                if !chart.isValid {
                    Label(AppLocalized.text("shop.merch_size_guide_editor.please_check_all_measurements", fallback: "Bitte alle Maße prüfen: Zahlen oder Bereiche wie 57–59 in cm."), systemImage: "exclamationmark.triangle")
                }
            }
        }
    }
}
