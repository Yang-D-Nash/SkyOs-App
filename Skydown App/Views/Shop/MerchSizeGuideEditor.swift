import SwiftUI

struct MerchSizeGuideEditor: View {
    @Binding var guide: MerchSizeGuide?

    var body: some View {
        if let chart = guide {
            Section("Größentabelle · cm") {
                Text("Modellbezogene Kleidungsmaße, keine Körpermaße. Änderungen werden erst mit dem Piece gespeichert.")
                    .font(.inter(.caption)).foregroundStyle(.secondary)
                ForEach(chart.rows.indices, id: \.self) { row in
                    DisclosureGroup(chart.rows[row].label) {
                        ForEach(chart.rows[row].values.indices.filter { $0 < chart.sizes.count }, id: \.self) { column in
                            TextField("\(chart.sizes[column]) · cm", text: Binding(
                                get: { guide?.rows[row].values[column] ?? "" },
                                set: { guide?.rows[row].values[column] = $0 }
                            ))
                            .accessibilityLabel("\(chart.rows[row].label), \(chart.sizes[column]), Zentimeter")
                        }
                    }
                }
                TextField("Messhinweis", text: Binding(
                    get: { guide?.note ?? "" }, set: { guide?.note = $0 }
                ), axis: .vertical)
                TextField("Maßangaben geprüft am · JJJJ-MM-TT", text: Binding(
                    get: { guide?.verifiedOn ?? "" }, set: { guide?.verifiedOn = $0 }
                ))
                if !chart.isValid {
                    Label("Bitte alle Maße prüfen: Zahlen oder Bereiche wie 57–59 in cm.", systemImage: "exclamationmark.triangle")
                }
            }
        }
    }
}
