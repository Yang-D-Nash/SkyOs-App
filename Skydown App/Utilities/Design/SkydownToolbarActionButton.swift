import SwiftUI

/// Aktion in einer Navigationsleiste (Abbrechen, Schließen, Senden …). Gleiche Parameter wie
/// `SkydownBrandActionButton`, damit Aufrufer nur den Typ tauschen.
///
/// Ab iOS 26 legt das System selbst eine Liquid-Glass-Kapsel um Toolbar-Einträge. Der eigene Marken-Knopf
/// darin wurde gestaucht und erschien als leere weiße Fläche ohne Titel (Befund Login-Sheet 04.12.).
/// Darum ab iOS 26 der System-Knopf – primär als getönte Glaskapsel – und darunter exakt der bisherige Look.
struct SkydownToolbarActionButton: View {
    let title: String
    var systemImage: String?
    let accent: Color
    let colorScheme: ColorScheme
    var role: SkydownBrandActionButton.Role = .primary
    var isEnabled: Bool = true
    var isLoading: Bool = false
    var font: Font = .inter(.subheadline).weight(.semibold)
    var cornerRadius: CGFloat = SkydownLayout.denseRadius
    var verticalPadding: CGFloat = 8
    var expandToFullWidth: Bool = false
    let action: () -> Void
    @State private var taps = 0

    var body: some View {
        if #available(iOS 26.0, *) {
            systemButton
        } else {
            SkydownBrandActionButton(
                title: title, systemImage: systemImage, accent: accent, colorScheme: colorScheme,
                role: role, isEnabled: isEnabled, isLoading: isLoading, font: font,
                cornerRadius: cornerRadius, verticalPadding: verticalPadding,
                expandToFullWidth: expandToFullWidth, action: action
            )
        }
    }

    @available(iOS 26.0, *)
    @ViewBuilder
    private var systemButton: some View {
        let button = Button {
            guard isEnabled, !isLoading else { return }
            taps += 1
            action()
        } label: {
            if isLoading {
                ProgressView()
            } else if let systemImage, title.isEmpty {
                Image(systemName: systemImage)
            } else {
                Text(title).lineLimit(1)
            }
        }
        .disabled(!isEnabled || isLoading)
        .sensoryFeedback(.selection, trigger: taps)
        .accessibilityLabel(title.isEmpty ? (systemImage ?? "") : title)

        if role == .primary {
            button.buttonStyle(.glassProminent).tint(accent)
        } else {
            button
        }
    }
}
