// Local editorial frame extraction. Never modifies the input or overwrites an output.
import Foundation
import AVFoundation
import ImageIO
import UniformTypeIdentifiers

let args = CommandLine.arguments
guard args.count == 4, let seconds = Double(args[2]), seconds.isFinite, seconds >= 0 else {
    fatalError("Usage: swift extract_media_poster.swift INPUT SECONDS OUTPUT.jpg")
}
let input = URL(fileURLWithPath: args[1])
let output = URL(fileURLWithPath: args[3])
guard FileManager.default.fileExists(atPath: input.path),
      !FileManager.default.fileExists(atPath: output.path),
      output.pathExtension.lowercased() == "jpg" else {
    fatalError("Input missing or output already exists/not JPEG")
}
let generator = AVAssetImageGenerator(asset: AVURLAsset(url: input))
generator.appliesPreferredTrackTransform = true
generator.maximumSize = CGSize(width: 1600, height: 1600)
generator.requestedTimeToleranceBefore = .zero
generator.requestedTimeToleranceAfter = .zero
let result = try await generator.image(at: CMTime(seconds: seconds, preferredTimescale: 600))
let frame = result.image
guard let destination = CGImageDestinationCreateWithURL(output as CFURL, UTType.jpeg.identifier as CFString, 1, nil) else {
    fatalError("Cannot create JPEG")
}
CGImageDestinationAddImage(destination, frame, [kCGImageDestinationLossyCompressionQuality: 0.60] as CFDictionary)
guard CGImageDestinationFinalize(destination) else { fatalError("JPEG encoding failed") }
print("Frame \(result.actualTime.seconds)s · \(frame.width)×\(frame.height) · \(output.path)")
