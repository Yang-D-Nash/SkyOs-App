import SwiftUI

/// Catalog imagery only. Fallback does not invent a product mockup.
struct ShopEditorialArtwork: View {
    let urlString: String
    let colorScheme: ColorScheme
    var blendsWithWorld: Bool = false

    var body: some View {
        if blendsWithWorld {
            fittedArtwork
        } else {
            fittedArtwork
                .background(AppColors.secondaryBackground(for: colorScheme))
                .clipShape(RoundedRectangle(cornerRadius: SkydownLayout.denseRadius))
        }
    }

    /// Only the surrounding stage changes; product pixels, prints and fit remain untouched.
    private var fittedArtwork: some View {
        GeometryReader { geometry in
            ZStack {
                if let url = URL(string: urlString), ["https", "http"].contains(url.scheme?.lowercased() ?? "") {
                    AsyncImage(url: url) { phase in
                        if let image = phase.image {
                            image.resizable().scaledToFit().padding(8)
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
        .accessibilityHidden(true)
    }

    private var placeholder: some View {
        Image(systemName: "tshirt")
            .font(.largeTitle)
            .foregroundStyle(AppColors.secondaryText(for: colorScheme))
    }
}
