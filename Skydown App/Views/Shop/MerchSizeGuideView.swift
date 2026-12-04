import SwiftUI

struct MerchSizeGuideView: View {
    let guide: MerchSizeGuide

    var body: some View {
        if guide.isValid {
            DisclosureGroup("Größentabelle · cm") {
                VStack(alignment: .leading, spacing: 16) {
                    ScrollView(.horizontal) {
                        Grid(alignment: .leading, horizontalSpacing: 24, verticalSpacing: 14) {
                            GridRow {
                                Text("Maß in cm").fontWeight(.semibold)
                                ForEach(guide.sizes, id: \.self) { size in
                                    Text(size).fontWeight(.semibold).frame(minWidth: 44)
                                }
                            }
                            ForEach(guide.rows, id: \.label) { row in
                                GridRow {
                                    Text(row.label).frame(minWidth: 120, alignment: .leading)
                                    ForEach(row.values.indices, id: \.self) { index in
                                        Text(row.values[index].replacingOccurrences(of: ".", with: ","))
                                            .monospacedDigit()
                                            .accessibilityLabel("\(row.label), \(guide.sizes[index]): \(row.values[index]) Zentimeter")
                                    }
                                }
                            }
                        }
                        .font(.inter(.body))
                        .padding(.vertical, 8)
                    }
                    Text(guide.note).font(.inter(.callout)).foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                    Text("Herstellermaße · Stand \(guide.verifiedOn)")
                        .font(.inter(.caption)).foregroundStyle(.secondary)
                }
                .padding(.top, 12)
            }
            .accessibilityIdentifier("shop.detail.size_guide")
        }
    }
}
