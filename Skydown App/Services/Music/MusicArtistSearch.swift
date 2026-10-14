import Foundation

enum MusicArtistSearch {
    static func filter(_ artists: [String], query: String) -> [String] {
        let value = normalize(query)
        return value.isEmpty ? artists : artists.filter { normalize($0).contains(value) }
    }

    private static func normalize(_ value: String) -> String {
        value.folding(options: [.diacriticInsensitive, .caseInsensitive], locale: Locale(identifier: "en_US_POSIX"))
            .split(whereSeparator: \.isWhitespace).joined(separator: " ")
    }
}
