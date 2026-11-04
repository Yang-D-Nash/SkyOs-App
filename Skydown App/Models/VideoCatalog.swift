import Foundation

struct VideoCatalogMetadata: Equatable {
    var channel = ""
    var format = ""
    var category = ""
    var artists: [String] = []
    var songTitle = ""
    var songID = ""

    /// A predictable identity makes a song-to-video relationship survive title edits,
    /// new clips and Firestore reads.  It is intentionally based on public catalogue
    /// data only – never on an artist account or permission identifier.
    static func inferredSongID(title: String, artists: [String]) -> String {
        let cleanTitle = songKey(title)
        guard !cleanTitle.isEmpty else { return "" }
        let cleanArtists = artists.map(songKey).filter { !$0.isEmpty }.sorted().joined(separator: "-")
        return "song:" + (cleanArtists.isEmpty ? cleanTitle : cleanArtists + "-" + cleanTitle)
    }

    static func songKey(_ value: String) -> String {
        value.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: Locale(identifier: "de_DE"))
            .lowercased()
            .components(separatedBy: CharacterSet.alphanumerics.inverted)
            .filter { !$0.isEmpty }
            .joined(separator: "-")
    }

    var normalized: Self {
        func clean(_ value: String, limit: Int = 100) -> String {
            String(value.trimmingCharacters(in: .whitespacesAndNewlines).prefix(limit))
        }
        let normalizedArtists = Array(Set(artists.map { clean($0) }.filter { !$0.isEmpty })).sorted().prefix(20).map { $0 }
        let normalizedSongTitle = clean(songTitle, limit: 180)
        let providedSongID = clean(songID, limit: 256)
        let stableSongID = providedSongID.isEmpty
            ? Self.inferredSongID(title: normalizedSongTitle, artists: normalizedArtists)
            : providedSongID
        return Self(channel: clean(channel), format: ["videos", "shorts", "streams"].contains(format) ? format : "",
                    category: VideoCatalogCategory(rawValue: category)?.rawValue ?? "",
                    artists: normalizedArtists,
                    songTitle: normalizedSongTitle, songID: stableSongID)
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
    var artistPageID = ""
    var isActive: Bool { !text.isEmpty || !channel.isEmpty || !format.isEmpty || !category.isEmpty || !artist.isEmpty || !songID.isEmpty || !artistPageID.isEmpty }

    func results(in videos: [SkydownVideoHubItem], artistIndex: VideoCatalogArtistIndex? = nil) -> [SkydownVideoHubItem] {
        let tokens = text.split(whereSeparator: { $0.isWhitespace }).map { Self.fold(String($0)) }
        return videos.filter { video in
            let metadata = video.catalogMetadata
            let credits = video.catalogArtistLabels
            let rawText = ([video.title, video.projectName, video.notes, metadata.channel, metadata.songTitle]
                + credits + (artistIndex?.searchNames(for: credits) ?? [])).joined(separator: " ")
            let matchesArtist = artistIndex?.matches(credits: credits, artist: artist, pageID: artistPageID)
                ?? (artistPageID.isEmpty && (artist.isEmpty || credits.contains(artist)))
            return (channel.isEmpty || video.catalogChannel == channel) &&
                (format.isEmpty || metadata.format == format) &&
                (category.isEmpty || metadata.category == category) &&
                matchesArtist &&
                (songID.isEmpty || metadata.songID == songID) &&
                (artistIndex == nil ? tokens.allSatisfy { Self.fold(rawText).contains($0) } : VideoCatalogSearchText.matches(query: text, text: rawText))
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
            ("Yang D.Nash", "Yang D. Nash"), ("Yang D. Nash", "Yang D. Nash"),
            ("Adnan", "Adnan"), ("J3rry", "J3r-ry"), ("J3r-ry", "J3r-ry")]
        let labels = aliases.compactMap { alias, name -> String? in
            let pattern = "(?<![\\p{L}\\p{N}])" + NSRegularExpression.escapedPattern(for: alias) + "(?![\\p{L}\\p{N}])"
            return title.range(of: pattern, options: [.regularExpression, .caseInsensitive]) == nil ? nil : name
        }
        return Array(Set(labels)).sorted()
    }
}
