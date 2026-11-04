import SwiftUI

/// Does not animate tokens, scroll the conversation, or imply a completed tool/order.
struct AIReplyActivityIndicator: View {
    let activity: AIReplyActivityPresentation
    let waitingText: String
    let accent: Color
    let colorScheme: ColorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var title: String {
        switch activity {
        case .waiting: return waitingText
        case .partial: return AppLocalized.text("ai.reply.partial", fallback: "Antwort entsteht noch · bisheriger Text ist noch nicht vollständig")
        case .recorded: return AppLocalized.text("ai.reply.recorded", fallback: "Gespeicherter Zwischenstand · Abschluss nicht bestätigt")
        case .hidden: return ""
        }
    }

    var body: some View {
        if activity != .hidden {
            HStack(alignment: .top, spacing: SkydownLayout.stackSpacingPill) {
                SkydownLottieAccent(kind: .pending, tint: accent, active: activity.animates)
                    .frame(width: SkydownLottieTokens.signalWidth, height: SkydownLottieTokens.signalHeight)
                    .transaction { $0.animation = nil }
                Text(title).font(AppTypography.bodyCaption)
                    .foregroundStyle(AppColors.secondaryText(for: colorScheme))
                    .fixedSize(horizontal: false, vertical: true).contentTransition(.opacity)
                    .animation(reduceMotion ? nil : SkydownMotion.statusTransition, value: activity)
            }
            .padding(.top, SkydownLayout.stackSpacingMicro)
            .accessibilityElement(children: .combine)
        }
    }
}
