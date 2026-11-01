import Foundation

/// Home composition only; the shared media formatter preserves provider precision.
func homeReleaseLine(collectionName: String?, releaseDate: String?, locale: Locale = .current) -> String {
    let collection = collectionName?.trimmingCharacters(in: .whitespacesAndNewlines)
    return [collection, skydownReleaseDateText(releaseDate, locale: locale)]
        .compactMap { $0 }.filter { !$0.isEmpty }.joined(separator: " · ")
}
