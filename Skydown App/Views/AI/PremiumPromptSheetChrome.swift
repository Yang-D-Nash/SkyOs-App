//
//  PremiumPromptSheetChrome.swift
//  Skydown — shared layout for AI & Agent prompt sheets (calm hierarchy, card sections).
//

import SwiftUI

// MARK: - Header

struct PremiumPromptSheetHeader: View {
    let iconSystemName: String
    let title: String
    let subtitle: String
    let accent: Color
    let colorScheme: ColorScheme
    let onDismiss: () -> Void

    var body: some View {
        PromptStageHeader(title: title, subtitle: subtitle, symbol: iconSystemName,
                          accent: accent, colorScheme: colorScheme, onDismiss: onDismiss)
    }
}

// MARK: - Section

struct PremiumPromptSectionHeader: View {
    let title: String
    var footnote: String? = nil
    let accent: Color
    let colorScheme: ColorScheme

    var body: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingNano) {
            Text(title.uppercased())
                .font(AppTypography.sectionEyebrow)
                .accessibilityAddTraits(.isHeader)
                .tracking(0.6)
                .foregroundColor(accent.opacity(0.95))
            if let footnote, !footnote.isEmpty {
                Text(footnote)
                    .font(.inter(.caption))
                    .foregroundColor(AppColors.secondaryText(for: colorScheme))
            }
        }
    }
}

struct PremiumPromptCard<Content: View>: View {
    let colorScheme: ColorScheme
    var emphasisAccent: Color? = nil
    var isFocused = false
    @ViewBuilder var content: () -> Content
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        content()
            .padding(SkydownLayout.cardPadding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .skydownPanelSurface(colorScheme: colorScheme, accent: emphasisAccent, cornerRadius: SkydownLayout.heroCornerRadius, appearance: .quiet)
            .overlay {
                RoundedRectangle(cornerRadius: SkydownLayout.heroCornerRadius, style: .continuous)
                    .strokeBorder(isFocused ? (emphasisAccent ?? AppColors.accent(for: colorScheme)) : .clear, lineWidth: 2)
                    .allowsHitTesting(false)
            }
            .animation(reduceMotion ? nil : SkydownMotion.microInteraction, value: isFocused)
    }
}

// MARK: - Primary CTA

struct PremiumPromptPrimaryButton: View {
    let title: String
    let systemImage: String
    let accent: Color
    let colorScheme: ColorScheme
    let isEnabled: Bool
    var isLoading: Bool = false
    let action: () -> Void
    @Environment(\.accessibilityReduceMotion) private var accessibilityReduceMotion

    var body: some View {
        SkydownBrandActionButton(
            title: title,
            systemImage: systemImage,
            accent: accent,
            colorScheme: colorScheme,
            isEnabled: isEnabled,
            isLoading: isLoading,
            font: .inter(.subheadline).weight(.semibold),
            cornerRadius: SkydownLayout.buttonCornerRadius + 2,
            verticalPadding: 12,
            action: action
        )
        .animation(
            SkydownMotion.preferredContentReveal(accessibilityReduceMotion: accessibilityReduceMotion),
            value: isEnabled
        )
    }
}

// MARK: - Dropdown settings (menu pickers, kompakt, eine Karte)

struct PremiumPromptSettingsDropdownCard<Content: View>: View {
    let colorScheme: ColorScheme
    var emphasisAccent: Color? = nil
    @ViewBuilder var content: () -> Content

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            content()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, 4)
        .padding(.horizontal, SkydownLayout.tightRadius)
        .skydownPanelSurface(colorScheme: colorScheme, accent: emphasisAccent, cornerRadius: SkydownLayout.heroCornerRadius, appearance: .quiet)
    }
}
