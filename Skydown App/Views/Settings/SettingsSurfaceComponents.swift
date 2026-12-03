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

    var body: some View {
        SkydownChoiceCard(
            title: title,
            subtitle: isSelected
                ? AppLocalized.text("design.choice.active", fallback: "Active")
                : AppLocalized.text("design.choice.select", fallback: "Tap to switch"),
            isSelected: isSelected,
            colorScheme: colorScheme,
            onSelect: onTap
        )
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
