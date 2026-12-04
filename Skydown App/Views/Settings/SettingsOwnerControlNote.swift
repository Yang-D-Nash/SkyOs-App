import SwiftUI

struct SettingsOwnerControlNote: View {
    let colorScheme: ColorScheme
    var body: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingMicro) {
            Text(AppLocalized.text("settings.owner_control.title", fallback: "Owner control"))
                .font(.inter(.subheadline).weight(.semibold))
                .foregroundColor(AppColors.text(for: colorScheme))

            Text(AppLocalized.text("settings.owner_control.subtitle", fallback: "Manage payments, roles, AI, and app operations here."))
                .font(.inter(.footnote))
                .foregroundColor(AppColors.secondaryText(for: colorScheme))
        }
    }
}
