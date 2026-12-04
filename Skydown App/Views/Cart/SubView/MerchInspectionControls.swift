import SwiftUI

/// SKYDOWN Deep: Zoom-Steuerung als Glasknöpfe über dem Foto (iOS 26+); Zoomstufe zählt weich mit.
struct MerchInspectionControls: View {
    let scale: CGFloat
    let onZoomOut: () -> Void
    let onZoomIn: () -> Void
    let onReset: () -> Void

    var body: some View {
        SkydownGlassGroup(spacing: 12) {
            HStack(spacing: 12) {
                action("shop.image.zoom_out", fallback: "Verkleinern", symbol: "minus.magnifyingglass", enabled: scale > 1.01, action: onZoomOut)
                Text("\(Int((scale * 100).rounded()))%")
                    .font(.inter(.subheadline).monospacedDigit().weight(.semibold)).foregroundStyle(.white).frame(minWidth: 56)
                    .contentTransition(.numericText())
                    .accessibilityLabel(AppLocalized.text("shop.image.zoom_level", fallback: "Zoom"))
                    .accessibilityValue("\(Int((scale * 100).rounded()))%")
                action("shop.image.zoom_in", fallback: "Vergrößern", symbol: "plus.magnifyingglass", enabled: scale < 3.99, action: onZoomIn)
                action("shop.image.reset", fallback: "Zoom zurücksetzen", symbol: "arrow.counterclockwise", enabled: scale > 1.01, action: onReset)
            }
        }
        .padding(.vertical, 8)
    }

    private func action(_ key: String, fallback: String, symbol: String, enabled: Bool,
                        action: @escaping () -> Void) -> some View {
        SkydownGlassIconButton(title: AppLocalized.text(key, fallback: fallback), systemImage: symbol,
                               isEnabled: enabled, action: action)
    }
}
