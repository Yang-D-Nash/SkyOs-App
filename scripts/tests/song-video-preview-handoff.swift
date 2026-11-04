import Combine
import Foundation

// The production service's default is forbidden; all cases inject the memory transport below.
@MainActor final class AudioPlayerManager: MusicPreviewPlaybackAdapter {
    var onEvent: ((MusicPreviewEvent, UInt64) -> Void)?
    var position: TimeInterval { fatalError("Native player forbidden") }
    init() { fatalError("Default native player must not initialize in memory checks") }
    func retains(url: URL) -> Bool { fatalError("Native player forbidden") }
    func play(url: URL, generation: UInt64, startPosition: TimeInterval) { fatalError("Native player forbidden") }
    func resume(generation: UInt64) { fatalError("Native player forbidden") }
    func pause() { fatalError("Native player forbidden") }
    func clear() { fatalError("Native player forbidden") }
}

// Pure identity-formatting seam, not a duplicate test of the production artist-name parser.
func canonicalZweizweiArtistName(_ value: String) -> String { value.trimmingCharacters(in: .whitespacesAndNewlines) }
func musicArtistKey(_ value: String) -> String { value.lowercased().filter { $0.isLetter || $0.isNumber } }

private struct HandoffFixture: Decodable {
    let tracks: [String: Work]
    let scenarios: [Scenario]
    struct Work: Decodable {
        let trackID: Int
        let artistID: Int
        let spotifyTrackID: String
        let spotifyArtistID: String
        let artistName: String
        let title: String
        let url: String
        var track: Track {
            Track(trackId: trackID, artistId: artistID, spotifyArtistID: spotifyArtistID,
                spotifyTrackID: spotifyTrackID, artistName: artistName, trackName: title,
                collectionName: nil, artworkUrl100: nil, previewUrl: url, externalURL: nil,
                wrapperType: "track", releaseDate: nil)
        }
        func matches(_ track: Track?) -> Bool {
            guard let track else { return false }
            return track.trackId == trackID && track.artistId == artistID &&
                track.spotifyTrackID == spotifyTrackID && track.spotifyArtistID == spotifyArtistID &&
                track.previewUrl == url && track.trackName == title && track.artistName == artistName
        }
    }
    struct Scenario: Decodable { let id: String; let actions: [Action] }
    struct Action: Decodable {
        let kind: String
        let track: String?
        let artist: String?
        let event: String?
        let callbackIndex: Int?
        let positionMillis: Int64?
        let value: Bool?
        let id: String?
        let epoch: Int?
        let expected: Expected
    }
    struct Expected: Decodable {
        let phase: String
        let track: String?
        let positionMillis: Int64?
        let loads: Int?
        let resumes: Int?
        let lastStartMillis: Int64?
    }
}

@MainActor private final class HandoffMemoryTransport: MusicPreviewPlaybackAdapter {
    struct Load { let url: URL; let startPosition: TimeInterval }
    var onEvent: ((MusicPreviewEvent, UInt64) -> Void)?
    var position: TimeInterval = 0
    var loadedURL: URL?
    var loads: [Load] = []
    var resumes: [UInt64] = []
    var observers: [UInt64] = []
    func retains(url: URL) -> Bool { loadedURL == url }
    func play(url: URL, generation: UInt64, startPosition: TimeInterval) {
        loadedURL = url
        position = startPosition
        loads.append(.init(url: url, startPosition: startPosition))
        observers.append(generation)
    }
    func resume(generation: UInt64) {
        precondition(loadedURL != nil, "Resume requires an owned prepared source")
        resumes.append(generation)
        observers.append(generation)
    }
    func pause() {}
    func clear() { dropTransport() }
    func dropTransport() { loadedURL = nil; position = 0 }
    func emit(_ event: MusicPreviewEvent, callbackIndex: Int?) {
        let index = callbackIndex ?? observers.count - 1
        precondition(observers.indices.contains(index), "Fixture callback must refer to a dispatched load or resume")
        onEvent?(event, observers[index])
    }
}

@main @MainActor struct SongVideoPreviewHandoffChecks {
    private static var assertions = 0
    private static var transitions = 0
    private static func expect(_ value: @autoclosure () -> Bool, _ message: String) {
        precondition(value(), message)
        assertions += 1
    }
    private static func millis(_ value: TimeInterval) -> Int64 { Int64((value * 1000).rounded()) }
    private static func phase(_ value: MusicPreviewPhase) -> String {
        switch value {
        case .idle: return "empty"
        case .loading: return "loading"
        case .playing: return "playing"
        case .paused: return "paused"
        case .failed: return "failed"
        }
    }
    private static func event(_ raw: String) -> MusicPreviewEvent {
        switch raw {
        case "playing": return .playing
        case "waiting": return .waiting
        case "failed": return .failed
        case "ended": return .ended
        case "interrupted": return .interrupted
        default: preconditionFailure("Unknown fixture event \(raw)")
        }
    }
    private static func drainMainQueue() async {
        await withCheckedContinuation { continuation in
            DispatchQueue.main.async { continuation.resume() }
        }
    }
    private static func apply(_ action: HandoffFixture.Action, fixture: HandoffFixture,
                              service: MusicPreviewSession, transport: HandoffMemoryTransport,
                              accounts: CurrentValueSubject<String?, Never>) async {
        switch action.kind {
        case "play":
            guard let key = action.track, let work = fixture.tracks[key] else {
                preconditionFailure("A play action requires a known work")
            }
            service.playPreview(for: work.track, artist: action.artist ?? work.artistName)
        case "event":
            if let value = action.positionMillis { transport.position = Double(value) / 1000 }
            transport.emit(event(action.event!), callbackIndex: action.callbackIndex)
        case "setPosition": transport.position = Double(action.positionMillis!) / 1000
        case "pause": service.pause()
        case "dropTransport": transport.dropTransport()
        case "return":
            service.setAppActive(true)
            service.setMediaRootVisible(true)
        case "foreground": service.setAppActive(action.value!)
        case "rootVisible": service.setMediaRootVisible(action.value!)
        case "beginArtist": service.beginArtistPresentation(id: action.id!)
        case "endArtist": service.endArtistPresentation(id: action.id!)
        case "account":
            // Native iOS consumes the real UID publisher; Kotlin consumes the fixture's paired epoch.
            precondition(action.epoch != nil, "Account fixture must identify its canonical lifetime")
            accounts.send(action.id)
            await drainMainQueue()
        default: preconditionFailure("Unknown fixture action \(action.kind)")
        }
    }
    private static func check(_ expected: HandoffFixture.Expected, fixture: HandoffFixture,
                              service: MusicPreviewSession, transport: HandoffMemoryTransport,
                              context: String) {
        expect(phase(service.phase) == expected.phase,
            "\(context): phase \(phase(service.phase)), expected \(expected.phase)")
        if let key = expected.track {
            expect(fixture.tracks[key]?.matches(service.selectedTrack) == true,
                "\(context): selected work must match all source/provider/metadata fields of \(key)")
        } else {
            expect(service.selectedTrack == nil, "\(context): selection must remain empty")
        }
        if let value = expected.positionMillis {
            expect(millis(service.position) == value,
                "\(context): position \(millis(service.position)), expected checkpoint \(value)")
        }
        if let count = expected.loads {
            expect(transport.loads.count == count, "\(context): load count must be \(count), not \(transport.loads.count)")
        }
        if let count = expected.resumes {
            expect(transport.resumes.count == count, "\(context): resume count must be \(count), not \(transport.resumes.count)")
        }
        if let value = expected.lastStartMillis {
            expect(transport.loads.last.map { millis($0.startPosition) } == value,
                "\(context): rebuilt transport must start at checkpoint \(value)")
        }
    }
    private static func run(_ scenario: HandoffFixture.Scenario, fixture: HandoffFixture) async {
        let transport = HandoffMemoryTransport()
        let service = MusicPreviewSession(adapter: transport)
        let accounts = CurrentValueSubject<String?, Never>("A")
        service.bindAccounts(accounts.eraseToAnyPublisher())
        await drainMainQueue()
        service.setAppActive(true)
        service.setMediaRootVisible(true)
        for (index, action) in scenario.actions.enumerated() {
            await apply(action, fixture: fixture, service: service, transport: transport, accounts: accounts)
            check(action.expected, fixture: fixture, service: service, transport: transport,
                  context: "\(scenario.id) step \(index + 1) \(action.kind)")
            transitions += 1
        }
        print("PASS actual MusicPreviewSession: \(scenario.id) (\(scenario.actions.count) transitions)")
    }
    static func main() async throws {
        guard CommandLine.arguments.count == 2 else { preconditionFailure("Provide the common JSON fixture path") }
        let data = try Data(contentsOf: URL(fileURLWithPath: CommandLine.arguments[1]))
        let fixture = try JSONDecoder().decode(HandoffFixture.self, from: data)
        for scenario in fixture.scenarios { await run(scenario, fixture: fixture) }
        print("Song/video preview handoff: \(fixture.scenarios.count) shared-fixture scenarios, \(transitions) transitions, \(assertions) assertions passed. Actual Swift session/controller/gate, fake prepared transport and identity formatting only; no SDK, AVPlayer, streams, network, model, account IO, installation or live changes.")
    }
}
