import Foundation
import CoreImage
import CoreGraphics

// Apply existing production LUTs to one archived log still, without altering the source.
let args = CommandLine.arguments
guard args.count >= 4 else { fatalError("usage: swift ... still output-dir lut...") }
let input = URL(fileURLWithPath: args[1])
let output = URL(fileURLWithPath: args[2], isDirectory: true)
let none = NSNull()
let ctx = CIContext(options: [.workingColorSpace: none, .outputColorSpace: none])
let space = CGColorSpace(name: CGColorSpace.sRGB)!
guard let source = CIImage(contentsOf: input, options: [.colorSpace: none]) else { fatalError("image") }
let factor = min(1, 1500 / source.extent.width)
let frame = source.transformed(by: CGAffineTransform(scaleX: factor, y: factor))
try ctx.writeJPEGRepresentation(of: frame, to: output.appendingPathComponent("source.jpg"), colorSpace: space)
var outputs: [CIImage] = []
for (i, spec) in args.dropFirst(3).enumerated() {
    let chain = spec.hasPrefix("+")
    let path = chain ? String(spec.dropFirst()) : spec
    let rows = try String(contentsOfFile: path, encoding: .utf8).split(whereSeparator: \.isNewline)
    var dimension = 0
    var values: [Float] = []
    for row in rows {
        let fields = row.split(whereSeparator: \.isWhitespace)
        if fields.first == "LUT_3D_SIZE", fields.count == 2 { dimension = Int(fields[1]) ?? 0 }
        if fields.count == 3, let r = Float(fields[0]), let g = Float(fields[1]), let b = Float(fields[2]) {
            values.append(contentsOf: [r, g, b, 1])
        }
    }
    guard dimension > 1, values.count == 4 * dimension * dimension * dimension else { fatalError("invalid LUT") }
    let data = values.withUnsafeBufferPointer { Data(buffer: $0) }
    let graded = (chain ? outputs[0] : frame).applyingFilter("CIColorCube", parameters: ["inputCubeDimension": dimension, "inputCubeData": data])
    outputs.append(graded)
    try ctx.writeJPEGRepresentation(of: graded, to: output.appendingPathComponent("look-\(i).jpg"), colorSpace: space)
}
