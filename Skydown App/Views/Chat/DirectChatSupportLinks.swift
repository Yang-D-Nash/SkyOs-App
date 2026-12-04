import SwiftUI

/// Secondary destinations stay available without preceding every conversation with a long menu.
struct DirectChatSupportLinks: View {
    let uid: String
    let canSupport: Bool
    let onFAQ: () -> Void
    @Environment(\.colorScheme) private var scheme
    var body: some View {
        Group {
            // Premium-Audit 04.12.: Text wie die übrigen Zeilen, nur das Symbol trägt den Markenton.
            Button(action: onFAQ) {
                Label { Text("FAQ-Helfer · sofortige App-Hilfe").foregroundStyle(AppColors.text(for: scheme)) }
                    icon: { Image(systemName: "questionmark.circle") }
            }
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
