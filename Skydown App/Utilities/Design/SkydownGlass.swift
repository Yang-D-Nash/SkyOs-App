import SwiftUI

/// SKYDOWN Deep × Liquid Glass (Owner 03.12.2026): nur für Chrome, die über Inhalten schwebt
/// (Pillen, Chips, Toasts, Composer). Nie für Leseflächen und nie für die Zeitleiste – die bleibt Film.
///
/// Ab iOS 26 echtes Liquid Glass (`glassEffect`): bricht den Inhalt darunter, reagiert auf Berührung
/// (`interactive`), Reduce Transparency/erhöhter Kontrast übernimmt das System. Darunter bleibt exakt
/// der bisherige SKYDOWN-Look (`fallback`), damit iOS 18–25 nichts verliert.
///
/// Um Textfelder immer `interactive: false`: interaktives Glas nimmt den Tipp selbst an, das Feld bekommt
/// keinen Fokus und die Tastatur öffnet nicht (Befund KI-Composer 03.12.).
extension View {
    func skydownGlass<S: Shape, F: View>(
        in shape: S,
        tint: Color? = nil,
        interactive: Bool = true,
        @ViewBuilder fallback: () -> F
    ) -> some View {
        modifier(SkydownGlassModifier(shape: shape, tint: tint, interactive: interactive, fallback: fallback()))
    }

    /// Kurzform: Fallback ist die bisherige Material-Fläche in derselben Form.
    func skydownGlass<S: Shape>(in shape: S, tint: Color? = nil, interactive: Bool = true) -> some View {
        skydownGlass(in: shape, tint: tint, interactive: interactive) {
            shape.fill(.regularMaterial)
        }
    }
}

private struct SkydownGlassModifier<S: Shape, F: View>: ViewModifier {
    let shape: S
    let tint: Color?
    let interactive: Bool
    let fallback: F

    func body(content: Content) -> some View {
        if #available(iOS 26.0, *) {
            content.glassEffect(glass, in: shape)
        } else {
            content.background { fallback }
        }
    }

    @available(iOS 26.0, *)
    private var glass: Glass {
        var glass = Glass.regular
        if let tint { glass = glass.tint(tint) }
        if interactive { glass = glass.interactive() }
        return glass
    }
}

/// Mehrere Glasflächen nebeneinander fließen ab iOS 26 ineinander (`GlassEffectContainer`);
/// darunter ist es ein neutraler Container ohne eigenes Aussehen.
struct SkydownGlassGroup<Content: View>: View {
    var spacing: CGFloat = SkydownLayout.stackSpacingCompact
    @ViewBuilder let content: Content

    var body: some View {
        if #available(iOS 26.0, *) {
            GlassEffectContainer(spacing: spacing) { content }
        } else {
            content
        }
    }
}

/// Runder Glasknopf für Steuerungen über Fotos/Video (Merch-Galerie, Zoom). Druckfeder + Haptik über
/// `SkydownTactileButtonStyle`; gesperrt = gedämpft. Unter iOS 26 die bisherige helle Kreisfläche.
struct SkydownGlassIconButton: View {
    let title: String
    let systemImage: String
    var isEnabled = true
    var tint: Color = .black.opacity(0.28)
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: systemImage)
                .font(.body.weight(.semibold))
                .foregroundStyle(.white)
                .frame(width: SkydownLayout.minimumTouchTarget, height: SkydownLayout.minimumTouchTarget)
                .skydownGlass(in: Circle(), tint: tint, interactive: isEnabled) {
                    Circle().fill(Color.white.opacity(0.16))
                }
                .contentShape(Circle())
        }
        .buttonStyle(SkydownTactileButtonStyle())
        .disabled(!isEnabled)
        .opacity(isEnabled ? 1 : 0.4)
        .accessibilityLabel(title)
    }
}
