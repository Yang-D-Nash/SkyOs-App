import SwiftUI

/// Compact, named capture actions. The feature still owns drafts and saving.
struct HomeCaptureShortcuts: View {
    let colorScheme: ColorScheme
    let onCreateReminder: () -> Void
    let onCreateTask: () -> Void
    let onCreateNote: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var availableWidth: CGFloat = 320
    @ScaledMetric(relativeTo: .caption) private var detailRoom: CGFloat = 36

    var body: some View {
        let compact = availableWidth >= 320 && typeSize <= .xLarge
        let layout = compact ? AnyLayout(HStackLayout(spacing: 8)) : AnyLayout(VStackLayout(spacing: 8))
        layout {
            shortcut("home.capture.reminder", fallback: "Reminder", detail: "With a time",
                icon: "bell.badge", compact: compact, action: onCreateReminder)
            shortcut("home.capture.task", fallback: "Task", detail: "To check off",
                icon: "checkmark.circle", compact: compact, action: onCreateTask)
            shortcut("home.capture.note", fallback: "Note", detail: "Capture an idea",
                icon: "square.and.pencil", compact: compact, action: onCreateNote)
        }
        .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { availableWidth = $0 }
    }

    private func shortcut(_ key: String, fallback: String, detail: String, icon: String,
                          compact: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            let layout = compact ? AnyLayout(VStackLayout(alignment: .leading, spacing: 8))
                : AnyLayout(HStackLayout(alignment: .center, spacing: 12))
            layout {
                Image(systemName: icon).font(.system(size: 20, weight: .medium))
                    .foregroundStyle(AppColors.accent(for: colorScheme)).accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 4) {
                    Text(AppLocalized.text(key, fallback: fallback)).font(AppTypography.buttonLabel)
                    Text(AppLocalized.text(key + ".detail", fallback: detail)).font(AppTypography.bodyCaption)
                        .foregroundStyle(AppColors.secondaryText(for: colorScheme))
                        .frame(minHeight: compact ? detailRoom : 0, alignment: .topLeading)
                }
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                if !compact {
                    Image(systemName: "plus").font(.subheadline)
                        .foregroundStyle(AppColors.secondaryText(for: colorScheme)).accessibilityHidden(true)
                }
            }
            .foregroundStyle(AppColors.text(for: colorScheme))
            .frame(maxWidth: .infinity, minHeight: compact ? 80 : 48, alignment: .leading).padding(12)
            .skydownPanelSurface(colorScheme: colorScheme, cornerRadius: 14, appearance: .quiet)
            .contentShape(RoundedRectangle(cornerRadius: 14))
        }
        .buttonStyle(SkydownTactileButtonStyle())
        .accessibilityIdentifier(key)
    }
}
