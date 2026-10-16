import Foundation

enum MerchSizeGuideCatalog {
    private struct Manifest: Decodable {
        let schemaVersion: Int
        let guides: [String: MerchSizeGuide]
    }

    static func load() throws -> [String: MerchSizeGuide] {
        guard let file = Bundle.main.url(forResource: "merch-size-guides-20261016", withExtension: "json") else {
            throw invalidGuide()
        }
        let manifest = try JSONDecoder().decode(Manifest.self, from: Data(contentsOf: file))
        guard manifest.schemaVersion == 1,
              Set(manifest.guides.keys) == Set(MerchCollectionSeed.pieces.map(\.id)),
              manifest.guides.values.allSatisfy(\.isValid) else { throw invalidGuide() }
        return manifest.guides
    }

    private static func invalidGuide() -> NSError {
        NSError(domain: "MerchSizeGuide", code: 400, userInfo: [
            NSLocalizedDescriptionKey: "Die Größentabellen fehlen oder sind ungültig. Bitte App-Paket prüfen."
        ])
    }
}
