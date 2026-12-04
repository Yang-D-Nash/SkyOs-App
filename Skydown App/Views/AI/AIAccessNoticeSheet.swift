import SwiftUI

/// „KI-Zugang und Hinweise“ – lag als eigene Klappzeile über dem Chat und ist jetzt im Hilfe-Menü (Premium-Audit 04.12.).
/// Inhalt unverändert: Anbieter-Hinweis und Weg zu den KI-Mitgliedschaften.
struct AIAccessNoticeSheet: View {
    let colorScheme: ColorScheme
    let onOpenMemberships: () -> Void
    @Environment(\.dismiss) private var dismiss

    private var disclosure: String {
        AppLocalized.text(
            "ai.legal_disclosure_short",
            fallback: "AI can be wrong. Requests are sent to changing AI providers through the 22kydwn AI gateway (including Google Gemini, NVIDIA, Mistral, Groq, Cloudflare, OpenRouter, Zhipu) only after AI consent. Full policy: Settings -> Privacy / Legal / Help."
        )
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingComfortable) {
                    Text(disclosure)
                        .font(AppTypography.body)
                        .foregroundStyle(AppColors.secondaryText(for: colorScheme))
                        .fixedSize(horizontal: false, vertical: true)
                    SkydownBrandActionButton(
                        title: AppLocalized.text("membership.open_store", fallback: "View AI memberships"),
                        systemImage: "creditcard.fill",
                        accent: AppColors.accentMystic(for: colorScheme),
                        colorScheme: colorScheme,
                        role: .muted,
                        action: onOpenMemberships
                    )
                    .accessibilityIdentifier("ai.membership.open")
                }
                .padding(.horizontal, SkydownLayout.screenHorizontalPadding)
                .padding(.vertical, 20)
            }
            .navigationTitle(AppLocalized.text("ai.hub.access_details", fallback: "KI-Zugang und Hinweise"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    SkydownToolbarAction(
                        title: AppLocalized.text("common.close", fallback: "Close"),
                        systemImage: "xmark",
                        prefersIconOnly: true,
                        action: { dismiss() }
                    )
                }
            }
            .background(SkydownScreenBackground(colorScheme: colorScheme, world: .intelligence).ignoresSafeArea())
        }
        .presentationDetents([.medium, .large])
        .accessibilityIdentifier("ai.hub.access_details")
    }
}
