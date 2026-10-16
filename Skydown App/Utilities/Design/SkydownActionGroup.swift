import SwiftUI

/// Preserves child identity while adapting action order to Dynamic Type.
/// Does not own button state, actions or persistence.
struct SkydownActionGroup<Content: View>: View {
    var spacing: CGFloat = SkydownLayout.stackSpacingMicro
    @ViewBuilder let content: Content
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let layout = typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: spacing))
            : AnyLayout(HStackLayout(spacing: spacing))
        layout { content }
    }
}

#Preview("Adaptive actions") {
    VStack {
        SkydownActionGroup {
            Button("Create a reminder") {}
            Button("Create a task") {}
            Button("Create a note") {}
        }
    }
    .padding()
    .dynamicTypeSize(.accessibility2)
}
