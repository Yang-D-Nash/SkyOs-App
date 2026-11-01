import SwiftUI

struct MerchInspectionControls: View {
    let scale: CGFloat
    let onZoomOut: () -> Void
    let onZoomIn: () -> Void
    let onReset: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            action("shop.image.zoom_out", fallback: "Verkleinern", symbol: "minus.magnifyingglass", enabled: scale > 1.01, action: onZoomOut)
            Text("\(Int((scale * 100).rounded()))%")
                .font(.subheadline.monospacedDigit()).frame(minWidth: 56)
                .accessibilityLabel(AppLocalized.text("shop.image.zoom_level", fallback: "Zoom"))
                .accessibilityValue("\(Int((scale * 100).rounded()))%")
            action("shop.image.zoom_in", fallback: "Vergrößern", symbol: "plus.magnifyingglass", enabled: scale < 3.99, action: onZoomIn)
            action("shop.image.reset", fallback: "Zoom zurücksetzen", symbol: "arrow.counterclockwise", enabled: scale > 1.01, action: onReset)
        }
        .foregroundStyle(.white).buttonStyle(.bordered).controlSize(.regular)
        .padding(.vertical, 8)
    }

    private func action(_ key: String, fallback: String, symbol: String, enabled: Bool,
                        action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Label(AppLocalized.text(key, fallback: fallback), systemImage: symbol)
                .labelStyle(.iconOnly).frame(minWidth: 44, minHeight: 44)
        }
        .disabled(!enabled).opacity(enabled ? 1 : 0.35)
    }
}
