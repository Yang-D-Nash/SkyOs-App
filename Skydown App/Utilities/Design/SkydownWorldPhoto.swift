import SwiftUI

/// Photo and local light dissolve together, revealing the actual parent world.
/// Empty/loading/failed media without a fallback draw no substitute light patch.
struct SkydownWorldPhoto: View {
    let colorScheme: ColorScheme
    var world: SkydownAtmosphereWorld = .home
    var imageURL: String? = nil
    let imageName: String?
    var artDirection: SkydownPhotoArtDirection = .world
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        GeometryReader { geometry in
            if let value = imageURL?.trimmingCharacters(in: .whitespacesAndNewlines),
               !value.isEmpty, let url = URL(string: value) {
                // Premium-Audit 04.12.: ruhiger Platzhalter beim Laden, dann einmaliger weicher Fade (kein Loop).
                AsyncImage(url: url, transaction: Transaction(animation: reduceMotion ? nil : .easeOut(duration: 0.45))) { phase in
                    if case .success(let image) = phase {
                        feathered(image, size: geometry.size).transition(.opacity)
                    } else {
                        bundledPhoto(size: geometry.size, loading: true).transition(.opacity)
                    }
                }
            } else {
                bundledPhoto(size: geometry.size)
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    @ViewBuilder private func bundledPhoto(size: CGSize, loading: Bool = false) -> some View {
        if let imageName, !imageName.isEmpty {
            feathered(Image(imageName), size: size)
        } else if loading {
            // Statische Weltfarbe statt leerer Fläche, bis das Kampagnenbild da ist.
            LinearGradient(colors: [world.palette(for: colorScheme).key.opacity(0.28), .clear],
                startPoint: .top, endPoint: .bottom)
                .frame(width: size.width, height: size.height)
        } else {
            Color.clear
        }
    }

    private func feathered(_ image: Image, size: CGSize) -> some View {
        image.resizable().scaledToFill()
            .alignmentGuide(.top) { dimensions in
                max(0, dimensions.height - size.height) * artDirection.verticalAnchor
            }
            .frame(width: size.width, height: size.height, alignment: .top)
            .clipped()
            .overlay(Color.black.opacity(SkydownCinemaTokens.photoInk))
            .overlay {
                LinearGradient(colors: [
                    world.palette(for: colorScheme).key.opacity(SkydownCinemaTokens.photoWorldLight),
                    .clear
                ], startPoint: .top, endPoint: .bottom)
            }
            .mask {
                LinearGradient(stops: [
                    .init(color: .clear, location: 0),
                    .init(color: .white, location: SkydownCinemaTokens.photoTopFull),
                    .init(color: .white, location: artDirection.fadeStart),
                    .init(color: .clear, location: artDirection.bottomClear),
                    .init(color: .clear, location: 1)
                ], startPoint: .top, endPoint: .bottom)
            }
            .mask {
                LinearGradient(stops: [
                    .init(color: .clear, location: 0),
                    .init(color: .white, location: artDirection.sideFull),
                    .init(color: .white, location: 1 - artDirection.sideFull),
                    .init(color: .clear, location: 1)
                ], startPoint: .leading, endPoint: .trailing)
            }
    }
}
