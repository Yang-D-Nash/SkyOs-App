import Foundation

private struct SearchFixture: Codable {
    let schemaVersion: Int
    let scenarios: [Scenario]
    struct Page: Codable { let id: String; let name: String; let aliases: [String] }
    struct Video: Codable {
        let id: String; let title: String; let project: String; let notes: String; let channel: String
        let format: String; let category: String; let songID: String; let songTitle: String; let credits: [String]
    }
    struct Query: Codable { let id: String; let query: [String: String]; let expected: [String] }
    struct Option: Codable { let id: String; let title: String }
    struct Selection: Codable {
        let id: String; let artist: String; let pageID: String; let expectedID: String; let expectedTitle: String
        let expectedOptions: [Option]?
    }
    struct Scenario: Codable {
        let id: String; let pages: [Page]; let videos: [Video]; let cases: [Query]; let selections: [Selection]?
    }
}

@main
private struct VideoCatalogAliasChecks {
    private static func page(_ id: String, name: String, aliases: [String]) -> ArtistPage {
        .init(id: id, brand: .zweizwei, artistName: name, tagline: nil, bio: nil, profileImageURL: nil,
              heroImageURL: nil, heroVideoURL: nil, instagramURL: nil, spotifyURL: nil, youtubeURL: nil,
              studioPriceList: [], editorUids: [], createdAt: .distantPast, updatedAt: .distantPast,
              catalogArtistNames: aliases)
    }
    private static func video(_ item: SearchFixture.Video) -> SkydownVideoHubItem {
        .init(id: item.id, title: item.title, projectName: item.project, notes: item.notes, isPublic: true,
              createdAt: .distantPast, catalogMetadata: .init(channel: item.channel, format: item.format,
                  category: item.category, artists: item.credits, songTitle: item.songTitle, songID: item.songID))
    }
    static func main() throws {
        let path = CommandLine.arguments[1]
        let fixture = try JSONDecoder().decode(SearchFixture.self, from: Data(contentsOf: URL(fileURLWithPath: path)))
        precondition(fixture.schemaVersion == 1)
        let before = try JSONEncoder().encode(fixture)
        var queries = 0, selections = 0
        for scenario in fixture.scenarios {
            let pages = scenario.pages.map { page($0.id, name: $0.name, aliases: $0.aliases) }
            let videos = scenario.videos.map(video)
            let index = VideoCatalogArtistIndex(pages: pages)
            for test in scenario.cases {
                let values = test.query
                let query = VideoCatalogQuery(text: values["text"] ?? "", channel: values["channel"] ?? "",
                    format: values["format"] ?? "", category: values["category"] ?? "", artist: values["artist"] ?? "",
                    songID: values["songID"] ?? "", artistPageID: values["artistPageID"] ?? "")
                let actual = query.results(in: videos, artistIndex: index).map(\.id)
                precondition(actual == test.expected, "\(scenario.id)/\(test.id): got \(actual), wanted \(test.expected)")
                queries += 1
            }
            for test in scenario.selections ?? [] {
                let id = index.selectionID(artist: test.artist, pageID: test.pageID)
                let options = index.options(credits: videos.flatMap(\.catalogArtistLabels), artist: test.artist, pageID: test.pageID)
                precondition(id == test.expectedID, "\(scenario.id)/\(test.id): wrong selection identity")
                precondition(Set(options.map(\.id)).count == options.count, "No duplicate option identities")
                precondition(options.first(where: { $0.id == id })?.title == test.expectedTitle,
                    "\(scenario.id)/\(test.id): missing/stale selection must not display All; got \(options)")
                if let expected = test.expectedOptions {
                    precondition(Set(options.map { $0.id + "|" + $0.title }) == Set(expected.map { $0.id + "|" + $0.title }))
                }
                selections += 1
            }
        }
        let after = try JSONEncoder().encode(fixture)
        // Encoding order is not identity: compare decoded JSON objects without relying on dictionary order.
        let beforeJSON = try JSONSerialization.jsonObject(with: before) as! [String: Any]
        let afterJSON = try JSONSerialization.jsonObject(with: after) as! [String: Any]
        precondition(NSDictionary(dictionary: beforeJSON) == NSDictionary(dictionary: afterJSON))
        snapshotLifecycle()
        for scalar: Unicode.Scalar in ["\t", "\n", "\u{85}", "\u{a0}", "\u{1680}", "\u{2009}", "\u{2028}", "\u{202f}", "\u{205f}", "\u{3000}"] {
            precondition(VideoCatalogSearchText.matches(query: "alpha" + String(scalar) + "beta", text: "Alpha Beta"))
        }
        precondition(!VideoCatalogSearchText.matches(query: "alpha\u{1c}beta", text: "Alpha Beta"))
        print("PASS: Swift global video search — \(fixture.scenarios.count) shared scenarios, \(queries) queries, \(selections) selections; real policies only, no SDK/IO")
    }

    private static func snapshotLifecycle() {
        let old = page("artist-a", name: "Original", aliases: [])
        let renamed = page("artist-a", name: "New Name", aliases: ["Original", "New Name"])
        let newest = page("artist-a", name: "Last Name", aliases: ["Original", "New Name", "Last Name"])
        var snapshot = VideoCatalogSearchSnapshot()
        precondition(snapshot.receive(pages: [old], isEditing: false))
        precondition(!snapshot.receive(pages: [old], isEditing: false))
        precondition(!snapshot.receive(pages: [renamed], isEditing: true))
        precondition(snapshot.index.searchNames(for: ["Original"]) == ["Original"])
        precondition(!snapshot.receive(pages: [newest], isEditing: true))
        precondition(snapshot.editingEnded())
        precondition(snapshot.index.searchNames(for: ["Original"]) == ["Original", "New Name", "Last Name"])
        precondition(!snapshot.editingEnded(), "Pending snapshot is consumed once")
        precondition(!snapshot.receive(pages: [], isEditing: true))
        precondition(snapshot.receive(pages: [old], isEditing: false))
        precondition(!snapshot.editingEnded(), "A new immediate snapshot invalidates stale deferred work")
        precondition(snapshot.index.searchNames(for: ["Original"]) == ["Original"])
        precondition(VideoCatalogQuery(artistPageID: "missing").isActive)
        precondition(!VideoCatalogQuery().isActive)
        print("PASS: Swift snapshot freezes during editing, consumes latest once, clears deferred old work; query/playback remain outside policy")
    }
}
