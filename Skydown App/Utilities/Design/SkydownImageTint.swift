import SwiftUI
import CoreImage

/// Dominant tone of a remote photograph, used to colour a page like the image it shows.
/// Decorative only: a failed or slow download simply leaves the world colours in place.
@MainActor
final class SkydownImageTintModel: ObservableObject {
    @Published private(set) var color: Color?
    private var requestedURL: URL?
    private static var cache: [URL: [Double]] = [:]

    func load(_ value: String?) async {
        let raw = value?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        guard !raw.isEmpty, let url = URL(string: raw) else {
            requestedURL = nil
            color = nil
            return
        }
        guard url != requestedURL else { return }
        requestedURL = url
        color = nil
        if let cached = Self.cache[url] {
            color = Self.color(cached)
            return
        }
        // AsyncImage already uses the shared URL cache, so this normally reads the same bytes.
        guard let (data, _) = try? await URLSession.shared.data(from: url), !Task.isCancelled else { return }
        let channels = await Task.detached(priority: .utility) { Self.averageChannels(of: data) }.value
        guard requestedURL == url, let channels else { return }
        Self.cache[url] = channels
        color = Self.color(channels)
    }

    private static func color(_ channels: [Double]) -> Color {
        Color(red: channels[0], green: channels[1], blue: channels[2])
    }

    nonisolated private static func averageChannels(of data: Data) -> [Double]? {
        guard let image = CIImage(data: data), !image.extent.isEmpty,
              let filter = CIFilter(name: "CIAreaAverage", parameters: [
                  kCIInputImageKey: image,
                  kCIInputExtentKey: CIVector(cgRect: image.extent)
              ]),
              let output = filter.outputImage else { return nil }
        var pixel = [UInt8](repeating: 0, count: 4)
        CIContext(options: [.workingColorSpace: NSNull()]).render(
            output, toBitmap: &pixel, rowBytes: 4,
            bounds: CGRect(x: 0, y: 0, width: 1, height: 1), format: .RGBA8, colorSpace: nil
        )
        return pixel.prefix(3).map { Double($0) / 255 }
    }
}

/// Page wash in the photograph's tone. Dark mode caps brightness so light text keeps its contrast.
struct SkydownImageTintWash: View {
    let tint: Color?
    let colorScheme: ColorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.colorSchemeContrast) private var contrast

    var body: some View {
        LinearGradient(
            colors: [resolved.opacity(strength), resolved.opacity(strength * 0.45), .clear],
            startPoint: .top, endPoint: .bottom
        )
        .opacity(tint == nil || contrast == .increased ? 0 : 1)
        .animation(reduceMotion ? nil : .easeInOut(duration: 0.6), value: tint)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    private var strength: Double { colorScheme == .dark ? 0.55 : 0.24 }

    private var resolved: Color {
        guard let tint else { return .clear }
        guard colorScheme == .dark else { return tint }
        let ui = UIColor(tint)
        var red: CGFloat = 0, green: CGFloat = 0, blue: CGFloat = 0, alpha: CGFloat = 0
        ui.getRed(&red, green: &green, blue: &blue, alpha: &alpha)
        let peak = max(red, green, blue, 0.001)
        let scale = min(1, 0.45 / peak)
        return Color(red: red * scale, green: green * scale, blue: blue * scale)
    }
}
