import SwiftUI

struct GodaiPalette {
    let ink: Color
    let brass: Color
    let text: Color
    let surface: Color

    init(_ scheme: ColorScheme) {
        let dark = scheme == .dark
        ink = dark ? Color(red: 11/255, green: 14/255, blue: 19/255)
                   : Color(red: 244/255, green: 243/255, blue: 238/255)
        brass = dark ? Color(red: 232/255, green: 186/255, blue: 114/255)
                     : Color(red: 134/255, green: 83/255, blue: 33/255)
        text = dark ? Color(white: 0.96) : Color(white: 0.10)
        surface = dark ? Color(white: 0.115) : Color(white: 0.995)
    }

    var muted: Color { text.opacity(0.73) }
    var edge: Color { text.opacity(0.13) }
}

/// The same rising crescent and horizon as the app icon, drawn in a 100-point grid.
struct GodaiEclipse: View {
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        let brass = GodaiPalette(scheme).brass
        Canvas { context, size in
            let scale = min(size.width, size.height) / 100
            context.translateBy(x: (size.width - 100 * scale) / 2, y: (size.height - 100 * scale) / 2)
            context.scaleBy(x: scale, y: scale)
            context.stroke(Path(ellipseIn: CGRect(x: 12, y: 12, width: 76, height: 76)),
                           with: .color(brass.opacity(0.55)), lineWidth: 0.95)
            var sun = Path()
            sun.move(to: CGPoint(x: 25, y: 57))
            sun.addCurve(to: CGPoint(x: 75, y: 57), control1: CGPoint(x: 25, y: 24), control2: CGPoint(x: 75, y: 24))
            sun.addCurve(to: CGPoint(x: 25, y: 57), control1: CGPoint(x: 66, y: 35), control2: CGPoint(x: 35, y: 35))
            context.fill(sun, with: .color(brass))

            var horizon = Path()
            for (width, y) in [(92.0, 57.0), (40.0, 64.0), (18.0, 71.0)] {
                horizon.move(to: CGPoint(x: 50 - width / 2, y: y))
                horizon.addLine(to: CGPoint(x: 50 + width / 2, y: y))
            }
            context.stroke(horizon, with: .color(brass), style: StrokeStyle(lineWidth: 1.65, lineCap: .round))
            context.fill(Path(ellipseIn: CGRect(x: 69, y: 16.5, width: 6, height: 6)), with: .color(brass))
        }
        .aspectRatio(1, contentMode: .fit)
        .accessibilityHidden(true)
    }
}

struct GodaiPrivacyPill: View {
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        let brass = GodaiPalette(scheme).brass
        Label(String(localized: "godai.local.privacy"), systemImage: "lock.fill")
            .font(.caption.weight(.medium))
            .fixedSize(horizontal: false, vertical: true)
            .foregroundStyle(brass)
            .padding(.horizontal, 13)
            .padding(.vertical, 8)
            .background(brass.opacity(0.085), in: Capsule())
    }
}
