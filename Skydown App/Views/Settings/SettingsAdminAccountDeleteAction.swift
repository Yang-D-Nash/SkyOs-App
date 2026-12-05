import SwiftUI

/// Owner-only removal of another account. The server runs the same cleanup as
/// self-deletion and refuses the owner account, the caller and accounts with orders.
struct SettingsAdminAccountDeleteAction: View {
    let username: String
    let email: String
    let colorScheme: ColorScheme
    let onDelete: () async -> Result<String, Error>

    @State private var confirms = false
    @State private var isDeleting = false
    @State private var errorMessage: String?

    var body: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingMicro) {
            SkydownBrandActionButton(
                title: isDeleting
                    ? AppLocalized.text("settings.user.delete_account_running", fallback: "Deleting...")
                    : AppLocalized.text("settings.user.delete_account", fallback: "Delete account"),
                systemImage: isDeleting ? "hourglass" : "trash",
                accent: AppColors.error(for: colorScheme),
                colorScheme: colorScheme,
                role: .muted,
                isEnabled: !isDeleting,
                isLoading: isDeleting,
                font: .inter(.subheadline).weight(.semibold),
                cornerRadius: SkydownLayout.denseRadius,
                verticalPadding: 12,
                action: { if !isDeleting { confirms = true } }
            )
            if let errorMessage {
                SkydownStatusCard(title: AppLocalized.text("settings.user.delete_account", fallback: "Delete account"),
                    message: errorMessage, systemImage: "exclamationmark.triangle",
                    accent: AppColors.error(for: colorScheme), colorScheme: colorScheme)
            }
        }
        .alert(AppLocalized.text("settings.user.delete_account_confirm_title", fallback: "Delete account permanently?"),
               isPresented: $confirms) {
            Button(AppLocalized.text("settings.user.delete_account", fallback: "Delete account"), role: .destructive, action: delete)
            Button(AppLocalized.text("common.cancel", fallback: "Cancel"), role: .cancel) {}
        } message: {
            Text(String(format: AppLocalized.text("settings.user.delete_account_confirm_message",
                fallback: "%@ (%@): login, profile, chats, notifications and uploads will be removed. This cannot be undone."),
                username, email))
        }
    }

    private func delete() {
        guard !isDeleting else { return }
        isDeleting = true
        errorMessage = nil
        Task {
            let result = await onDelete()
            await MainActor.run {
                isDeleting = false
                if case .failure(let error) = result { errorMessage = error.localizedDescription }
            }
        }
    }
}
