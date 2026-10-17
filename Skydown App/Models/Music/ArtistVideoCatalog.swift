import Foundation

/// Public credits only. These links never grant artist-page editing permissions.
enum ArtistVideoCatalog {
    static func artistPageID(for credit: String) -> String? {
        let key = credit.lowercased().filter { $0.isLetter || $0.isNumber }
        switch key {
        case "mave", "mave040": return "zweizwei-mave040"
        case "janno": return "zweizwei-janno"
        case "dangu", "dangu61": return "zweizwei-dangu"
        case "tangajoe", "tangajoe007": return "zweizwei-tangajoe007"
        case "yangdnash", "ydnash": return "zweizwei-yang-d-nash"
        case "thadude": return "zweizwei-thadude"
        case "nicmamusic": return "nicma-nicma-music"
        default: return nil
        }
    }

    struct Song: Identifiable {
        let id: String
        let title: String
        let videos: [SkydownVideoHubItem]
    }

    enum Format: String, CaseIterable { case all, videos, shorts }

    static func filteredSongs(_ songs: [Song], search: String, format: Format) -> [Song] {
        let words = search.split(whereSeparator: { $0.isWhitespace }).map { VideoCatalogQuery.fold(String($0)) }
        return songs.compactMap { song in
            let media = song.videos.filter { video in
                let matchesFormat = format == .all || video.catalogMetadata.format == format.rawValue
                let text = VideoCatalogQuery.fold(([song.title, video.title] + video.catalogArtistLabels).joined(separator: " "))
                return matchesFormat && words.allSatisfy { text.contains($0) }
            }
            return media.isEmpty ? nil : Song(id: song.id, title: song.title, videos: media)
        }
    }

    static func songs(for artistPageID: String, in videos: [SkydownVideoHubItem]) -> [Song] {
        let credited = videos.filter {
            $0.isPublic && $0.youTubeItem != nil &&
                $0.catalogMetadata.artists.compactMap(Self.artistPageID).contains(artistPageID)
        }
        // Release identity, never a guessed title match. Unlinked media remain separate.
        let groups = Dictionary(grouping: credited) { video in
            let songID = video.catalogMetadata.songID
            return songID.isEmpty ? "video:\(video.id)" : "song:\(songID)"
        }
        return groups.map { key, media in
            let ordered = media.sorted {
                if ($0.catalogMetadata.format == "shorts") != ($1.catalogMetadata.format == "shorts") {
                    return $0.catalogMetadata.format != "shorts"
                }
                if $0.createdAt != $1.createdAt { return $0.createdAt > $1.createdAt }
                return $0.id < $1.id
            }
            return Song(id: artistPageID + ":" + key,
                        title: ordered[0].catalogMetadata.songTitle.isEmpty
                            ? ordered[0].title : ordered[0].catalogMetadata.songTitle,
                        videos: ordered)
        }.sorted { $0.title.localizedStandardCompare($1.title) == .orderedAscending }
    }
}
