import SwiftUI

struct SettingsQuotaPlanSelection: View {
    let colorScheme: ColorScheme
    let draftRole: UserRole
    @Binding var draftQuotaPlan: UserQuotaPlan
    let titleForPlan: (UserQuotaPlan) -> String
    let summaryForPlan: (UserQuotaPlan) -> String

    var body: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingPill) {
            Text((draftRole == .admin || draftRole == .subadmin) ? "Abo-Modell" : "Kontingent")
                .font(.subheadline.weight(.semibold))
                .foregroundColor(AppColors.text(for: colorScheme))

            if draftRole == .user {
                HStack(spacing: SkydownLayout.stackSpacingPill) {
                    SettingsBadge(text: titleForPlan(.free), colorScheme: colorScheme)
                    Text(summaryForPlan(.free))
                        .font(.footnote)
                        .foregroundColor(AppColors.secondaryText(for: colorScheme))
                }
            } else {
                Menu {
                    ForEach([UserQuotaPlan.creator, UserQuotaPlan.studio], id: \.self) { plan in
                        Button(titleForPlan(plan)) {
                            draftQuotaPlan = plan
                        }
                    }
                } label: {
                    HStack {
                        Text(titleForPlan(draftQuotaPlan))
                        Spacer()
                        Image(systemName: "chevron.up.chevron.down")
                            .font(.caption.weight(.bold))
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 14)
                    .background(AppColors.cardBackground(for: colorScheme))
                    .clipShape(RoundedRectangle(cornerRadius: SkydownLayout.denseRadius, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: SkydownLayout.denseRadius, style: .continuous)
                            .stroke(AppColors.accent(for: colorScheme).opacity(0.14), lineWidth: 1)
                    )
                }
                .buttonStyle(.plain)
                .skydownTactileAction()

                Text(summaryForPlan(draftQuotaPlan))
                    .font(.footnote)
                    .foregroundColor(AppColors.secondaryText(for: colorScheme))

                if draftRole == .admin {
                    Text(AppLocalized.text("settings.user.admin_ai_quota_alignment", fallback: "Admin AI remains aligned to Creator and Studio quotas."))
                        .font(.footnote)
                        .foregroundColor(AppColors.secondaryText(for: colorScheme))
                }
            }
        }
    }
}
