// Local editorial aid. Originals are read-only; refuses to overwrite output.
import AppKit
import ImageIO

let args = Array(CommandLine.arguments.dropFirst())
guard args.count >= 2 else {
    fputs("Usage: swift scripts/photo_contact_sheet.swift OUTPUT.jpg INPUT.jpg ... (max 24)\n", stderr)
    exit(1)
}
let output = URL(fileURLWithPath: args[0])
let inputs = Array(args.dropFirst())
guard inputs.count <= 24, !FileManager.default.fileExists(atPath: output.path) else {
    fputs("Too many inputs or output already exists.\n", stderr)
    exit(1)
}
let columns = 4, width = 360, height = 270
let rows = (inputs.count + columns - 1) / columns
let canvas = NSImage(size: NSSize(width: columns * width, height: rows * height))
canvas.lockFocus()
NSColor.black.setFill()
NSRect(origin: .zero, size: canvas.size).fill()
for (index, input) in inputs.enumerated() {
    let url = URL(fileURLWithPath: input)
    guard let source = CGImageSourceCreateWithURL(url as CFURL, nil),
          let thumbnail = CGImageSourceCreateThumbnailAtIndex(source, 0, [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceThumbnailMaxPixelSize: 700
          ] as CFDictionary) else {
        fputs("Cannot decode: \(url.lastPathComponent)\n", stderr)
        exit(1)
    }
    let x = (index % columns) * width
    let y = (rows - 1 - index / columns) * height
    let scale = min(350.0 / Double(thumbnail.width), 240.0 / Double(thumbnail.height))
    let size = NSSize(width: Double(thumbnail.width) * scale, height: Double(thumbnail.height) * scale)
    NSImage(cgImage: thumbnail, size: size).draw(in: NSRect(
        x: Double(x) + (360 - size.width) / 2, y: Double(y) + 25 + (240 - size.height) / 2,
        width: size.width, height: size.height))
    (url.lastPathComponent as NSString).draw(at: NSPoint(x: x + 8, y: y + 5), withAttributes: [
        .font: NSFont.monospacedSystemFont(ofSize: 13, weight: .regular),
        .foregroundColor: NSColor.white
    ])
}
canvas.unlockFocus()
guard let tiff = canvas.tiffRepresentation, let bitmap = NSBitmapImageRep(data: tiff),
      let jpeg = bitmap.representation(using: .jpeg, properties: [.compressionFactor: 0.85]) else { exit(1) }
try jpeg.write(to: output, options: .withoutOverwriting)
print("Created local review sheet: \(output.path). No selection or upload performed.")
