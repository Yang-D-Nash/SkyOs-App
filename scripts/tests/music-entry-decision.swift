import Foundation

/// Compiled with the production SDK-free policy. Identity is injected, not provider-resolved.
@main
private struct MusicEntryDecisionChecks {
    private static func identity(_ artist: String) -> String {
        let key = artist.lowercased().filter { $0.isLetter || $0.isNumber }
        return key == "mave" ? "mave040" : key
    }

    private static func resolve(_ request: String?, selected: String = "JANNO",
                                revision: Int = 2, handled: Int = 1) -> MusicCatalogEntryDecision? {
        MusicCatalogEntryDecision.resolve(requestedArtist: request, selectedArtist: selected,
            requestRevision: revision, handledRevision: handled, identity: identity)
    }

    static func main() {
        for request in [nil, "", " \n\t "] as [String?] {
            var calls = 0
            let blank = MusicCatalogEntryDecision.resolve(requestedArtist: request, selectedArtist: "JANNO",
                requestRevision: 9, handledRevision: 3, identity: { calls += 1; return $0 })
            precondition(blank == nil && calls == 0, "Blank requests must not consume a revision or resolve identity")
        }
        let same = resolve(" JANNO ")!
        precondition(same.requestedArtist == "JANNO" && same.handledRevision == 2)
        precondition(!same.shouldSelectArtist && same.shouldResetContext,
            "A new request for the same artist resets context without another selection/fetch")
        let different = resolve("Adnan")!
        precondition(different.shouldSelectArtist && different.shouldResetContext)
        let returning = resolve("Adnan", revision: 5, handled: 5)!
        precondition(returning.shouldSelectArtist && !returning.shouldResetContext && returning.handledRevision == 5,
            "Ordinary return may restore a different artist without resetting search/viewport")
        let alias = resolve(" MAVE ", selected: "MAVE040")!
        precondition(!alias.shouldSelectArtist && alias.shouldResetContext && alias.requestedArtist == "MAVE")
        let repeated = resolve("JANNO", handled: same.handledRevision)!
        precondition(!repeated.shouldSelectArtist && !repeated.shouldResetContext)
        let zero = resolve("JANNO", revision: 0, handled: 0)!
        let changedToZero = resolve("JANNO", revision: 0, handled: 7)!
        precondition(!zero.shouldResetContext && changedToZero.shouldResetContext && changedToZero.handledRevision == 0)
        print("PASS: production entry policy — blank, new/same artist, normal return, injected aliases, consumed repeat and zero revision; no native UI or provider calls.")
    }
}
