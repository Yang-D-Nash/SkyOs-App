import SwiftUI

/// Secondary destinations stay available without preceding every conversation with a long menu.
struct DirectChatSupportLinks: View {
    let uid: String
    let canSupport: Bool
    let onFAQ: () -> Void
    var body: some View {
        Group {
            Button(action: onFAQ) { Label("FAQ-Helfer · sofortige App-Hilfe", systemImage: "questionmark.circle") }
                .frame(minHeight: 44)
            NavigationLink { SupportRequestsView(uid: uid) } label: {
                Label("Kontakt & Support", systemImage: "questionmark.bubble").frame(minHeight: 44)
            }
            if canSupport {
                NavigationLink { SupportRequestsView(uid: uid, assigned: true) } label: {
                    Label("Support-Arbeitsplatz", systemImage: "tray.and.arrow.down").frame(minHeight: 44)
                }
            }
        }
    }
}
