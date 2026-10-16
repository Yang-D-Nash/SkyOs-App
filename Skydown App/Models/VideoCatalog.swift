import Foundation

struct VideoCatalogMetadata: Equatable {
    var channel = ""
    var format = ""
    var category = ""
    var artists: [String] = []
    var songTitle = ""
    var songID = ""

    var normalized: Self {
        func clean(_ value: String, limit: Int = 100) -> String {
            String(value.trimmingCharacters(in: .whitespacesAndNewlines).prefix(limit))
        }
        return Self(channel: clean(channel), format: ["videos", "shorts", "streams"].contains(format) ? format : "",
                    category: VideoCatalogCategory(rawValue: category)?.rawValue ?? "",
                    artists: Array(Set(artists.map { clean($0) }.filter { !$0.isEmpty })).sorted().prefix(20).map { $0 },
                    songTitle: clean(songTitle, limit: 180), songID: clean(songID, limit: 256))
    }
}

enum VideoCatalogCategory: String, CaseIterable, Identifiable {
    case music, performance, backstage, film
    var id: String { rawValue }
    var title: String {
        switch self {
        case .music: return AppLocalized.text("video.catalog.music", fallback: "Musik")
        case .performance: return AppLocalized.text("video.catalog.performance", fallback: "Live & Performance")
        case .backstage: return AppLocalized.text("video.catalog.backstage", fallback: "Behind the Scenes")
        case .film: return AppLocalized.text("video.catalog.film", fallback: "Film & Projekte")
        }
    }
}

struct VideoCatalogQuery: Equatable {
    var text = ""
    var channel = ""
    var format = ""
    var category = ""
    var artist = ""
    var songID = ""
    var isActive: Bool { !text.isEmpty || !channel.isEmpty || !format.isEmpty || !category.isEmpty || !artist.isEmpty || !songID.isEmpty }

    func results(in videos: [SkydownVideoHubItem]) -> [SkydownVideoHubItem] {
        let tokens = text.split(whereSeparator: { $0.isWhitespace }).map { Self.fold(String($0)) }
        return videos.filter { video in
            let metadata = video.catalogMetadata
            let haystack = Self.fold(([video.title, video.projectName, video.notes, metadata.channel, metadata.songTitle]
                + video.catalogArtistLabels).joined(separator: " "))
            return (channel.isEmpty || video.catalogChannel == channel) &&
                (format.isEmpty || metadata.format == format) &&
                (category.isEmpty || metadata.category == category) &&
                (artist.isEmpty || video.catalogArtistLabels.contains(artist)) &&
                (songID.isEmpty || metadata.songID == songID) &&
                tokens.allSatisfy { haystack.contains($0) }
        }
    }

    static func fold(_ value: String) -> String {
        value.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: Locale(identifier: "de_DE"))
    }
}

extension SkydownVideoHubItem {
    var catalogChannel: String {
        if !catalogMetadata.channel.isEmpty { return catalogMetadata.channel }
        return ["Skydown", "ZweiZwei"].contains(projectName) ? projectName : ""
    }
    var catalogArtistLabels: [String] {
        if !catalogMetadata.artists.isEmpty { return catalogMetadata.artists }
        // Discovery labels only: literal credits in existing titles, not artist IDs/account ownership.
        let aliases: [(String, String)] = [("MAVE040", "MAVE040"), ("JANNO", "JANNO"), ("DANGU", "DANGU"),
            ("Tangajoe007", "Tangajoe007"), ("NICMA MUSIC", "NICMA MUSIC"), ("ThaDude", "ThaDude"),
            ("Yang D.Nash", "Yang D. Nash"), ("Yang D. Nash", "Yang D. Nash")]
        let labels = aliases.compactMap { alias, name -> String? in
            let pattern = "(?<![A-Za-z0-9])" + NSRegularExpression.escapedPattern(for: alias) + "(?![A-Za-z0-9])"
            return title.range(of: pattern, options: [.regularExpression, .caseInsensitive]) == nil ? nil : name
        }
        return Array(Set(labels)).sorted()
    }
}
