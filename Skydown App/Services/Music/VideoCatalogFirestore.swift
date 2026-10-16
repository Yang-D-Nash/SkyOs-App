import Foundation

enum VideoCatalogFirestore {
    static func metadata(from data: [String: Any]) -> VideoCatalogMetadata {
        VideoCatalogMetadata(channel: data["catalogChannel"] as? String ?? "",
            format: data["sourceContentKind"] as? String ?? "",
            category: data["catalogCategory"] as? String ?? "",
            artists: data["catalogArtistNames"] as? [String] ?? [],
            songTitle: data["catalogSongTitle"] as? String ?? "",
            songID: data["catalogSongID"] as? String ?? data["sourceReleasePlaylistID"] as? String ?? "").normalized
    }

    static func fields(_ value: VideoCatalogMetadata) -> [String: Any] {
        let metadata = value.normalized
        return ["catalogChannel": metadata.channel, "sourceContentKind": metadata.format,
                "catalogCategory": metadata.category, "catalogArtistNames": metadata.artists,
                "catalogSongTitle": metadata.songTitle, "catalogSongID": metadata.songID]
    }
}
