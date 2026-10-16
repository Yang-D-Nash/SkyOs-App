import SwiftUI

struct SettingsProfileEditorCard: View {
    let colorScheme: ColorScheme
    @Binding var username: String
    @Binding var whatsApp: String
    @Binding var tagline: String
    @Binding var bio: String
    @Binding var instagramHandle: String
    let isSaving: Bool
    let onSave: () -> Void

    private var initials: String {
        let trimmed = username.trimmingCharacters(in: .whitespacesAndNewlines)
        return String(trimmed.prefix(1)).uppercased()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingRelaxed) {
            HStack(spacing: SkydownLayout.stackSpacingCompact) {
                ZStack {
                    Circle()
                        .fill(AppColors.accent(for: colorScheme).opacity(0.14))
                        .frame(width: 48, height: 48)

                    Text(initials.isEmpty ? "U" : initials)
                        .font(.headline.weight(.bold))
                        .foregroundColor(AppColors.accent(for: colorScheme))
                }

                VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingNano) {
                    Text(AppLocalized.text("settings.profile.title", fallback: "Profile"))
                        .font(.headline)
                        .foregroundColor(AppColors.text(for: colorScheme))

                    Text(AppLocalized.text("settings.profile.subtitle", fallback: "Username, tagline, and links."))
                        .font(.subheadline)
                        .foregroundColor(AppColors.secondaryText(for: colorScheme))
                }
            }

            SettingsFormInputField(
                title: AppLocalized.text("settings.profile.field.username", fallback: "Username"),
                text: $username,
                colorScheme: colorScheme,
                placeholder: AppLocalized.text("settings.profile.placeholder.username", fallback: "Your name")
            )

            SettingsFormInputField(
                title: AppLocalized.text("settings.profile.field.tagline", fallback: "Tagline"),
                text: $tagline,
                colorScheme: colorScheme,
                placeholder: AppLocalized.text("settings.profile.placeholder.tagline", fallback: "Short and clear")
            )

            SettingsMultilineInputField(
                title: AppLocalized.text("settings.profile.field.bio", fallback: "Bio"),
                text: $bio,
                colorScheme: colorScheme,
                placeholder: AppLocalized.text("settings.profile.placeholder.bio", fallback: "What are you about?")
            )

            SettingsFormInputField(
                title: "Instagram",
                text: $instagramHandle,
                colorScheme: colorScheme,
                placeholder: "@handle",
                keyboardType: .asciiCapable
            )

            SettingsFormInputField(
                title: "WhatsApp",
                text: $whatsApp,
                colorScheme: colorScheme,
                placeholder: "+49 ...",
                keyboardType: .phonePad
            )

            SkydownBrandActionButton(
                title: AppLocalized.text("settings.profile.save", fallback: "Save profile"),
                systemImage: "checkmark.circle.fill",
                accent: AppColors.accent(for: colorScheme),
                colorScheme: colorScheme,
                isEnabled: !isSaving,
                isLoading: isSaving,
                action: onSave
            )
            .skydownInteractiveFeedback()
        }
        .disabled(isSaving)
    }
}
