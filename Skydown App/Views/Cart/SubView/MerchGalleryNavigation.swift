import SwiftUI

/// SKYDOWN Deep: Glasknöpfe über dem Foto (iOS 26+), dazwischen die Position als ruhige Kapsel.
struct MerchGalleryNavigation: View {
    let current: Int
    let count: Int
    let onSelect: (Int) -> Void

    var body: some View {
        SkydownGlassGroup(spacing: 14) {
            HStack(spacing: 14) {
                SkydownGlassIconButton(title: AppLocalized.text("shop.image.previous", fallback: "Vorheriges Bild"),
                                       systemImage: "chevron.left", isEnabled: current > 0) { onSelect(current - 1) }
                Text(String(format: AppLocalized.text("shop.image.position", fallback: "Bild %d von %d"), count == 0 ? 0 : current + 1, count))
                    .font(.inter(.subheadline).monospacedDigit().weight(.semibold)).foregroundStyle(.white)
                    .lineLimit(1).padding(.horizontal, 14).frame(minHeight: SkydownLayout.minimumTouchTarget)
                    .skydownGlass(in: Capsule(), tint: .black.opacity(0.28), interactive: false) {
                        Capsule().fill(Color.black.opacity(0.32))
                    }
                    .contentTransition(.numericText())
                SkydownGlassIconButton(title: AppLocalized.text("shop.image.next", fallback: "Nächstes Bild"),
                                       systemImage: "chevron.right", isEnabled: current < count - 1) { onSelect(current + 1) }
            }
        }
    }
}
