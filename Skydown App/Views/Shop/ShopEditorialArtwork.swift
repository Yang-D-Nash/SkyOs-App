import SwiftUI

/// Catalog imagery only. Fallback does not invent a product mockup.
struct ShopEditorialArtwork: View {
    let urlString: String
    let colorScheme: ColorScheme
    var blendsWithWorld: Bool = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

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
                if let url = URL(string: urlString.trimmingCharacters(in: .whitespacesAndNewlines)),
                   url.host?.isEmpty == false, ["https", "http"].contains(url.scheme?.lowercased() ?? "") {
                    AsyncImage(url: url) { phase in
                        switch phase {
                        case .success(let image):
                            // Foto füllt die Fläche als ein abgerundeter Print – keine Bühne als zweiter Rahmen.
                            image.resizable().scaledToFit()
                                .clipShape(RoundedRectangle(cornerRadius: SkydownLayout.denseRadius, style: .continuous))
                        case .empty:
                            if reduceMotion {
                                Image(systemName: "hourglass").foregroundStyle(AppColors.secondaryText(for: colorScheme))
                            } else {
                                ProgressView().tint(AppColors.secondaryText(for: colorScheme))
                            }
                        default:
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
