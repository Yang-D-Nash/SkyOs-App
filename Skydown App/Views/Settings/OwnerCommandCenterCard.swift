import SwiftUI

struct OwnerCommandCenterCard: View {
    let colorScheme: ColorScheme
    let isOwner: Bool
    let paymentStatus: String
    let userStatus: String
    let headerStatus: String
    let membershipStatus: String
    let aiStatus: String
    let onOpenUsers: () -> Void
    let onOpenPayments: () -> Void
    let onOpenHeaders: () -> Void
    let onOpenMembershipOps: () -> Void
    let onOpenAI: () -> Void


    var body: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingRelaxed) {
            HStack(alignment: .top, spacing: SkydownLayout.stackSpacingCompact) {
                VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingDense) {
                    Text(isOwner ? "Owner-Steuerung" : "Owner-Steuerung gesperrt")
                        .font(.inter(.headline).weight(.semibold))
                        .foregroundColor(AppColors.text(for: colorScheme))

                    Text(isOwner ? "Bereiche gezielt öffnen. Einstellungen werden erst über die jeweilige bestätigte Aktion geändert." : "Nur das feste Owner-Konto kann diese Live-Systeme verändern.")
                        .font(.inter(.footnote))
                        .foregroundColor(AppColors.secondaryText(for: colorScheme))
                }

                Spacer()

                SettingsBadge(
                    text: isOwner ? "Owner-Zugriff" : "Gesperrt",
                    colorScheme: colorScheme
                )
            }

            VStack(spacing: SkydownLayout.stackSpacingPill) {
                SkydownActionGroup(spacing: SkydownLayout.stackSpacingPill) {
                    OwnerCommandSignalButton(
                        colorScheme: colorScheme,
                        title: AppLocalized.text("settings.membership_ops.title", fallback: "Membership-Steuerung"),
                        detail: membershipStatus,
                        iconName: "chart.xyaxis.line",
                        isEnabled: isOwner,
                        accessibilityIdentifier: "settings.owner.command.membershipOps",
                        action: onOpenMembershipOps
                    )
                    OwnerCommandSignalButton(
                        colorScheme: colorScheme,
                        title: "Rollen",
                        detail: userStatus,
                        iconName: "person.2.badge.key",
                        isEnabled: isOwner,
                        accessibilityIdentifier: "settings.owner.command.users",
                        action: onOpenUsers
                    )
                }

                SkydownActionGroup(spacing: SkydownLayout.stackSpacingPill) {
                    OwnerCommandSignalButton(
                        colorScheme: colorScheme,
                        title: AppLocalized.text("settings.command_nav_payments", fallback: "Zahlungen"),
                        detail: paymentStatus,
                        iconName: "creditcard",
                        isEnabled: isOwner,
                        accessibilityIdentifier: "settings.owner.command.payments",
                        action: onOpenPayments
                    )
                    OwnerCommandSignalButton(
                        colorScheme: colorScheme,
                        title: "Header",
                        detail: headerStatus,
                        iconName: "photo.on.rectangle.angled",
                        isEnabled: isOwner,
                        accessibilityIdentifier: "settings.owner.command.headers",
                        action: onOpenHeaders
                    )
                }

                OwnerCommandSignalButton(
                    colorScheme: colorScheme,
                    title: "KI Schutz",
                    detail: aiStatus,
                    iconName: "bolt.shield",
                    isEnabled: isOwner,
                    accessibilityIdentifier: "settings.owner.command.aiPrompts",
                    action: onOpenAI
                )
            }
        }
        .padding(SkydownLayout.cardPadding)
        .background(
            LinearGradient(
                colors: [
                    AppColors.cardBackground(for: colorScheme),
                    AppColors.accent(for: colorScheme).opacity(colorScheme == .dark ? 0.18 : 0.1),
                    AppColors.secondaryBackground(for: colorScheme)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .clipShape(RoundedRectangle(cornerRadius: SkydownLayout.elevatedPanelRadius, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: SkydownLayout.elevatedPanelRadius, style: .continuous)
                .stroke(AppColors.hairline(for: colorScheme), lineWidth: 1)
        )
    }
}

private struct OwnerCommandSignalButton: View {
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    let colorScheme: ColorScheme
    let title: String
    let detail: String
    let iconName: String
    let isEnabled: Bool
    let accessibilityIdentifier: String?
    let action: () -> Void

    init(
        colorScheme: ColorScheme,
        title: String,
        detail: String,
        iconName: String,
        isEnabled: Bool,
        accessibilityIdentifier: String? = nil,
        action: @escaping () -> Void
    ) {
        self.colorScheme = colorScheme
        self.title = title
        self.detail = detail
        self.iconName = iconName
        self.isEnabled = isEnabled
        self.accessibilityIdentifier = accessibilityIdentifier
        self.action = action
    }

    var body: some View {
        let button = Button(action: action) {
            VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingPill) {
                HStack {
                    Image(systemName: iconName)
                        .font(.subheadline.weight(.bold))
                        .foregroundColor(AppColors.accent(for: colorScheme))

                    Spacer()

                    Image(systemName: "arrow.up.right")
                        .font(.caption.weight(.bold))
                        .foregroundColor(AppColors.secondaryText(for: colorScheme))
                        .opacity(isEnabled ? 1 : 0.35)
                }

                Text(title)
                    .font(.inter(.subheadline).weight(.semibold))
                    .foregroundColor(AppColors.text(for: colorScheme))

                Text(detail)
                    .font(.inter(.caption))
                    .foregroundColor(AppColors.secondaryText(for: colorScheme))
                    .lineLimit(dynamicTypeSize.isAccessibilitySize ? nil : 2)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(14)
            .background(AppColors.cardBackground(for: colorScheme).opacity(isEnabled ? 0.95 : 0.45))
            .clipShape(RoundedRectangle(cornerRadius: SkydownLayout.messageBubbleRadius, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: SkydownLayout.messageBubbleRadius, style: .continuous)
                    .stroke(AppColors.accent(for: colorScheme).opacity(isEnabled ? 0.14 : 0.06), lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
        .skydownInteractiveFeedback()
        .disabled(!isEnabled)
        .accessibilityElement(children: .combine)
        .accessibilityLabel(title)
        .accessibilityValue(detail)
        .accessibilityHint(isEnabled ? "Öffnet den Bereich; ändert keine Einstellung durch bloßes Öffnen." : "Für dieses Konto gesperrt.")

        if let accessibilityIdentifier, !accessibilityIdentifier.isEmpty {
            button.accessibilityIdentifier(accessibilityIdentifier)
        } else {
            button
        }
    }
}
