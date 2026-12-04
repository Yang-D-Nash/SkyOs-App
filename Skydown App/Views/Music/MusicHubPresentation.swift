import SwiftUI

struct ShellActionCard: View {
    @Environment(\.colorScheme) private var colorScheme
    let eyebrow: String
    let title: String
    let subtitle: String
    let detail: String
    let accent: Color
    let systemImage: String
    let badges: [String]
    let accessibilityID: String?
    let action: () -> Void

    init(
        eyebrow: String,
        title: String,
        subtitle: String,
        detail: String,
        accent: Color,
        systemImage: String,
        badges: [String],
        accessibilityID: String? = nil,
        action: @escaping () -> Void
    ) {
        self.eyebrow = eyebrow
        self.title = title
        self.subtitle = subtitle
        self.detail = detail
        self.accent = accent
        self.systemImage = systemImage
        self.badges = badges
        self.accessibilityID = accessibilityID
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingComfortable) {
                HStack(alignment: .top, spacing: SkydownLayout.stackSpacingRelaxed) {
                    ZStack {
                        RoundedRectangle(cornerRadius: SkydownLayout.messageBubbleRadius, style: .continuous)
                            .fill(
                                LinearGradient(
                                    colors: [
                                        accent.opacity(colorScheme == .dark ? 0.14 : 0.18),
                                        AppColors.cardBackground(for: colorScheme)
                                    ],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )

                        Image(systemName: systemImage)
                            .font(.title3.weight(.bold))
                            .foregroundColor(accent)
                    }
                    .frame(width: 54, height: 54)

                    VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingDense) {
                        Text(eyebrow.uppercased())
                            .font(AppTypography.heroEyebrow)
                            .tracking(1.1)
                            .foregroundColor(accent)

                        Text(title)
                            .font(.inter(size: 20, weight: .black, relativeTo: .title3))
                            .foregroundColor(AppColors.text(for: colorScheme))

                        Text(subtitle)
                            .font(.inter(.footnote).weight(.semibold))
                            .foregroundColor(AppColors.secondaryText(for: colorScheme))
                            .multilineTextAlignment(.leading)
                    }

                    Spacer(minLength: 10)

                    Image(systemName: "arrow.up.right")
                        .font(.headline.weight(.bold))
                        .foregroundColor(AppColors.text(for: colorScheme))
                        .padding(10)
                        .background(
                            Circle()
                                .fill(accent.opacity(colorScheme == .dark ? 0.14 : 0.10))
                        )
                }

                Text(detail)
                    .font(.inter(.footnote).weight(.medium))
                    .foregroundColor(AppColors.secondaryText(for: colorScheme))
                    .multilineTextAlignment(.leading)

                HStack(spacing: SkydownLayout.stackSpacingMicro) {
                    ForEach(badges, id: \.self) { badge in
                        Text(badge)
                            .font(.inter(.caption).weight(.semibold))
                            .foregroundColor(accent)
                            .padding(.horizontal, 11)
                            .padding(.vertical, 7)
                            .skydownCapsuleSurface(colorScheme: colorScheme, accent: accent)
                    }
                }
            }
            .padding(SkydownLayout.heroPadding)
            .frame(maxWidth: .infinity, minHeight: 168, alignment: .leading)
            .skydownPanelSurface(
                colorScheme: colorScheme,
                accent: accent,
                cornerRadius: SkydownLayout.heroCornerRadius,
                shadowRadius: 10,
                shadowYOffset: 5
            )
        }
        .accessibilityIdentifier(accessibilityID ?? title)
        .buttonStyle(SkydownTactileButtonStyle())
    }
}

struct MusicHubStatusCard: View {
    @Environment(\.colorScheme) private var colorScheme
    let title: String
    let value: String
    let accent: Color

    var body: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingMicro) {
            Text(title.uppercased())
                .font(AppTypography.heroEyebrow)
                .tracking(1.1)
                .foregroundColor(accent)

            Text(value)
                .font(.inter(.footnote).weight(.semibold))
                .foregroundColor(AppColors.text(for: colorScheme))
                .multilineTextAlignment(.leading)
        }
        .padding(SkydownLayout.cardPadding)
        .frame(maxWidth: .infinity, alignment: .leading)
        .skydownPanelSurface(
            colorScheme: colorScheme,
            accent: accent,
            cornerRadius: SkydownLayout.cardCornerRadius,
            shadowRadius: 10,
            shadowYOffset: 6
        )
    }
}
