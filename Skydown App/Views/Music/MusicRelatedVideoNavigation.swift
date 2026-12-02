import SwiftUI

/// Navigate the local clip window without selecting or playing another work.
struct MusicRelatedVideoNavigation: View {
    let total: Int
    let selectedIndex: Int?
    @Binding var window: MusicRelatedVideoWindow

    var body: some View {
        VStack(spacing: 0) {
            SkydownPageControls(page: Binding(get: { window.currentPage(total: total) },
                set: { window.move(to: $0, total: total) }), pageCount: window.pageCount(total: total))
                .accessibilityIdentifier("music.related.pages")
            if let selectedIndex, selectedIndex >= 0, selectedIndex < total,
               !window.visibleRange(total: total).contains(selectedIndex) {
                Button {
                    window.enter(total: total, selectedIndex: selectedIndex)
                } label: {
                    Text(AppLocalized.text("music.related.show_selected", fallback: "Show selection"))
                        .font(AppTypography.bodyCaption)
                        .frame(maxWidth: .infinity, minHeight: SkydownActionTokens.minimumTarget)
                        .contentShape(Rectangle())
                }
                .buttonStyle(SkydownTactileButtonStyle())
                .accessibilityIdentifier("music.related.show_selected")
            }
        }
    }
}
