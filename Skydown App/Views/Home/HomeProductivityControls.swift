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
            .font(emphasizesWeight ? .inter(.caption2).weight(.bold) : .inter(.caption2).weight(.medium))
            .foregroundColor(AppColors.text(for: colorScheme).opacity(emphasizesWeight ? 0.55 : 0.5))
    }
}

struct HomeRecoveryInlineBanner: View {
    let colorScheme: ColorScheme
    let syncPaused: Bool
    let onRetry: () -> Void

    var body: some View {
        SkydownStatePanel(
            title: AppLocalized.text("home.ui.sync_title", fallback: "Overview may be out of date"),
            message: syncPaused ? AppLocalized.text("home.recovery.sync_paused", fallback: "Sync is paused. Tap Refresh to continue.")
                : AppLocalized.text("home.ui.sync_body", fallback: "Check your connection and reload to see the latest information."),
            colorScheme: colorScheme, systemImage: "arrow.clockwise.circle",
            actionTitle: AppLocalized.text("common.retry", fallback: "Retry"), action: onRetry,
            tone: .warning
        )
    }
}

struct HomeCollapsedMetricChip: View {
    let title: String
    let systemImage: String
    let count: Int
    let colorScheme: ColorScheme
    let onTap: () -> Void

    var body: some View {
        Button {
            SkydownHaptics.selection()
            onTap()
        } label: {
            VStack(spacing: 8) {
                HStack(spacing: 6) {
                    Image(systemName: systemImage).font(.system(size: 18, weight: .medium)).accessibilityHidden(true)
                    HomeCountBadge(count: count)
                }
                Text(title)
                    .font(.inter(.caption2).weight(.semibold))
                    .lineLimit(1).minimumScaleFactor(0.9)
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
            font: .inter(.subheadline).weight(.semibold),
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
