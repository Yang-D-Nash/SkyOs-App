import SwiftUI

enum MerchEditorArea: String, CaseIterable, Identifiable {
    case piece = "Piece"
    case images = "Bilder"
    case variants = "Varianten"
    case pricing = "Preise & Kosten"
    case sizes = "Größentabelle"
    case publication = "Veröffentlichung"
    var id: String { rawValue }
}

struct MerchEditorAreaPicker: View {
    @Environment(\.colorScheme) private var scheme
    @Binding var selection: MerchEditorArea
    let variantCount: Int

    var body: some View {
        HStack {
            Picker(AppLocalized.text("shop.merch_editor_area_picker.editing_area", fallback: "Bearbeitungsbereich"), selection: $selection) {
                ForEach(MerchEditorArea.allCases) { area in
                    Text(area == .variants ? "Varianten (\(variantCount))" : area.rawValue).tag(area)
                }
            }
            .pickerStyle(.menu)
            Spacer(minLength: 8)
            Text("\((MerchEditorArea.allCases.firstIndex(of: selection) ?? 0) + 1) / \(MerchEditorArea.allCases.count)")
                .font(.inter(.caption).monospacedDigit()).foregroundStyle(.secondary)
                .accessibilityLabel(AppLocalized.format("shop.merch_editor_area_picker.area_of", fallback: "Bereich %1$@ von %2$@", "\((MerchEditorArea.allCases.firstIndex(of: selection) ?? 0) + 1)", "\(MerchEditorArea.allCases.count)"))
        }
        .padding(.horizontal)
        .frame(minHeight: SkydownLayout.minimumTouchTarget)
        .background(AppColors.cardBackground(for: scheme))
    }
}
