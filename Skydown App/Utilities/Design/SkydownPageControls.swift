import SwiftUI

/// Explicit page changes; never appends content automatically while scrolling.
struct SkydownPageControls: View {
    @Binding var page: Int
    let pageCount: Int
    private var count: Int { max(1, pageCount) }
    private var current: Int { min(max(0, page), count - 1) }

    var body: some View {
        HStack {
            Button { page = max(0, current - 1) } label: {
                Image(systemName: "chevron.backward").frame(minWidth: SkydownActionTokens.minimumTarget, minHeight: SkydownActionTokens.minimumTarget)
            }
            .accessibilityLabel(AppLocalized.text("pagination.previous", fallback: "Previous page"))
            .disabled(current == 0)
            Spacer()
            Text("\(current + 1) / \(count)")
                .font(.inter(.caption).monospacedDigit())
                .accessibilityLabel(AppLocalized.text("pagination.page", fallback: "Page") + " \(current + 1) / \(count)")
            Spacer()
            Button { page = min(count - 1, current + 1) } label: {
                Image(systemName: "chevron.forward").frame(minWidth: SkydownActionTokens.minimumTarget, minHeight: SkydownActionTokens.minimumTarget)
            }
            .accessibilityLabel(AppLocalized.text("pagination.next", fallback: "Next page"))
            .disabled(current == count - 1)
        }
    }
}
