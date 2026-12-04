import SwiftUI

/// Eine Verlaufszeile wie bei ChatGPT/Claude/Gemini (Owner 04.12.): Titel, wann, worum es ging – ohne Kasten
/// und ohne Lade-Fachsprache. Ein Chat ohne eigenen Titel heißt nach seiner ersten Frage, sonst nach seinem Datum.
struct AIConversationSessionRow: View {
    let session: AIScriptHistorySessionSummary
    let isSelected: Bool
    let accent: Color
    let colorScheme: ColorScheme
    @Environment(\.dynamicTypeSize) private var typeSize

    private var hasOwnTitle: Bool { session.title != AIScriptHistoryStore.defaultSessionTitle }

    private var displayTitle: String {
        if hasOwnTitle { return session.title }
        if !session.preview.isEmpty { return session.preview }
        return String(format: AppLocalized.text("ai.history.untitled_format", fallback: "Chat from %@"),
                      session.updatedAt.formatted(date: .abbreviated, time: .omitted))
    }

    private var detail: String {
        let when = session.updatedAt.formatted(.relative(presentation: .named))
        return hasOwnTitle && !session.preview.isEmpty && session.preview != session.title ? "\(when) · \(session.preview)" : when
    }

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: SkydownLayout.stackSpacingPill) {
            VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingHairline) {
                Text(displayTitle).font(.inter(.body).weight(isSelected ? .semibold : .regular))
                    .foregroundStyle(AppColors.text(for: colorScheme))
                    .lineLimit(typeSize.isAccessibilitySize ? nil : 1)
                Text(detail).font(.inter(.footnote)).foregroundStyle(AppColors.secondaryText(for: colorScheme))
                    .lineLimit(typeSize.isAccessibilitySize ? nil : 1)
            }
            Spacer(minLength: 0)
            if isSelected {
                Image(systemName: "checkmark").font(.footnote.weight(.semibold)).foregroundStyle(accent).accessibilityHidden(true)
            }
        }
        .padding(.vertical, SkydownLayout.stackSpacingPill)
        .frame(maxWidth: .infinity, minHeight: SkydownLayout.minimumTouchTarget, alignment: .leading)
        .contentShape(Rectangle())
        .overlay(alignment: .bottom) {
            Rectangle().fill(AppColors.secondaryText(for: colorScheme).opacity(0.18)).frame(height: 0.5)
        }
    }
}
