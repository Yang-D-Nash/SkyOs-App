import SwiftUI

/// System-Untertitel unter dem Leistentitel (ab iOS 26), statt eigener zweizeiliger Views in `ToolbarItem(.principal)`.
/// Eigene Views verrutschen im System-Glas und verlieren die weiche Scroll-Kante (Premium-Audit 04.12.).
extension View {
    @ViewBuilder
    func skydownNavigationSubtitle(_ subtitle: String) -> some View {
        if #available(iOS 26.0, *) {
            navigationSubtitle(subtitle)
        } else {
            self
        }
    }
}
