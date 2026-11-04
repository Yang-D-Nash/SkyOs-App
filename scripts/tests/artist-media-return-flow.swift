import Foundation

private struct ReturnFixture: Decodable {
    let schemaVersion: Int
    let scenarios: [Scenario]
    let previewGateCases: [GateCase]
    struct Page: Decodable { let id: String; let name: String; let aliases: [String]; let placeholder: Bool? }
    struct Scenario: Decodable { let id: String; let pages: [Page]; let actions: [Action] }
    struct Action: Decodable {
        let kind: String
        let requestID: String?
        let sourceVideoID: String?
        let credit: String?
        let pageID: String?
        let pages: [Page]?
        let expectedAccepted: Bool?
        let expectedActiveID: String?
        let expectedTargetID: String?
        let expectedTargetName: String?
    }
    struct GateCase: Decodable {
        let id: String; let rootVisible: Bool; let actions: [Action]
        let expectedActiveID: String?; let expectedAllows: Bool
    }
}

@main private struct ArtistMediaReturnChecks {
    static func makePage(_ id: String, name: String, aliases: [String], placeholder: Bool = false) -> ArtistPage {
        .init(id: id, brand: .zweizwei, artistName: name, tagline: nil, bio: nil, profileImageURL: nil,
              heroImageURL: nil, heroVideoURL: nil, instagramURL: nil, spotifyURL: nil, youtubeURL: nil,
              studioPriceList: [], editorUids: [], createdAt: .distantPast, updatedAt: .distantPast,
              isPlaceholder: placeholder, catalogArtistNames: aliases)
    }
    private static func map(_ page: ReturnFixture.Page) -> ArtistPage {
        makePage(page.id, name: page.name, aliases: page.aliases, placeholder: page.placeholder ?? false)
    }
    static func main() throws {
        let fixture = try JSONDecoder().decode(ReturnFixture.self,
            from: Data(contentsOf: URL(fileURLWithPath: CommandLine.arguments[1])))
        precondition(fixture.schemaVersion == 1)
        var transitions = 0
        for scenario in fixture.scenarios {
            var pages = scenario.pages.map(map)
            var state = ArtistMediaHandoffState()
            for action in scenario.actions {
                let accepted: Bool?
                switch action.kind {
                case "open": accepted = state.open(requestID: action.requestID ?? "", sourceVideoID: action.sourceVideoID ?? "",
                    credit: action.credit ?? "", pageID: action.pageID ?? "", pages: pages)
                case "close": accepted = state.close(requestID: action.requestID ?? "")
                case "reset": state.reset(); accepted = nil
                case "pages": pages = (action.pages ?? []).map(map); accepted = nil
                default: preconditionFailure("Unknown fixture action \(action.kind)")
                }
                let context = "\(scenario.id)/\(transitions)/\(action.kind)"
                precondition(accepted == action.expectedAccepted, "\(context): wrong acceptance")
                precondition(state.active?.id == action.expectedActiveID, "\(context): wrong active event")
                let target = state.active?.target(in: pages)
                precondition(target?.id == action.expectedTargetID, "\(context): target must not rebind by name")
                precondition(target?.artistName == action.expectedTargetName, "\(context): wrong current display")
                transitions += 1
            }
        }
        for test in fixture.previewGateCases {
            var gate = ArtistMediaPreviewGate()
            for action in test.actions {
                switch action.kind {
                case "begin": gate.begin(id: action.requestID ?? "")
                case "end": gate.end(id: action.requestID ?? "")
                case "reset": gate.reset()
                default: preconditionFailure("Unknown gate action")
                }
            }
            precondition(gate.activeID == test.expectedActiveID, test.id)
            precondition(gate.allows(rootVisible: test.rootVisible) == test.expectedAllows, test.id)
        }
        linksAndSourceValidation()
        dismissalLifecycle()
        print("PASS: Swift actual handoff state/target and preview gate — \(fixture.scenarios.count) shared scenarios, \(transitions) transitions, \(fixture.previewGateCases.count) gate cases; no native navigation, SDK or playback IO")
    }

    private static func linksAndSourceValidation() {
        let first = makePage("first", name: "Twin", aliases: ["Original A", "Twin"])
        let second = makePage("second", name: "Twin", aliases: ["Original B", "Twin"])
        let links = ArtistMediaHandoff.links(credits: ["Original A", "Original A", "Twin", "Unknown"], pages: [first, second])
        precondition(links.map(\.pageID) == ["first", nil, nil])
        precondition(links[0].title == "Twin · Original A")
        precondition(ArtistMediaHandoff.open(requestID: "new", sourceVideoID: "", credit: "Original A", pageID: "first", pages: [first]) == nil)
        precondition(ArtistMediaHandoff.open(requestID: "new", sourceVideoID: "source", credit: "Original A", pageID: "second", pages: [first, second]) == nil)
        let draft = makePage("draft", name: "Original A", aliases: [], placeholder: true)
        precondition(ArtistMediaHandoff.links(credits: ["Original A"], pages: [draft]).first?.pageID == nil)
        var empty = ArtistMediaPreviewGate()
        empty.begin(id: "")
        precondition(!empty.allows(rootVisible: false))
    }

    private static func dismissalLifecycle() {
        let page = makePage("first", name: "Current", aliases: ["Original", "Current"])
        var state = ArtistMediaPresentationState()
        precondition(state.open(requestID: "one", sourceVideoID: "video", credit: "Original", pageID: "first", pages: [page]))
        precondition(state.close(requestID: "one") && state.active == nil && state.presentationID == "one")
        precondition(!state.open(requestID: "two", sourceVideoID: "video", credit: "Original", pageID: "first", pages: [page]),
            "An in-flight native dismissal must not race another presentation")
        precondition(!state.finishDismissal(requestID: "old"))
        precondition(state.finishDismissal(requestID: "one") && state.presentationID == nil)
        precondition(state.open(requestID: "two", sourceVideoID: "video", credit: "Original", pageID: "first", pages: [page]))
        precondition(!state.finishDismissal(requestID: "one") && state.active?.id == "two")
        precondition(state.reset() == "two" && state.active == nil && state.presentationID == nil)
        precondition(state.open(requestID: "three", sourceVideoID: "video", credit: "Original", pageID: "first", pages: [page]))
        precondition(!state.finishDismissal(requestID: "two") && state.active?.id == "three")
        _ = state.reset()
        precondition(!state.finishDismissal(requestID: "three"), "Reset needs no native dismissal callback")
        print("PASS: real Swift presentation state — pending close, guarded finish, stale callbacks and reset/re-entry")
    }
}
