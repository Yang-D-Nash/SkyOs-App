import SwiftUI

struct StripeBackendSecretsCard: View {
    let colorScheme: ColorScheme
    let status: StripeBackendSecretsStatus
    @Binding var stripeSecretKey: String
    @Binding var stripeWebhookSecret: String
    let onSave: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingCompact) {
            SkydownActionGroup {
                VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingNano) {
                    Text(AppLocalized.text("settings.stripe_backend.title", fallback: "Secure Stripe backend"))
                        .font(AppTypography.cardTitle)
                        .accessibilityAddTraits(.isHeader)
                        .foregroundColor(AppColors.text(for: colorScheme))

                    Text(status.isReady ? "Backend bereit" : "Backend noch unvollstaendig")
                        .font(.subheadline.weight(.semibold))
                        .foregroundColor(
                            status.isReady
                            ? AppColors.accent(for: colorScheme)
                            : AppColors.secondaryText(for: colorScheme)
                        )
                }

                Spacer()

                SettingsBadge(
                    text: status.isReady ? "Backend bereit" : "Setup fehlt",
                    colorScheme: colorScheme
                )
            }

            SkydownActionGroup {
                SettingsBadge(
                    text: status.hasSecretKey ? "Secret Key gesetzt" : "Secret Key fehlt",
                    colorScheme: colorScheme
                )
                SettingsBadge(
                    text: status.hasWebhookSecret ? "Webhook Secret gesetzt" : "Webhook Secret fehlt",
                    colorScheme: colorScheme
                )
            }

            Text(AppLocalized.text("settings.stripe_backend.hint", fallback: "Values are only submitted on save, not stored in Firestore. Live or test keys are supported. Empty keeps previous values."))
                .font(.footnote)
                .foregroundColor(AppColors.secondaryText(for: colorScheme))

            SettingsSecureInputField(
                title: "Stripe Secret Key",
                text: $stripeSecretKey,
                colorScheme: colorScheme,
                placeholder: "sk_live_..., rk_live_..., sk_test_... oder rk_test_..."
            )

            SettingsSecureInputField(
                title: "Stripe Webhook Secret",
                text: $stripeWebhookSecret,
                colorScheme: colorScheme,
                placeholder: "whsec_..."
            )

            SkydownBrandActionButton(
                title: AppLocalized.text("settings.stripe_backend.save_securely", fallback: "Save securely"),
                accent: AppColors.accent(for: colorScheme),
                colorScheme: colorScheme,
                font: .subheadline.weight(.semibold),
                cornerRadius: SkydownLayout.denseRadius,
                verticalPadding: 11,
                action: onSave
            )
            .skydownInteractiveFeedback()
        }
        .padding(SkydownLayout.cardPadding)
        .skydownPanelSurface(colorScheme: colorScheme, appearance: .quiet)
    }
}
