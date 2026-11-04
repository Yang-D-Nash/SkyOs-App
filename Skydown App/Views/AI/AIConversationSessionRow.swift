import SwiftUI

struct AIConversationSessionRow: View {
    let session: AIScriptHistorySessionSummary
    let isSelected: Bool
    let accent: Color
    let colorScheme: ColorScheme
    @Environment(\.dynamicTypeSize) private var typeSize

    private var countLabel: String {
        switch session.promptCount {
        case 0: return AppLocalized.text("ai.history.not_loaded", fallback: "Messages load when opened")
        case 1: return AppLocalized.text("ai.history.one_loaded", fallback: "1 loaded request")
        default: return String(format: AppLocalized.text("ai.history.n_loaded", fallback: "%d loaded requests"), session.promptCount)
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingDense) {
            HStack(alignment: .top) {
                Text(session.title).font(.subheadline.weight(.bold)).foregroundStyle(AppColors.text(for: colorScheme))
                    .lineLimit(typeSize.isAccessibilitySize ? nil : 2)
                Spacer(minLength: 0)
                if isSelected {
                    Image(systemName: "checkmark.circle.fill").foregroundStyle(accent).accessibilityHidden(true)
                }
            }
            Text(session.preview.isEmpty
                ? AppLocalized.text("ai.history.preview", fallback: "Open chat to load its messages.") : session.preview)
                .font(.caption.weight(.semibold)).foregroundStyle(AppColors.secondaryText(for: colorScheme))
                .multilineTextAlignment(.leading).lineLimit(typeSize.isAccessibilitySize ? nil : 2)
            Text(countLabel).font(.caption2.weight(.bold))
                .foregroundStyle(isSelected ? accent : AppColors.secondaryText(for: colorScheme))
        }
        .padding(SkydownLayout.stackSpacingRelaxed)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(LinearGradient(colors: [
            AppColors.secondaryBackground(for: colorScheme).opacity(colorScheme == .dark ? 0.74 : 0.58),
            accent.opacity(isSelected ? 0.12 : 0.06)], startPoint: .topLeading, endPoint: .bottomTrailing),
            in: RoundedRectangle(cornerRadius: SkydownLayout.elevatedPanelRadius))
        .overlay(RoundedRectangle(cornerRadius: SkydownLayout.elevatedPanelRadius)
            .stroke(accent.opacity(isSelected ? 0.24 : 0.10), lineWidth: 1))
    }
}
