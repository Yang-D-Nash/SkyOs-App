@main struct ManualFulfillmentEditorLifecycleChecks {
    static func main() {
        var empty = ManualFulfillmentEditorLifecycle()
        precondition(!empty.initialLoadAttempted)
        precondition(empty.beginInitialLoad(hasSavedSnapshot: false))
        precondition(empty.initialLoadAttempted)
        // Initial failure leaves no snapshot; reappearance must still require explicit Reload.
        precondition(!empty.beginInitialLoad(hasSavedSnapshot: false))
        // Success followed by draft edits or an unconfirmed save must not auto-reload either.
        precondition(!empty.beginInitialLoad(hasSavedSnapshot: true))
        var alreadyLoaded = ManualFulfillmentEditorLifecycle()
        precondition(!alreadyLoaded.beginInitialLoad(hasSavedSnapshot: true))
        precondition(!alreadyLoaded.beginInitialLoad(hasSavedSnapshot: false))
        var newEditor = ManualFulfillmentEditorLifecycle()
        precondition(newEditor.beginInitialLoad(hasSavedSnapshot: false))
        print("Manual fulfillment editor: 8 initial-load lifecycle assertions; no SDK or IO.")
    }
}
