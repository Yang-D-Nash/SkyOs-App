import SwiftUI

/// Catalog imagery only. Fallback does not invent a product mockup.
struct ShopEditorialArtwork: View {
    let urlString: String
    let colorScheme: ColorScheme

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                AppColors.secondaryBackground(for: colorScheme)
                if let url = URL(string: urlString), ["https", "http"].contains(url.scheme?.lowercased() ?? "") {
                    AsyncImage(url: url) { phase in
                        if let image = phase.image {
                            image.resizable().scaledToFit()
                        } else {
                            placeholder
                        }
                    }
                } else {
                    placeholder
                }
            }
            .frame(width: geometry.size.width, height: geometry.size.height)
            .clipped()
        }
        .clipShape(RoundedRectangle(cornerRadius: SkydownLayout.denseRadius))
        .accessibilityHidden(true)
    }

    private var placeholder: some View {
        Image(systemName: "tshirt")
            .font(.largeTitle)
            .foregroundStyle(AppColors.secondaryText(for: colorScheme))
    }
}
