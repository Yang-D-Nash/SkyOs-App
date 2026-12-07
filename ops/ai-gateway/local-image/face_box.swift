// Godai: findet das größte Gesicht in einem Bild (stdin, PNG/JPEG) mit Apples Vision-Framework, lokal und offline.
// Ausgabe: "x y w h" in Pixeln, Ursprung oben links; leer, wenn kein Gesicht gefunden wurde.
// Wird von godai_flux_service.py aufgerufen, damit das Gesicht die Referenz ausfüllt. Kein Speichern, kein Netz.
import Foundation
import ImageIO
import Vision

let data = FileHandle.standardInput.readDataToEndOfFile()
guard let source = CGImageSourceCreateWithData(data as CFData, nil),
      let image = CGImageSourceCreateImageAtIndex(source, 0, nil) else { exit(1) }

let request = VNDetectFaceRectanglesRequest()
try VNImageRequestHandler(cgImage: image, options: [:]).perform([request])
guard let face = (request.results ?? []).max(by: {
  $0.boundingBox.width * $0.boundingBox.height < $1.boundingBox.width * $1.boundingBox.height
}) else { exit(0) }

let width = Double(image.width), height = Double(image.height), box = face.boundingBox
print(Int(box.minX * width), Int((1 - box.maxY) * height), Int(box.width * width), Int(box.height * height))
