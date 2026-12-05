import SwiftUI

/// Shared explicit exit for editors whose swipe dismissal is disabled while dirty.
struct MerchEditorDiscardButton: View {
    let hasChanges: Bool
    let isBusy: Bool
    let onDiscard: () -> Void
    var discardMessage = "Die Katalogänderungen werden nicht gespeichert. Bereits hochgeladene Bilder können im Speicher verbleiben."
    @State private var asksToDiscard = false

    var body: some View {
        SkydownToolbarAction(title: AppLocalized.text("common.cancel", fallback: "Abbrechen"), systemImage: "xmark", isEnabled: !isBusy, prefersIconOnly: true) {
            if hasChanges { asksToDiscard = true } else { onDiscard() }
        }
        .disabled(isBusy)
        .confirmationDialog(AppLocalized.text("project.draft.discard", fallback: "Ungespeicherte Änderungen verwerfen?"), isPresented: $asksToDiscard, titleVisibility: .visible) {
            Button(AppLocalized.text("project.draft.discard_action", fallback: "Änderungen verwerfen"), role: .destructive) { onDiscard() }
            Button(AppLocalized.text("project.draft.keep", fallback: "Weiter bearbeiten"), role: .cancel) {}
        } message: {
            Text(discardMessage)
        }
    }
}

enum MerchEditorSnapshot {
    static func encoded<Value: Encodable>(_ value: Value) -> String {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        guard let data = try? encoder.encode(value) else { return "encoding-unavailable" }
        return data.base64EncodedString()
    }
}
