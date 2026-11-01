import SwiftUI

/// Compact, named capture actions. The feature still owns drafts and saving.
struct HomeCaptureShortcuts: View {
    let colorScheme: ColorScheme
    let onCreateReminder: () -> Void
    let onCreateTask: () -> Void
    let onCreateNote: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let layout = typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(spacing: 8)) : AnyLayout(HStackLayout(spacing: 8))
        layout {
            shortcut("home.capture.reminder", fallback: "Erinnerung", icon: "bell.badge", action: onCreateReminder)
            shortcut("home.capture.task", fallback: "Aufgabe", icon: "checkmark.circle", action: onCreateTask)
            shortcut("home.capture.note", fallback: "Notiz", icon: "square.and.pencil", action: onCreateNote)
        }
    }

    private func shortcut(_ key: String, fallback: String, icon: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Image(systemName: icon).font(.system(size: 20, weight: .medium))
                    .foregroundStyle(AppColors.accent(for: colorScheme)).accessibilityHidden(true)
                Text(AppLocalized.text(key, fallback: fallback)).font(.caption.weight(.semibold))
                    .lineLimit(typeSize.isAccessibilitySize ? nil : 1)
                    .minimumScaleFactor(0.9)
            }
            .foregroundStyle(AppColors.text(for: colorScheme))
            .frame(maxWidth: .infinity, minHeight: 64).padding(8)
            .skydownPanelSurface(colorScheme: colorScheme, cornerRadius: 14, appearance: .quiet)
            .contentShape(RoundedRectangle(cornerRadius: 14))
        }
        .buttonStyle(SkydownTactileButtonStyle())
        .accessibilityIdentifier(key)
    }
}
