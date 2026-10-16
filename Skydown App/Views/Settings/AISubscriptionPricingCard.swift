import SwiftUI

struct AISubscriptionPricingCard: View {
    let colorScheme: ColorScheme
    @Binding var isEnabled: Bool
    @Binding var creatorPriceID: String
    @Binding var studioPriceID: String
    @Binding var iosCreatorProductID: String
    @Binding var iosStudioProductID: String
    @Binding var iosAppAppleID: String
    @Binding var androidCreatorProductID: String
    @Binding var androidStudioProductID: String
    let onSave: () -> Void

    private var hasStripePricing: Bool {
        !creatorPriceID.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        !studioPriceID.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    private var hasIOSProducts: Bool {
        !iosCreatorProductID.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        !iosStudioProductID.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        !iosAppAppleID.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    private var hasAndroidProducts: Bool {
        !androidCreatorProductID.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        !androidStudioProductID.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var body: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingCompact) {
            SkydownActionGroup {
                VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingNano) {
                    Text(AppLocalized.text("settings.ai_subscriptions.title", fallback: "AI subscriptions"))
                        .font(AppTypography.cardTitle)
                        .accessibilityAddTraits(.isHeader)
                        .foregroundColor(AppColors.text(for: colorScheme))

                    Text(isEnabled ? "Native Vorbereitung aktiv" : "Vorbereitung pausiert")
                        .font(.subheadline.weight(.semibold))
                        .foregroundColor(
                            isEnabled
                                ? AppColors.accent(for: colorScheme)
                                : AppColors.secondaryText(for: colorScheme)
                        )
                }

                Spacer()

                VStack(alignment: .trailing, spacing: SkydownLayout.stackSpacingDense) {
                    SettingsBadge(text: hasStripePricing ? "Stripe ok" : "Stripe fehlt", colorScheme: colorScheme)
                    SettingsBadge(text: hasIOSProducts ? "iOS ok" : "iOS fehlt", colorScheme: colorScheme)
                    if !AppleReviewCompliance.hidesThirdPartyMediaSurfaces {
                        SettingsBadge(text: hasAndroidProducts ? "Secondary ok" : "Secondary offen", colorScheme: colorScheme)
                    }
                }
            }

            Text(AppLocalized.text("settings.ai_subscriptions.detail_hint", fallback: "Native App Store product IDs power iOS memberships for this app."))
                .font(.footnote)
                .foregroundColor(AppColors.secondaryText(for: colorScheme))

            SettingsToggleCard(
                colorScheme: colorScheme,
                title: "KI-Abo live schalten",
                subtitle: "Nur aktivieren, wenn Stripe, StoreKit und die serverseitige Pruefung fertig sind.",
                isOn: $isEnabled
            )

            SettingsFormInputField(
                title: "Creator Price ID",
                text: $creatorPriceID,
                colorScheme: colorScheme,
                placeholder: "price_...", keyboardType: .asciiCapable
            )

            SettingsFormInputField(
                title: "Studio Price ID",
                text: $studioPriceID,
                colorScheme: colorScheme,
                placeholder: "price_...", keyboardType: .asciiCapable
            )

            SettingsFormInputField(
                title: "iOS Creator Product ID",
                text: $iosCreatorProductID,
                colorScheme: colorScheme,
                placeholder: "com.skydown.ai.creator", keyboardType: .asciiCapable
            )

            SettingsFormInputField(
                title: "iOS Studio Product ID",
                text: $iosStudioProductID,
                colorScheme: colorScheme,
                placeholder: "com.skydown.ai.studio", keyboardType: .asciiCapable
            )

            SettingsFormInputField(
                title: "Apple App ID",
                text: $iosAppAppleID,
                colorScheme: colorScheme,
                placeholder: "1234567890", keyboardType: .numberPad
            )

            if !AppleReviewCompliance.hidesThirdPartyMediaSurfaces {
                SettingsFormInputField(
                    title: "Secondary Creator Product ID",
                    text: $androidCreatorProductID,
                    colorScheme: colorScheme,
                    placeholder: "skydown_ai_creator", keyboardType: .asciiCapable
                )

                SettingsFormInputField(
                    title: "Secondary Studio Product ID",
                    text: $androidStudioProductID,
                    colorScheme: colorScheme,
                    placeholder: "skydown_ai_studio", keyboardType: .asciiCapable
                )
            }

            SkydownBrandActionButton(
                title: AppLocalized.text("settings.ai_subscriptions.save", fallback: "Save AI subscription"),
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
