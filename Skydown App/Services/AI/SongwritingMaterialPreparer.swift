import AVFoundation
import CoreTransferable
import UIKit
import UniformTypeIdentifiers

/// Macht Fotos, Sprachmemos und Videos klein genug für den Co-Writer (Callable-Limit 10 MB):
/// Fotos → JPEG ≤ 1600 px, Audio → AAC/M4A (erste 5 Minuten), Video → Ton + 3 Standbilder.
/// Läuft komplett abseits des Main-Threads; Zwischendateien liegen im Temp-Ordner und werden sofort gelöscht.
enum SongwritingMaterialPreparer {
    static let maxAudioSeconds: Double = 300
    static let maxImageBytes = 1_500_000
    static let maxAudioBytes = 5_800_000

    enum PrepareError: LocalizedError {
        case unreadable, tooLarge, noAudio

        var errorDescription: String? {
            switch self {
            case .unreadable: "Die Datei konnte nicht gelesen werden."
            case .tooLarge: "Die Datei ist zu groß – nimm einen kürzeren Ausschnitt."
            case .noAudio: "In diesem Video ist keine Tonspur."
            }
        }
    }

    static func image(from data: Data, source: CoWriterMedia.Source = .file, label: String) async throws -> CoWriterMedia {
        try await Task.detached(priority: .userInitiated) {
            guard let image = UIImage(data: data) else { throw PrepareError.unreadable }
            let jpeg = try compressed(image)
            return CoWriterMedia(kind: .image, source: source, data: jpeg, mimeType: "image/jpeg", label: label)
        }.value
    }

    static func audio(at url: URL, source: CoWriterMedia.Source = .file, label: String) async throws -> CoWriterMedia {
        let asset = AVURLAsset(url: url)
        guard try await !asset.loadTracks(withMediaType: .audio).isEmpty else { throw PrepareError.noAudio }
        let duration = try await asset.load(.duration).seconds
        let output = FileManager.default.temporaryDirectory.appendingPathComponent("cowriter-\(UUID().uuidString).m4a")
        defer { try? FileManager.default.removeItem(at: output) }
        guard let session = AVAssetExportSession(asset: asset, presetName: AVAssetExportPresetAppleM4A) else {
            throw PrepareError.unreadable
        }
        let seconds = min(duration.isFinite ? duration : maxAudioSeconds, maxAudioSeconds)
        session.timeRange = CMTimeRange(start: .zero, duration: CMTime(seconds: seconds, preferredTimescale: 600))
        try await session.export(to: output, as: .m4a)
        let data = try Data(contentsOf: output)
        guard data.count <= maxAudioBytes else { throw PrepareError.tooLarge }
        return CoWriterMedia(kind: .audio, source: source, data: data, mimeType: "audio/mp4", label: label)
    }

    /// Video → Ton (falls vorhanden) + 3 Standbilder bei 15 %, 50 % und 85 % der Länge.
    static func video(at url: URL, label: String) async throws -> [CoWriterMedia] {
        let asset = AVURLAsset(url: url)
        let duration = try await asset.load(.duration).seconds
        let generator = AVAssetImageGenerator(asset: asset)
        generator.appliesPreferredTrackTransform = true
        generator.maximumSize = CGSize(width: 1280, height: 1280)
        var media: [CoWriterMedia] = []
        for (index, fraction) in [0.15, 0.5, 0.85].enumerated() where duration.isFinite && duration > 0 {
            let time = CMTime(seconds: duration * fraction, preferredTimescale: 600)
            if let frame = try? await generator.image(at: time).image {
                let jpeg = try compressed(UIImage(cgImage: frame))
                media.append(CoWriterMedia(kind: .image, source: .video, data: jpeg, mimeType: "image/jpeg",
                                           label: "\(label) · Bild \(index + 1)"))
            }
        }
        if let sound = try? await audio(at: url, source: .video, label: "\(label) · Ton") { media.append(sound) }
        guard !media.isEmpty else { throw PrepareError.unreadable }
        return media
    }

    private static func compressed(_ image: UIImage) throws -> Data {
        let longest = max(image.size.width, image.size.height)
        let scale = min(1, 1600 / max(longest, 1))
        let size = CGSize(width: image.size.width * scale, height: image.size.height * scale)
        let format = UIGraphicsImageRendererFormat.default()
        format.scale = 1
        let resized = UIGraphicsImageRenderer(size: size, format: format).image { _ in
            image.draw(in: CGRect(origin: .zero, size: size))
        }
        for quality in [0.8, 0.65, 0.5] {
            if let data = resized.jpegData(compressionQuality: quality), data.count <= maxImageBytes { return data }
        }
        throw PrepareError.tooLarge
    }
}

/// Video aus dem Foto-Picker als Datei (nicht als Daten im Speicher).
struct CoWriterPickedMovie: Transferable {
    let url: URL

    static var transferRepresentation: some TransferRepresentation {
        FileRepresentation(contentType: .movie) { movie in
            SentTransferredFile(movie.url)
        } importing: { received in
            let copy = FileManager.default.temporaryDirectory
                .appendingPathComponent("cowriter-\(UUID().uuidString).\(received.file.pathExtension)")
            try FileManager.default.copyItem(at: received.file, to: copy)
            return CoWriterPickedMovie(url: copy)
        }
    }
}
