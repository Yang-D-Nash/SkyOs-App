import SwiftUI

/// SKYDOWN Deep signature: a camera viewfinder over hero photographs.
/// Decorative only (no timer, no input, hidden from VoiceOver); same geometry as Compose `SkydownCameraHUD`.
enum SkydownCameraHUDTokens {
    static let inset: CGFloat = 16
    static let topOffset: CGFloat = 72
    static let frameFraction: CGFloat = 0.30
    static let cornerArm: CGFloat = 22
    static let cornerRadius: CGFloat = 10
    static let format = "4K · S-LOG3"
}

struct SkydownCameraHUD: View {
    var showsFormat = true

    var body: some View {
        GeometryReader { proxy in
            let frame = CGRect(
                x: SkydownCameraHUDTokens.inset,
                y: SkydownCameraHUDTokens.topOffset,
                width: max(0, proxy.size.width - SkydownCameraHUDTokens.inset * 2),
                height: max(0, proxy.size.height * SkydownCameraHUDTokens.frameFraction)
            )
            ZStack(alignment: .topLeading) {
                Path { path in
                    let arm = SkydownCameraHUDTokens.cornerArm
                    let corners: [(CGFloat, CGFloat, CGFloat, CGFloat)] = [
                        (frame.minX, frame.minY, 1, 1), (frame.maxX, frame.minY, -1, 1),
                        (frame.minX, frame.maxY, 1, -1), (frame.maxX, frame.maxY, -1, -1)
                    ]
                    for (x, y, dx, dy) in corners {
                        let r = SkydownCameraHUDTokens.cornerRadius
                        path.move(to: CGPoint(x: x, y: y + dy * arm))
                        path.addLine(to: CGPoint(x: x, y: y + dy * r))
                        path.addQuadCurve(to: CGPoint(x: x + dx * r, y: y), control: CGPoint(x: x, y: y))
                        path.addLine(to: CGPoint(x: x + dx * arm, y: y))
                    }
                }
                .stroke(Color.white.opacity(0.85), style: StrokeStyle(lineWidth: 1.5, lineCap: .round, lineJoin: .round))

                HStack(spacing: 6) {
                    Circle().fill(Color(red: 224 / 255, green: 48 / 255, blue: 43 / 255)).frame(width: 8, height: 8)
                    Text("REC")
                }
                .font(AppTypography.sectionEyebrow).tracking(1.6)
                .position(x: frame.maxX - 34, y: frame.minY + 20)

                if showsFormat {
                    Text(SkydownCameraHUDTokens.format)
                        .font(AppTypography.sectionEyebrow).tracking(2)
                        .opacity(0.8)
                        .position(x: frame.minX + 60, y: frame.maxY - 18)
                }
            }
            .foregroundStyle(Color.white)
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}
