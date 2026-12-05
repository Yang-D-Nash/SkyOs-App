import SwiftUI

/// Supplied selections/values only; permission filtering stays in the account editor.
struct SettingsManagedRoleSelection: View {
    let value: String
    let choices: [SkydownEditorChoice]
    let enabled: Bool
    let onChange: (String) -> Void
    let colorScheme: ColorScheme
    var body: some View {
        SkydownEditorChoiceField(label: AppLocalized.text("settings.user.role_label", fallback: "Role"),
            selection: Binding(get: { value }, set: { if enabled { onChange($0) } }), choices: choices, colorScheme: colorScheme)
            .disabled(!enabled)
    }
}

struct SettingsManagedLimitFields: View {
    @Binding var text: String
    @Binding var visual: String
    @Binding var agent: String
    let colorScheme: ColorScheme
    var body: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingCompact) {
            Text(AppLocalized.text("settings.settings_managed_account_controls.daily_limits_draft", fallback: "Tageslimits · Entwurf")).font(AppTypography.sectionHeadline)
            field("Bot", $text); field("Visuals", $visual); field("Agent", $agent)
            Text(AppLocalized.text("settings.settings_managed_account_controls.whole_numbers_from_1", fallback: "Ganze Zahlen von 1 bis 100.000. Ungültige Eingaben werden nicht still durch Standardwerte ersetzt. Nutzungsgrenzen sind kein Eurodeckel."))
                .font(AppTypography.bodyCaption).foregroundStyle(AppColors.secondaryText(for: colorScheme))
        }
    }
    private func field(_ title: String, _ value: Binding<String>) -> some View {
        let issue = ManagedAccountEditorInput.issue(value.wrappedValue)
        let error: String? = issue.map { $0 == .required ? "Bitte ein Tageslimit eingeben." : $0 == .wholeNumber ? "Nur ganze Zahlen verwenden." : "Erlaubt sind 1 bis 100.000." }
        return SettingsFormInputField(title: title, text: value, colorScheme: colorScheme, placeholder: "1–100000", keyboardType: .numberPad, errorMessage: error)
    }
}

struct SettingsManagedAccountSummary: View {
    let savedRole: String
    let savedPlan: String
    let draftRole: String
    let draftPlan: String
    let colorScheme: ColorScheme
    var body: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingMicro) {
            Text(AppLocalized.text("settings.settings_managed_account_controls.saved_profile_state", fallback: "Gespeicherter Profilstand")).font(AppTypography.bodyCaption).foregroundStyle(AppColors.secondaryText(for: colorScheme))
            Text("\(savedRole) · \(savedPlan)").font(AppTypography.listTitle)
            Text(AppLocalized.text("settings.settings_managed_account_controls.your_draft", fallback: "Dein Entwurf")).font(AppTypography.bodyCaption).foregroundStyle(AppColors.secondaryText(for: colorScheme))
            Text("\(draftRole) · \(draftPlan)").font(AppTypography.listTitle)
            Text(AppLocalized.text("settings.settings_managed_account_controls.role_and_quota_are", fallback: "Rolle und Kontingent sind keine Abo-Bestellung. Creator/Studio benötigen eine gültige serverbestätigte Berechtigung. Ein Speichervorgang kauft, kündigt oder erstattet kein Abo."))
                .font(AppTypography.bodyCaption).foregroundStyle(AppColors.secondaryText(for: colorScheme))
        }
        .frame(maxWidth: .infinity, alignment: .leading).padding(16)
        .skydownPanelSurface(colorScheme: colorScheme, appearance: .quiet)
    }
}
