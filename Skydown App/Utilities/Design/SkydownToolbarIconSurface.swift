import SwiftUI

/// Toolbar-Symbole: Ab iOS 26 legt das System selbst eine Liquid-Glass-Gruppe um alle Einträge. Eine eigene Kapsel
/// darin wäre eine zweite, dunkle Fläche („Plättchen im Glas“, Audit 04.12.). Darunter bleibt die SKYDOWN-Kapsel.
struct SkydownToolbarIconSurface: ViewModifier {
    let colorScheme: ColorScheme
    let accent: Color

    func body(content: Content) -> some View {
        if #available(iOS 26.0, *) {
            content.imageScale(.large)
        } else {
            content.skydownCapsuleSurface(colorScheme: colorScheme, accent: accent)
        }
    }
}

extension View {
    func skydownToolbarIconSurface(colorScheme: ColorScheme, accent: Color) -> some View {
        modifier(SkydownToolbarIconSurface(colorScheme: colorScheme, accent: accent))
    }
}
