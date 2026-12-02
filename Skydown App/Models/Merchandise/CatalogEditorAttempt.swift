import Foundation

/// A local editor opening, not a category ID reused across multiple editing attempts.
struct CatalogEditorAttempt: Equatable {
    let id: String
    let token: String
    static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.id.utf16.elementsEqual(rhs.id.utf16) && lhs.token.utf16.elementsEqual(rhs.token.utf16)
    }
}
struct CatalogImageDraftCheckpoint {
    let attempt: CatalogEditorAttempt
    let originalURL: String
    func canApply(to current: CatalogEditorAttempt, imageURL: String) -> Bool {
        attempt == current && originalURL.utf16.elementsEqual(imageURL.utf16)
    }
}
