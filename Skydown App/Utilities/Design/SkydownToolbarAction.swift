import SwiftUI

/// Compact chrome, not a replacement for explanatory primary actions in page content.
struct SkydownToolbarAction: View {
    let title: String
    let systemImage: String
    var isEnabled = true
    var isLoading = false
    var prefersIconOnly = false
    let action: () -> Void

    var body: some View {
        Button {
            guard isEnabled, !isLoading else { return }
            SkydownHaptics.selection()
            action()
        } label: {
            Group {
                if isLoading {
                    ProgressView().accessibilityHidden(true)
                } else if prefersIconOnly {
                    Image(systemName: systemImage).accessibilityHidden(true)
                } else {
                    ViewThatFits(in: .horizontal) {
                        Label(title, systemImage: systemImage)
                            .fixedSize(horizontal: true, vertical: false)
                        Image(systemName: systemImage).accessibilityHidden(true)
                    }
                }
            }
            .font(.inter(.body).weight(.semibold))
            .frame(minWidth: SkydownLayout.minimumTouchTarget,
                   minHeight: SkydownLayout.minimumTouchTarget)
            .contentShape(Rectangle())
        }
        .disabled(!isEnabled || isLoading)
        .accessibilityLabel(title)
        .accessibilityValue(isLoading ? AppLocalized.text("common.loading", fallback: "Wird geladen") : "")
        .help(title)
        .skydownTactileAction()
    }
}
