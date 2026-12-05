import SwiftUI

/// Describes this app's subscription, never the peer's presence or message delivery.
struct DirectChatLiveStatus: View {
    let connected: Bool
    let error: String?
    let onReconnect: () -> Void
    @Environment(\.colorScheme) private var scheme
    @Environment(\.dynamicTypeSize) private var typeSize

    private var title: String { error ?? AppLocalized.text("chat.connection.connecting", fallback: "Connecting…") }

    var body: some View {
        if !connected || error != nil {
            let layout = typeSize.isAccessibilitySize
                ? AnyLayout(VStackLayout(alignment: .leading, spacing: 4))
                : AnyLayout(HStackLayout(alignment: .center, spacing: 8))
            layout {
                HStack(alignment: .top, spacing: 8) {
                    Group {
                        if error != nil {
                            SkydownLottieAccent(kind: .attention, tint: AppColors.error(for: scheme))
                        } else {
                            SkydownLottieAccent(kind: .pending, tint: AppColors.accent(for: scheme))
                        }
                    }
                    .frame(width: 20, height: 20).transaction { $0.animation = nil }.accessibilityHidden(true)
                    Text(title).font(AppTypography.bodyCaption)
                        .foregroundStyle(error == nil ? AppColors.secondaryText(for: scheme) : AppColors.error(for: scheme))
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .accessibilityElement(children: .combine)
                .accessibilityHint(AppLocalized.text("chat.direct_chat_live_status.status_of_the_app", fallback: "Status der App-Verbindung, nicht der Online-Status deines Kontakts."))
                if error != nil {
                    Button(AppLocalized.text("chat.direct_chat_live_status.connect", fallback: "Verbinden")) { guard error != nil else { return }; onReconnect() }
                        .font(.caption.weight(.semibold)).frame(minHeight: 44)
                        .buttonStyle(SkydownTactileButtonStyle())
                }
            }
            .padding(.horizontal, 16).padding(.vertical, 4)
            .background(AppColors.cardBackground(for: scheme).opacity(0.94))
        }
    }
}
