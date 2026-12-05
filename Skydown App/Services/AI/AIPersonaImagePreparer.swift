import UIKit

/// Bereitet ein vom Owner gewähltes Foto für die Personen-Auswahl vor: Referenz (lange Seite höchstens
/// 1536 px, JPEG ≤ 4 MB) und Vorschaubild (256 px, JPEG ≤ 256 KB). Metadaten (z. B. Ort) fallen durch das
/// Neuzeichnen weg. Nur im Speicher, nichts wird lokal abgelegt.
enum AIPersonaImagePreparer {
    struct Prepared {
        let reference: Data
        let preview: Data
    }

    static func prepare(_ data: Data) -> Prepared? {
        guard let image = UIImage(data: data),
              let reference = jpeg(image, maxSide: 1536, maxBytes: 4 * 1024 * 1024),
              let preview = jpeg(image, maxSide: 256, maxBytes: 256 * 1024, squareCrop: true) else { return nil }
        return Prepared(reference: reference, preview: preview)
    }

    private static func jpeg(_ image: UIImage, maxSide: CGFloat, maxBytes: Int, squareCrop: Bool = false) -> Data? {
        let source = image.size
        guard source.width > 0, source.height > 0 else { return nil }
        let cropSide = min(source.width, source.height)
        let drawSize = squareCrop ? CGSize(width: cropSide, height: cropSide) : source
        let scale = min(1, maxSide / max(drawSize.width, drawSize.height))
        let target = CGSize(width: (drawSize.width * scale).rounded(), height: (drawSize.height * scale).rounded())
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = true
        let rendered = UIGraphicsImageRenderer(size: target, format: format).image { _ in
            let origin = squareCrop
                ? CGPoint(x: -(source.width - cropSide) / 2 * scale, y: -(source.height - cropSide) / 2 * scale)
                : .zero
            image.draw(in: CGRect(origin: origin, size: CGSize(width: source.width * scale, height: source.height * scale)))
        }
        for quality in [0.88, 0.8, 0.7, 0.6, 0.5] as [CGFloat] {
            if let data = rendered.jpegData(compressionQuality: quality), data.count <= maxBytes { return data }
        }
        return nil
    }
}
