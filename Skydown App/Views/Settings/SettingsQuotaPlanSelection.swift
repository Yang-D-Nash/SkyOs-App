import SwiftUI

struct SettingsQuotaPlanSelection: View {
    let colorScheme: ColorScheme
    let draftRole: UserRole
    @Binding var draftQuotaPlan: UserQuotaPlan
    let titleForPlan: (UserQuotaPlan) -> String
    let summaryForPlan: (UserQuotaPlan) -> String
    private var selectedPlan: UserQuotaPlan {
        UserQuotaPlan(rawValue: ManagedAccountEditorInput.plan(role: draftRole.rawValue, selected: draftQuotaPlan.rawValue)) ?? .free
    }

    var body: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingPill) {
            Text(AppLocalized.text("settings.settings_quota_plan_selection.ai_quota_not_a", fallback: "KI-Kontingent · kein Abo-Kauf"))
                .font(.inter(.subheadline).weight(.semibold))
                .foregroundColor(AppColors.text(for: colorScheme))

            SkydownEditorChoiceField(label: "Kontingentmodell", selection: Binding(get: { selectedPlan.rawValue }, set: { raw in
                if ManagedAccountEditorInput.planChoices(role: draftRole.rawValue).contains(raw), let plan = UserQuotaPlan(rawValue: raw) { draftQuotaPlan = plan }
            }), choices: ManagedAccountEditorInput.planChoices(role: draftRole.rawValue).compactMap { raw in
                UserQuotaPlan(rawValue: raw).map { SkydownEditorChoice(id: raw, title: titleForPlan($0)) }
            }, colorScheme: colorScheme)
            Text(summaryForPlan(selectedPlan))
                .font(.inter(.footnote))
                .foregroundColor(AppColors.secondaryText(for: colorScheme))
        }
    }
}
