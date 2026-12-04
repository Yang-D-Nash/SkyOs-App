import SwiftUI
import UIKit

/// Context-menu content, never a permanently visible control on every message.
struct DirectChatMessageActions: View {
    let text: String
    let onCopy: () -> Void
    var body: some View {
        Group {
            Button(AppLocalized.text("share.copy_text", fallback: "Copy text"), systemImage: "doc.on.doc", action: onCopy)
            ShareLink(item: text) { Label(AppLocalized.text("share.title", fallback: "Share"), systemImage: "square.and.arrow.up") }
        }
    }

    static func copy(_ text: String) {
        ChatMessageClipboard.copy(text)
        SkydownHaptics.notification(.success)
        UIAccessibility.post(notification: .announcement,
            argument: AppLocalized.text("share.text_copied", fallback: "Text copied"))
    }
}
