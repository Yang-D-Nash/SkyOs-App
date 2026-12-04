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
            Picker("Bearbeitungsbereich", selection: $selection) {
                ForEach(MerchEditorArea.allCases) { area in
                    Text(area == .variants ? "Varianten (\(variantCount))" : area.rawValue).tag(area)
                }
            }
            .pickerStyle(.menu)
            Spacer(minLength: 8)
            Text("\((MerchEditorArea.allCases.firstIndex(of: selection) ?? 0) + 1) / \(MerchEditorArea.allCases.count)")
                .font(.inter(.caption).monospacedDigit()).foregroundStyle(.secondary)
                .accessibilityLabel("Bereich \((MerchEditorArea.allCases.firstIndex(of: selection) ?? 0) + 1) von \(MerchEditorArea.allCases.count)")
        }
        .padding(.horizontal)
        .frame(minHeight: SkydownLayout.minimumTouchTarget)
        .background(AppColors.cardBackground(for: scheme))
    }
}
