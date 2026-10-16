import SwiftUI

/// Internal destinations remain visible instead of hiding off-screen in a chip rail.
struct SkydownDestinationCard: View {
    let title: String
    let systemImage: String
    let tint: Color
    let colorScheme: ColorScheme
    var subtitle: String? = nil
    let action: () -> Void

    var body: some View {
        Button {
            SkydownHaptics.selection()
            action()
        } label: {
            HStack(spacing: SkydownLayout.stackSpacingPill) {
                Image(systemName: systemImage)
                    .font(.title3.weight(.medium))
                    .foregroundStyle(tint)
                    .frame(width: SkydownLayout.destinationCardIconWidth)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                    .font(AppTypography.buttonLabel)
                    .foregroundStyle(AppColors.text(for: colorScheme))
                    .fixedSize(horizontal: false, vertical: true)
                    if let subtitle, !subtitle.isEmpty {
                        Text(subtitle)
                            .font(.subheadline)
                            .foregroundStyle(AppColors.secondaryText(for: colorScheme))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                Spacer(minLength: 0)
                Image(systemName: "chevron.right")
                    .font(.caption.weight(.medium))
                    .foregroundStyle(AppColors.secondaryText(for: colorScheme))
                    .accessibilityHidden(true)
            }
            .padding(SkydownLayout.cardPadding)
            .frame(maxWidth: .infinity, minHeight: SkydownLayout.destinationCardMinimumHeight, alignment: .leading)
            .background(AppColors.cardBackground(for: colorScheme),
                        in: RoundedRectangle(cornerRadius: SkydownLayout.cardCornerRadius, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: SkydownLayout.cardCornerRadius, style: .continuous)
                    .stroke(AppColors.secondaryText(for: colorScheme).opacity(0.18), lineWidth: 1)
            }
            .contentShape(RoundedRectangle(cornerRadius: SkydownLayout.cardCornerRadius, style: .continuous))
        }
        .buttonStyle(SkydownDestinationCardStyle())
        .accessibilityLabel(title)
        .accessibilityHint(subtitle ?? "")
    }
}

private struct SkydownDestinationCardStyle: ButtonStyle {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .opacity(configuration.isPressed ? 0.85 : 1)
            .scaleEffect(!reduceMotion && configuration.isPressed ? 0.985 : 1)
            .animation(reduceMotion ? nil : SkydownMotion.pressInteraction, value: configuration.isPressed)
    }
}

/// Compact portal chip (icon + title) for horizontal shortcut rows (e.g. Home “Portals”).
/// Matches Android `SkydownPortalChip` intent; tweak both when evolving the design system.
struct SkydownPortalChip: View {
    let title: String
    let systemImage: String
    let tint: Color
    let colorScheme: ColorScheme
    let action: () -> Void

    var body: some View {
        Button {
            SkydownHaptics.selection()
            action()
        } label: {
            HStack(spacing: SkydownLayout.stackSpacingDense) {
                Image(systemName: systemImage)
                    .font(.caption.weight(.medium))
                Text(title)
                    .font(.caption.weight(.semibold))
            }
            .padding(.horizontal, 13)
            .padding(.vertical, 10)
            .frame(minWidth: SkydownLayout.minimumTouchTarget,
                   minHeight: SkydownLayout.minimumTouchTarget)
            .background(
                RoundedRectangle(cornerRadius: SkydownLayout.tightRadius, style: .continuous)
                    .fill(AppColors.secondaryBackground(for: colorScheme).opacity(0.58))
            )
            .overlay(
                RoundedRectangle(cornerRadius: SkydownLayout.tightRadius, style: .continuous)
                    .stroke(tint.opacity(0.16), lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
        .foregroundColor(tint)
        .contentShape(RoundedRectangle(cornerRadius: SkydownLayout.tightRadius, style: .continuous))
        .skydownTactileAction()
        .accessibilityLabel(title)
    }
}
