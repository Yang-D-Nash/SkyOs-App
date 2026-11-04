import SwiftUI
import UIKit

/// Context-menu content, never a permanently visible control on every message.
struct DirectChatMessageActions: View {
    let text: String
    var body: some View {
        Group {
            Button(AppLocalized.text("share.copy_text", fallback: "Copy text"), systemImage: "doc.on.doc") { Self.copy(text) }
            ShareLink(item: text) { Label(AppLocalized.text("share.title", fallback: "Share"), systemImage: "square.and.arrow.up") }
        }
    }

    static func copy(_ text: String) {
        ChatMessageClipboard.copy(text)
        UIAccessibility.post(notification: .announcement,
            argument: AppLocalized.text("share.text_copied", fallback: "Text copied"))
    }
}
