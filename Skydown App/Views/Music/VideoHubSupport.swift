//
//  VideoHubSupport.swift
//  Skydown App
//
//  Created by Codex on 31.03.26.
//

import Foundation
import UniformTypeIdentifiers

let supportedVideoContentTypes: [UTType] = [
    .movie,
    .mpeg4Movie,
    .quickTimeMovie,
    UTType(filenameExtension: "m4v") ?? .movie
]

let skydownVideoDateFormatter: DateFormatter = {
    let formatter = DateFormatter()
    formatter.locale = Locale(identifier: "de_DE")
    formatter.dateFormat = "dd.MM.yyyy"
    return formatter
}()

func skydownYouTubeVideoID(from rawURL: String) -> String? {
    let trimmed = rawURL.trimmingCharacters(in: .whitespacesAndNewlines)
    guard !trimmed.isEmpty else { return nil }

    let normalized = URL(string: trimmed)?.scheme == nil ? "https://\(trimmed)" : trimmed
    guard let url = URL(string: normalized),
          let components = URLComponents(url: url, resolvingAgainstBaseURL: false),
          ["https", "http"].contains(components.scheme?.lowercased() ?? ""),
          components.user == nil, components.password == nil,
          components.port == nil || components.port == 443,
          let host = components.host?.lowercased(),
          host == "youtu.be" || host.hasSuffix(".youtu.be") ||
          host == "youtube.com" || host.hasSuffix(".youtube.com") ||
          host == "youtube-nocookie.com" || host.hasSuffix(".youtube-nocookie.com") else {
        return nil
    }

    if host == "youtu.be" || host.hasSuffix(".youtu.be") {
        return components.path.split(separator: "/").first.map(String.init)?.skydownYouTubeID
    }

    if let queryID = components.queryItems?
        .first(where: { $0.name == "v" || $0.name == "vi" })?
        .value?
        .skydownYouTubeID {
        return queryID
    }

    let pathParts = components.path.split(separator: "/").map(String.init)
    if let markerIndex = pathParts.firstIndex(where: {
        ["embed", "shorts", "live"].contains($0.lowercased())
    }), pathParts.indices.contains(markerIndex + 1) {
        return pathParts[markerIndex + 1].skydownYouTubeID
    }

    return nil
}

func skydownYouTubeThumbnailURL(from rawURL: String) -> URL? {
    guard let videoID = skydownYouTubeVideoID(from: rawURL) else { return nil }
    return URL(string: "https://img.youtube.com/vi/\(videoID)/mqdefault.jpg")
}

func skydownYouTubeEmbedURL(from rawURL: String) -> URL? {
    guard let videoID = skydownYouTubeVideoID(from: rawURL) else { return nil }
    return URL(string: "https://www.youtube-nocookie.com/embed/\(videoID)?playsinline=1&rel=0&modestbranding=1&controls=1")
}

func skydownYouTubeWatchURL(from rawURL: String) -> URL? {
    guard let videoID = skydownYouTubeVideoID(from: rawURL) else { return nil }
    return URL(string: "https://www.youtube.com/watch?v=\(videoID)")
}

private extension String {
    var skydownYouTubeID: String? {
        let candidate = trimmingCharacters(in: .whitespacesAndNewlines)
        let allowedPunctuation = CharacterSet(charactersIn: "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789_-")
        guard candidate.count == 11,
              candidate.unicodeScalars.allSatisfy({
                  allowedPunctuation.contains($0)
              }) else {
            return nil
        }
        return candidate
    }
}
