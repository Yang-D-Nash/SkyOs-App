import SwiftUI

struct StudioContactDestination: Identifiable {
    let id: String
    let title: String
    let systemImage: String
    let onOpen: () -> Void
}

/// Real profile contact destinations; no booking or request is created by viewing this row.
struct StudioContactActions: View {
    let destinations: [StudioContactDestination]
    let colorScheme: ColorScheme

    var body: some View {
        if !destinations.isEmpty {
            VStack(alignment: .leading, spacing: 8) {
                Text(AppLocalized.text("studio.contact.title", fallback: "Contact"))
                    .font(AppTypography.sectionHeadline).accessibilityAddTraits(.isHeader)
                SkydownActionGroup {
                    ForEach(destinations) { destination in
                        Button(action: destination.onOpen) {
                            Label(destination.title, systemImage: destination.systemImage)
                                .font(AppTypography.buttonLabel).fixedSize(horizontal: false, vertical: true)
                                .frame(minHeight: SkydownLayout.minimumTouchTarget, alignment: .leading)
                        }
                        .buttonStyle(SkydownTactileButtonStyle())
                    }
                }
                .foregroundStyle(AppColors.accentMystic(for: colorScheme))
            }
            .accessibilityIdentifier("studio.contact.actions")
        }
    }
}
