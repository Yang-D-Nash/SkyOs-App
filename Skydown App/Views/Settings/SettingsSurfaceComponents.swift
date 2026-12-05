import SwiftUI

struct SettingsInfoRow: View {
    let title: String
    let value: String
    let colorScheme: ColorScheme
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        Group {
            if dynamicTypeSize.isAccessibilitySize {
                stacked
            } else {
                ViewThatFits(in: .horizontal) {
                    HStack(alignment: .firstTextBaseline, spacing: 16) {
                        titleText.fixedSize()
                        Spacer(minLength: 8)
                        valueText.fixedSize()
                    }
                    stacked
                }
            }
        }.frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityElement(children: .combine)
    }

    private var stacked: some View {
        VStack(alignment: .leading, spacing: 4) {
            titleText
            valueText
        }
    }

    private var titleText: some View {
        Text(title).foregroundStyle(AppColors.text(for: colorScheme))
            .fixedSize(horizontal: false, vertical: true)
    }
    private var valueText: some View {
        Text(value).foregroundStyle(AppColors.secondaryText(for: colorScheme))
            .fixedSize(horizontal: false, vertical: true)
    }
}

struct SettingsSectionCard<Content: View>: View {
    let title: String
    let colorScheme: ColorScheme
    @ViewBuilder let content: Content

    // SKYDOWN Deep, Phase 7: Einstellungen ruhig – keine Box, Gruppen trennt eine an den Enden auslaufende Lichtlinie.
    var body: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingRelaxed) {
            Text(title)
                .font(AppTypography.sectionHeadline)
                .foregroundStyle(AppColors.text(for: colorScheme))
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            content
        }
        .padding(.top, SkydownLayout.stackSpacingRelaxed)
        .frame(maxWidth: .infinity, alignment: .leading)
        .overlay(alignment: .top) {
            LinearGradient(colors: [.clear, AppColors.hairline(for: colorScheme), .clear],
                startPoint: .leading, endPoint: .trailing)
                .frame(height: 1).accessibilityHidden(true)
        }
    }
}

struct SettingsToggleCard: View {
    let colorScheme: ColorScheme
    let title: String
    let subtitle: String
    @Binding var isOn: Bool
    var isEnabled: Bool = true

    var body: some View {
        SkydownToggleRow(
            title: title, isOn: $isOn, colorScheme: colorScheme,
            subtitle: subtitle, isEnabled: isEnabled
        )
    }
}

struct AppearanceChoiceCard: View {
    let colorScheme: ColorScheme
    let title: String
    let isSelected: Bool
    let onTap: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// Listenzeile wie in den Systemeinstellungen: eine Haarlinie, Häkchen am gewählten Eintrag, kein Kasten
    /// (Premium-Audit 04.12.; vorher gerahmte Karte mit „Tippen zum Wechseln“). Android: AppearanceChoiceRow.
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: SkydownLayout.stackSpacingCompact) {
                Text(title)
                    .font(.inter(.body).weight(isSelected ? .semibold : .regular))
                    .foregroundStyle(AppColors.text(for: colorScheme))
                    .lineLimit(1)
                Spacer(minLength: 0)
                Image(systemName: "checkmark")
                    .font(.body.weight(.semibold))
                    .foregroundStyle(AppColors.accent(for: colorScheme))
                    .opacity(isSelected ? 1 : 0)
                    .scaleEffect(isSelected || reduceMotion ? 1 : 0.6)
                    .accessibilityHidden(true)
            }
            .frame(maxWidth: .infinity, minHeight: SkydownLayout.minimumTouchTarget + 8, alignment: .leading)
            .overlay(alignment: .bottom) {
                AppColors.text(for: colorScheme).opacity(0.12).frame(height: 1).accessibilityHidden(true)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .skydownTactileAction()
        .sensoryFeedback(.selection, trigger: isSelected)
        .animation(reduceMotion ? nil : SkydownMotion.microInteraction, value: isSelected)
        .accessibilityAddTraits(isSelected ? [.isSelected, .isButton] : .isButton)
    }
}

struct SettingsBadge: View {
    let text: String
    let colorScheme: ColorScheme
    var onTap: (() -> Void)? = nil

    var body: some View {
        SkydownStatusBadge(text: text, colorScheme: colorScheme, onTap: onTap)
    }
}

/// Owner AI runtime: the app's AI runs over the Skydown gateway (free providers, per-user limits on the server).
struct SettingsAIGatewayStatusCard: View {
    let colorScheme: ColorScheme

    var body: some View {
        HStack(alignment: .top, spacing: SkydownLayout.stackSpacingMicro) {
            Image(systemName: "checkmark.seal.fill")
                .font(.subheadline.weight(.bold))
                .foregroundColor(AppColors.success(for: colorScheme))
                .padding(.top, 1)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 4) {
                Text(AppLocalized.text("settings.ai_runtime.gateway.title", fallback: "KI läuft über das Skydown-Gateway"))
                    .font(.inter(.subheadline).weight(.semibold))
                    .foregroundColor(AppColors.text(for: colorScheme))
                Text(AppLocalized.text("settings.ai_runtime.gateway.detail",
                                       fallback: "Chat, Bilder, Co-Writer und Agent laufen kostenlos. Limits pro Nutzer gelten auf dem Server; Owner und Crew (Internal Team) sind ausgenommen."))
                    .font(AppTypography.bodyCaption)
                    .foregroundColor(AppColors.secondaryText(for: colorScheme))
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .skydownPanelSurface(colorScheme: colorScheme, accent: AppColors.success(for: colorScheme),
                             cornerRadius: SkydownLayout.compactRadius, appearance: .quiet)
        .accessibilityElement(children: .combine)
    }
}

struct SettingsLockedHintCard: View {
    let colorScheme: ColorScheme
    let text: String

    var body: some View {
        HStack(alignment: .top, spacing: SkydownLayout.stackSpacingMicro) {
            Image(systemName: "lock.fill")
                .font(.caption.weight(.bold))
                .foregroundColor(AppColors.error(for: colorScheme))
                .padding(.top, 2)

            Text(text)
                .font(AppTypography.bodyCaption)
                .foregroundColor(AppColors.text(for: colorScheme))
                .fixedSize(horizontal: false, vertical: true)
                .multilineTextAlignment(.leading)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .skydownPanelSurface(colorScheme: colorScheme, accent: AppColors.error(for: colorScheme),
                             cornerRadius: SkydownLayout.compactRadius, appearance: .quiet)
    }
}
