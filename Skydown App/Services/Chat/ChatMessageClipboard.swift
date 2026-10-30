import UIKit

/// Explicit user action only. Avoid handing private chat copies to Universal Clipboard.
@MainActor
enum ChatMessageClipboard {
    static func copy(_ text: String) {
        UIPasteboard.general.setItems([[UIPasteboard.typeAutomatic: text]],
            options: [.localOnly: true])
    }
}
