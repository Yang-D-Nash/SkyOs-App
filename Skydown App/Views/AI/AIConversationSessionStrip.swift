import SwiftUI

struct AIConversationSessionStrip: View {
    let title: String
    let subtitle: String
    let accent: Color
    let colorScheme: ColorScheme
    let isBusy: Bool
    let canDelete: Bool
    let showsManagementActions: Bool
    let compact: Bool
    let onOpenSessions: () -> Void
    let onRefreshChat: () -> Void
    let onDeleteChat: () -> Void

    init(
        title: String,
        subtitle: String,
        accent: Color,
        colorScheme: ColorScheme,
        isBusy: Bool,
        canDelete: Bool = false,
        showsManagementActions: Bool = false,
        compact: Bool = false,
        onOpenSessions: @escaping () -> Void,
        onRefreshChat: @escaping () -> Void = { },
        onDeleteChat: @escaping () -> Void = { }
    ) {
        self.title = title
        self.subtitle = subtitle
        self.accent = accent
        self.colorScheme = colorScheme
        self.isBusy = isBusy
        self.canDelete = canDelete
        self.showsManagementActions = showsManagementActions
        self.compact = compact
        self.onOpenSessions = onOpenSessions
        self.onRefreshChat = onRefreshChat
        self.onDeleteChat = onDeleteChat
    }

    var body: some View {
        HStack(spacing: SkydownLayout.stackSpacingSnug) {
            SkydownPremiumInlineSurface(
                colorScheme: colorScheme,
                accent: accent,
                cornerRadius: SkydownLayout.sheetHeroRadius,
                action: onOpenSessions
            ) {
                HStack(spacing: SkydownLayout.stackSpacingPill) {
                    VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingHairline) {
                        Text(title)
                            .font(.inter(.subheadline).weight(.bold))
                            .foregroundColor(AppColors.text(for: colorScheme))
                            .lineLimit(1)
                        if !compact { Text(subtitle)
                            .font(.inter(.caption).weight(.semibold))
                            .foregroundColor(AppColors.secondaryText(for: colorScheme))
                            .lineLimit(1)
                        }
                    }

                    Spacer(minLength: 0)

                    Image(systemName: "chevron.down")
                        .font(.caption.weight(.bold))
                        .foregroundColor(accent)
                }
            }
            .disabled(isBusy)

            if showsManagementActions && compact {
                Menu {
                    Button(AppLocalized.text("ai.sessions.a11y.refresh", fallback: "Refresh chat"), systemImage: "arrow.clockwise", action: onRefreshChat)
                    Button(AppLocalized.text("ai.sessions.a11y.delete", fallback: "Delete chat"), systemImage: "trash", role: .destructive, action: onDeleteChat)
                        .disabled(!canDelete)
                } label: {
                    Image(systemName: "ellipsis")
                        .font(.body.weight(.semibold))
                        .frame(minWidth: 44, minHeight: 44)
                }
                .foregroundStyle(accent)
                .disabled(isBusy)
                .accessibilityLabel(AppLocalized.text("ai.workspace.actions", fallback: "Chat options"))
            }
            if showsManagementActions && !compact {
                SkydownPremiumIconAction(
                    systemImage: "arrow.clockwise",
                    tint: accent,
                    colorScheme: colorScheme,
                    isEnabled: !isBusy,
                    accessibilityLabel: AppLocalized.text("ai.sessions.a11y.refresh", fallback: "Refresh chat"),
                    action: onRefreshChat
                )
            }

            if showsManagementActions && !compact {
                SkydownPremiumIconAction(
                    systemImage: "trash",
                    tint: AppColors.error(for: colorScheme).opacity(0.82),
                    colorScheme: colorScheme,
                    isEnabled: !isBusy && canDelete,
                    accessibilityLabel: AppLocalized.text("ai.sessions.a11y.delete", fallback: "Delete chat"),
                    action: onDeleteChat
                )
            }
        }
    }
}
