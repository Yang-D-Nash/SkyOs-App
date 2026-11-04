/// A retained editor never reloads a draft merely because its view appears again.
struct ManualFulfillmentEditorLifecycle {
    private(set) var initialLoadAttempted = false

    mutating func beginInitialLoad(hasSavedSnapshot: Bool) -> Bool {
        guard !initialLoadAttempted else { return false }
        initialLoadAttempted = true
        return !hasSavedSnapshot
    }
}
