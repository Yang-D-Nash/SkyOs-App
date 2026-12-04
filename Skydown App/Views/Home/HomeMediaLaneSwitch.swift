import SwiftUI

/// Musik / Video als ruhige Kapitel-Reiter statt System-Segmentsteuerung.
/// Die Linie gleitet per Feder zum gewählten Reiter, Auswahl gibt ein Tick-Feedback. Android: `HomeMediaSelection`.
struct HomeMediaLaneSwitch: View {
    @Binding var showsVideo: Bool
    let colorScheme: ColorScheme
    @Namespace private var lane
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        HStack(spacing: 28) {
            tab(AppLocalized.text("home.utility.music", fallback: "Music"), video: false)
            tab(AppLocalized.text("home.utility.videos", fallback: "Videos"), video: true)
            Spacer(minLength: 0)
        }
        .overlay(alignment: .bottom) {
            Rectangle().fill(AppColors.hairline(for: colorScheme)).frame(height: 1)
        }
        .animation(reduceMotion ? nil : SkydownMotion.microInteraction, value: showsVideo)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("home.media.selection")
    }

    private func tab(_ title: String, video: Bool) -> some View {
        let selected = showsVideo == video
        return Button {
            guard !selected else { return }
            SkydownHaptics.selection()
            showsVideo = video
        } label: {
            VStack(alignment: .leading, spacing: 10) {
                Text(title.uppercased())
                    .font(AppTypography.sectionEyebrow).tracking(2.4)
                    .foregroundStyle(selected ? AppColors.text(for: colorScheme) : AppColors.secondaryText(for: colorScheme))
                ZStack {
                    if selected {
                        Capsule().fill(AppColors.text(for: colorScheme))
                            .matchedGeometryEffect(id: "lane", in: lane)
                    }
                }
                .frame(height: 2)
            }
            .fixedSize()
            .frame(minHeight: SkydownLayout.minimumTouchTarget, alignment: .bottom)
            .contentShape(Rectangle())
        }
        .buttonStyle(SkydownTactileButtonStyle())
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}
