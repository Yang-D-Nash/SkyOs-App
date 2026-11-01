import Foundation

/// A valid entry's selection and viewport intentions are independent. No provider/UI IO.
struct MusicCatalogEntryDecision: Equatable {
    let requestedArtist: String
    let shouldSelectArtist: Bool
    let shouldResetContext: Bool
    let handledRevision: Int

    static func resolve(
        requestedArtist: String?,
        selectedArtist: String,
        requestRevision: Int,
        handledRevision: Int,
        identity: (String) -> String
    ) -> Self? {
        guard let requested = requestedArtist?.trimmingCharacters(in: .whitespacesAndNewlines),
              !requested.isEmpty else { return nil }
        return Self(
            requestedArtist: requested,
            shouldSelectArtist: identity(requested) != identity(selectedArtist),
            shouldResetContext: requestRevision != handledRevision,
            handledRevision: requestRevision
        )
    }
}
