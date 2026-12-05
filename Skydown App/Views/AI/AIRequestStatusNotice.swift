import SwiftUI

/// Compact chat-adjacent chrome. Only redundant working details may be collapsed.
struct AIRequestStatusNotice: View {
    let title: String
    let message: String
    let loading: Bool
    let needsApproval: Bool
    let tone: SkydownFeedbackTone
    let colorScheme: ColorScheme
    @State private var expanded = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    private var presentation: AIRequestNoticePresentation {
        .resolve(loading: loading, warning: tone == .warning, failed: tone == .error, needsApproval: needsApproval)
    }
    private var accent: Color { tone.accent(for: colorScheme) }

    var body: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingDense) {
            if presentation.allowsDetailsCollapse {
                Button {
                    withAnimation(reduceMotion ? nil : SkydownMotion.statusTransition) { expanded.toggle() }
                } label: {
                    header
                        .frame(minHeight: SkydownActionTokens.minimumTarget)
                        .contentShape(Rectangle())
                }
                .buttonStyle(SkydownTactileButtonStyle())
                .accessibilityLabel(title + ", Arbeitsdetails")
                .accessibilityValue(expanded ? "Ausgeklappt" : "Eingeklappt")
                Text(AppLocalized.text("ai.ai_request_status_notice.please_don_t_send", fallback: "Bitte nicht erneut senden.")).font(AppTypography.bodyCaption)
                    .foregroundStyle(AppColors.secondaryText(for: colorScheme))
                if expanded { explanation }
            } else {
                header
                explanation
            }
        }
        .padding(SkydownLayout.inlineSurfacePadding)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(accent.opacity(0.06), in: RoundedRectangle(cornerRadius: SkydownLayout.compactRadius))
        .overlay(RoundedRectangle(cornerRadius: SkydownLayout.compactRadius)
            .stroke(accent.opacity(tone == .neutral ? 0.12 : 0.4), lineWidth: 1)
            .allowsHitTesting(false).accessibilityHidden(true))
        .accessibilityElement(children: .contain)
        .accessibilityValue(presentation.allowsDetailsCollapse ? "In Bearbeitung" : tone.description)
        .transition(.identity)
    }

    private var explanation: some View {
        Text(message).font(presentation.allowsDetailsCollapse ? AppTypography.bodyCaption : AppTypography.body)
            .foregroundStyle(tone == .error || tone == .warning ? AppColors.text(for: colorScheme) : AppColors.secondaryText(for: colorScheme))
            .fixedSize(horizontal: false, vertical: true).textSelection(.enabled)
    }

    private var header: some View {
        HStack(alignment: .center, spacing: SkydownLayout.stackSpacingMicro) {
            Group {
                switch presentation.activity {
                case .pending: SkydownLottieAccent(kind: .pending, tint: accent)
                case .guidance: SkydownLottieAccent(kind: .guidance, tint: accent)
                case .attention: SkydownLottieAccent(kind: .attention, tint: accent)
                case .staticMark: Image(systemName: tone.symbol).foregroundStyle(accent)
                }
            }
            .frame(width: SkydownLottieTokens.signalWidth, height: SkydownLottieTokens.signalHeight)
            .transaction { $0.animation = nil }.accessibilityHidden(true)
            Text(title).font(AppTypography.listTitle).foregroundStyle(AppColors.text(for: colorScheme))
                .fixedSize(horizontal: false, vertical: true).frame(maxWidth: .infinity, alignment: .leading)
                .accessibilityAddTraits(.isHeader)
            if presentation.allowsDetailsCollapse {
                Image(systemName: expanded ? "chevron.up" : "chevron.down")
                    .contentTransition(.symbolEffect(.replace))
                    .animation(SkydownMotion.microInteraction, value: expanded)
                    .font(.caption.weight(.semibold)).foregroundStyle(accent).accessibilityHidden(true)
            }
        }
    }
}
