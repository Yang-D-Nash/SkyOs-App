import SwiftUI

struct HomeSectionEyebrow: View {
    let text: String
    let colorScheme: ColorScheme
    var emphasizesWeight: Bool = false

    init(_ text: String, colorScheme: ColorScheme, emphasizesWeight: Bool = false) {
        self.text = text
        self.colorScheme = colorScheme
        self.emphasizesWeight = emphasizesWeight
    }

    var body: some View {
        Text(text)
            .font(emphasizesWeight ? .caption2.weight(.bold) : .caption2.weight(.medium))
            .foregroundColor(AppColors.text(for: colorScheme).opacity(emphasizesWeight ? 0.55 : 0.5))
    }
}

struct HomeRecoveryInlineBanner: View {
    let colorScheme: ColorScheme
    let message: String
    let onRetry: () -> Void

    var body: some View {
        HStack(alignment: .center, spacing: SkydownLayout.stackSpacingTick) {
            Image(systemName: "arrow.clockwise.circle")
                .font(.caption.weight(.semibold))
                .foregroundColor(AppColors.accentMystic(for: colorScheme))
            Text(message)
                .font(.caption2)
                .foregroundColor(AppColors.secondaryText(for: colorScheme))
                .lineLimit(2)
            Spacer(minLength: 6)
            SkydownBrandActionButton(
                title: AppLocalized.text("common.retry", fallback: "Retry"),
                accent: AppColors.accentMystic(for: colorScheme),
                colorScheme: colorScheme,
                role: .muted,
                font: .caption.weight(.semibold),
                cornerRadius: SkydownLayout.compactRadius,
                verticalPadding: 6,
                expandToFullWidth: false,
                action: onRetry
            )
            .accessibilityLabel(AppLocalized.text("common.retry", fallback: "Retry"))
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 8)
        .background(AppColors.cardBackground(for: colorScheme).opacity(0.72))
        .clipShape(RoundedRectangle(cornerRadius: SkydownLayout.pillSoftRadius, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: SkydownLayout.pillSoftRadius, style: .continuous)
                .stroke(AppColors.accentMystic(for: colorScheme).opacity(0.16), lineWidth: 1)
        )
    }
}

struct HomeCollapsedMetricChip: View {
    let title: String
    let count: Int
    let colorScheme: ColorScheme
    let onTap: () -> Void

    var body: some View {
        Button {
            SkydownHaptics.selection()
            onTap()
        } label: {
            HStack(spacing: SkydownLayout.stackSpacingTick) {
                Text(title)
                    .font(.caption2.weight(.semibold))
                    .fixedSize(horizontal: false, vertical: true)
                HomeCountBadge(count: count)
            }
            .frame(maxWidth: .infinity, minHeight: SkydownLayout.minimumTouchTarget)
            .padding(.horizontal, 8)
            .background(AppColors.cardBackground(for: colorScheme).opacity(0.8))
            .clipShape(RoundedRectangle(cornerRadius: SkydownLayout.pillSoftRadius, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: SkydownLayout.pillSoftRadius, style: .continuous)
                    .stroke(AppColors.secondaryText(for: colorScheme).opacity(0.14), lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
        .skydownTactileAction()
        .accessibilityLabel("\(title), \(count)")
    }
}

struct HomeQuickActionButton: View {
    let title: String
    let systemImage: String?
    let badgeCount: Int?
    let colorScheme: ColorScheme
    let isLoading: Bool
    let isDisabled: Bool
    let onTap: () -> Void
    private var accessibilityLabelText: String {
        if let badgeCount {
            return "\(title), \(badgeCount)"
        }
        return title
    }

    init(
        title: String,
        systemImage: String? = nil,
        badgeCount: Int? = nil,
        colorScheme: ColorScheme,
        isLoading: Bool = false,
        isDisabled: Bool = false,
        onTap: @escaping () -> Void
    ) {
        self.title = title
        self.systemImage = systemImage
        self.badgeCount = badgeCount
        self.colorScheme = colorScheme
        self.isLoading = isLoading
        self.isDisabled = isDisabled
        self.onTap = onTap
    }

    var body: some View {
        SkydownBrandActionButton(
            title: title,
            systemImage: systemImage,
            accent: AppColors.accent(for: colorScheme),
            colorScheme: colorScheme,
            role: .muted,
            isEnabled: !isDisabled,
            isLoading: isLoading,
            font: .subheadline.weight(.semibold),
            cornerRadius: SkydownLayout.compactRadius,
            verticalPadding: SkydownLayout.stackSpacingChrome,
            action: onTap
        )
        .overlay(alignment: .topTrailing) {
            if let badgeCount {
                HomeCountBadge(count: badgeCount)
                    .offset(x: SkydownLayout.nanoCorner, y: -SkydownLayout.nanoCorner)
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)
            }
        }
        .accessibilityLabel(accessibilityLabelText)
    }
}
