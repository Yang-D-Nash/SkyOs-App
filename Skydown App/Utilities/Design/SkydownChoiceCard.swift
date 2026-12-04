import SwiftUI

/// Selection UI only. The caller owns selection, persistence and business rules.
struct SkydownChoiceCard: View {
    let title: String
    let subtitle: String
    let isSelected: Bool
    let colorScheme: ColorScheme
    let onSelect: () -> Void
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.colorSchemeContrast) private var contrast

    var body: some View {
        let tokens = SkydownChoiceTokens(
            colorScheme: colorScheme,
            isSelected: isSelected,
            increasedContrast: contrast == .increased
        )
        Button(action: onSelect) {
            HStack(spacing: SkydownLayout.stackSpacingCompact) {
                VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingHairline) {
                    Text(title).font(tokens.titleFont)
                    Text(subtitle)
                        .font(tokens.supportingFont)
                        .foregroundStyle(tokens.supportingText)
                }
                .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: SkydownLayout.stackSpacingMicro)
                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .contentTransition(.symbolEffect(.replace))
                    .animation(SkydownMotion.microInteraction, value: isSelected)
                    .accessibilityHidden(true)
            }
            .foregroundStyle(tokens.foreground)
            .padding(.horizontal, tokens.horizontalInset)
            .padding(.vertical, tokens.verticalInset)
            .frame(maxWidth: .infinity, minHeight: tokens.minimumHeight)
            .background(tokens.background, in: RoundedRectangle(cornerRadius: tokens.radius))
            .overlay {
                RoundedRectangle(cornerRadius: tokens.radius)
                    .stroke(tokens.border, lineWidth: tokens.borderWidth)
            }
            .contentShape(RoundedRectangle(cornerRadius: tokens.radius))
        }
        .buttonStyle(.plain)
        .skydownTactileAction()
        .animation(reduceMotion ? nil : SkydownMotion.microInteraction, value: isSelected)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

#Preview("Choice states") {
    ScrollView {
        ForEach([ColorScheme.light, .dark], id: \.self) { scheme in
            VStack {
                SkydownChoiceCard(title: "Selected", subtitle: "Current choice", isSelected: true, colorScheme: scheme, onSelect: {})
                SkydownChoiceCard(title: "Available", subtitle: "Choose this option", isSelected: false, colorScheme: scheme, onSelect: {})
            }
            .padding()
            .environment(\.colorScheme, scheme)
        }
    }
}
