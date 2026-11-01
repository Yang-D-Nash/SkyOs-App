import SwiftUI

struct MerchGalleryNavigation: View {
    let current: Int
    let count: Int
    let onSelect: (Int) -> Void

    var body: some View {
        HStack(spacing: 20) {
            Button { onSelect(current - 1) } label: {
                Label(AppLocalized.text("shop.image.previous", fallback: "Vorheriges Bild"), systemImage: "chevron.left")
                    .frame(minWidth: 44, minHeight: 44)
            }.disabled(current <= 0)
            Text(String(format: AppLocalized.text("shop.image.position", fallback: "Bild %d von %d"), count == 0 ? 0 : current + 1, count))
                .font(.subheadline.monospacedDigit())
            Button { onSelect(current + 1) } label: {
                Label(AppLocalized.text("shop.image.next", fallback: "Nächstes Bild"), systemImage: "chevron.right")
                    .frame(minWidth: 44, minHeight: 44)
            }.disabled(current >= count - 1)
        }
        .labelStyle(.iconOnly).buttonStyle(.bordered).tint(.white).foregroundStyle(.white)
    }
}
