import SwiftUI

/// Phase 1: Owner-facing overview + Daily Briefing entry (metrics are placeholders until backend wiring).
struct OwnerHubView: View {
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var showsMetrics = false
    let onOpenAgentWithPrompt: ((String) -> Void)?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: SkydownLayout.sectionSpacing) {
                SkydownWorldSectionHeader(colorScheme: colorScheme, section: "22KYDWN / CONTROL",
                    title: AppLocalized.text("owner.hub.title", fallback: "Owner hub"),
                    message: AppLocalized.text("owner.hub.subtitle", fallback: "Health, growth, quality, and release at a glance."),
                    world: .administration, role: .workspace) {
                    Label(AppLocalized.text("settings.owner_hub.opening_doesn_t_change", fallback: "Öffnen ist noch keine Systemänderung"), systemImage: "lock.shield")
                        .font(.inter(.caption))
                        .foregroundStyle(AppColors.secondaryText(for: colorScheme))
                        .fixedSize(horizontal: false, vertical: true)
                }

                VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingPill) {
                    Text(AppLocalized.text("owner.hub.briefing.title", fallback: "Daily briefing"))
                        .font(.inter(.headline))
                        .foregroundColor(AppColors.text(for: colorScheme))
                        .accessibilityIdentifier("owner.hub.briefing.title")
                    Text(AppLocalized.text("owner.hub.briefing.body", fallback: "Opens AI → Agent with a structured briefing in the draft. Tap compose to send, refine the reply, then capture follow-ups in Tasks or Notes from the productivity dock—or reminders from Home."))
                        .font(.inter(.footnote))
                        .foregroundColor(AppColors.secondaryText(for: colorScheme))
                    Label(AppLocalized.text("settings.owner_hub.only_opens_a_draft", fallback: "Öffnet nur einen Entwurf. Erst dein Senden startet die Anfrage und kann Kontingent verbrauchen."), systemImage: "square.and.pencil")
                        .font(.inter(.footnote)).foregroundStyle(.secondary)
                    if onOpenAgentWithPrompt == nil {
                        Text(AppLocalized.text("settings.owner_hub.the_agent_entry_is", fallback: "Der Agent-Einstieg ist für diesen Zugang gerade nicht verfügbar. Die Übersicht ändert keine Freigaben."))
                            .font(.inter(.footnote)).foregroundStyle(AppColors.secondaryText(for: colorScheme))
                    }
                    Divider()
                    SkydownBrandActionButton(
                        title: AppLocalized.text("owner.hub.briefing.cta", fallback: "Start briefing in Agent"),
                        systemImage: "arrow.right.circle.fill",
                        accent: AppColors.accentMystic(for: colorScheme),
                        colorScheme: colorScheme,
                        isEnabled: onOpenAgentWithPrompt != nil,
                        font: .inter(.subheadline).weight(.semibold),
                        cornerRadius: SkydownLayout.denseRadius,
                        verticalPadding: 11,
                        action: {
                            onOpenAgentWithPrompt?(Self.dailyBriefingPrompt)
                        }
                    )
                    .accessibilityIdentifier("owner.hub.briefing.cta")
                }
                .padding(14)
                .skydownPanelSurface(colorScheme: colorScheme, accent: AppColors.accentMystic(for: colorScheme), shadowRadius: 8, shadowYOffset: 4)

                metricsDisclosure

                VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingMicro) {
                    Divider().padding(.bottom, SkydownLayout.stackSpacingMicro)
                    Text(AppLocalized.text("owner.hub.roadmap.title", fallback: "Next on the roadmap"))
                        .font(.inter(.subheadline).weight(.semibold))
                        .foregroundColor(AppColors.text(for: colorScheme))
                    Text(AppLocalized.text("settings.owner_hub.planned_not_active_yet", fallback: "Geplant · noch nicht aktiv")).font(.inter(.caption)).foregroundStyle(.secondary)
                    Label(
                        AppLocalized.text("owner.hub.roadmap.action_queue", fallback: "Action queue — apply agent suggestions to tasks & notes"),
                        systemImage: "checklist"
                    )
                    .font(.inter(.caption))
                    .foregroundColor(AppColors.secondaryText(for: colorScheme))
                    Label(
                        AppLocalized.text("owner.hub.roadmap.weekly_pdf", fallback: "Weekly PDF / share summary for investors & team"),
                        systemImage: "doc.richtext"
                    )
                    .font(.inter(.caption))
                    .foregroundColor(AppColors.secondaryText(for: colorScheme))
                }
                .padding(.horizontal, 2)
            }
            .padding(.horizontal, SkydownLayout.screenHorizontalPadding)
            .padding(.vertical, 12)
        }
        .accessibilityIdentifier("owner.hub.root")
        .background(
            SkydownScreenBackground(colorScheme: colorScheme, world: .administration)
        )
        .navigationTitle(AppLocalized.text("owner.hub.nav_title", fallback: "Owner"))
        .navigationBarTitleDisplayMode(.inline)
        .skydownNavigationChrome(colorScheme: colorScheme)
    }

    private var metricsDisclosure: some View {
        DisclosureGroup(isExpanded: $showsMetrics.animation(reduceMotion ? nil : SkydownMotion.statusTransition)) {
            SkydownStatePanel(title: "Kennzahlen noch nicht angebunden",
                message: "Die vier Bereiche sind Orientierungspunkte, keine Live-Messwerte. Ein Strich bedeutet unbekannt, nicht null.",
                colorScheme: colorScheme, systemImage: "chart.bar", tone: .warning)
            LazyVGrid(columns: dynamicTypeSize.isAccessibilitySize ? [GridItem(.flexible())] : [
                GridItem(.flexible(), spacing: SkydownLayout.stackSpacingPill), GridItem(.flexible())
            ], spacing: SkydownLayout.stackSpacingPill) {
                OwnerHubMetricCard(colorScheme: colorScheme, titleKey: "owner.hub.card.health.title", titleFallback: "Health",
                    subtitleKey: "owner.hub.card.health.subtitle", subtitleFallback: "Stability & sync", accent: AppColors.accent(for: colorScheme))
                OwnerHubMetricCard(colorScheme: colorScheme, titleKey: "owner.hub.card.growth.title", titleFallback: "Growth",
                    subtitleKey: "owner.hub.card.growth.subtitle", subtitleFallback: "Reach & conversion", accent: AppColors.spotify(for: colorScheme))
                OwnerHubMetricCard(colorScheme: colorScheme, titleKey: "owner.hub.card.quality.title", titleFallback: "Quality",
                    subtitleKey: "owner.hub.card.quality.subtitle", subtitleFallback: "Support & content", accent: AppColors.accentHighlight(for: colorScheme))
                OwnerHubMetricCard(colorScheme: colorScheme, titleKey: "owner.hub.card.release.title", titleFallback: "Release",
                    subtitleKey: "owner.hub.card.release.subtitle", subtitleFallback: "Ship cadence", accent: AppColors.accentMystic(for: colorScheme))
            }
        } label: {
            Label(AppLocalized.text("settings.owner_hub.metrics_not_connected_yet", fallback: "Kennzahlen · noch nicht angebunden"), systemImage: "chart.bar")
                .font(.inter(.subheadline).weight(.semibold)).frame(minHeight: 44)
        }
        .padding(14).background(AppColors.cardBackground(for: colorScheme), in: RoundedRectangle(cornerRadius: SkydownLayout.elevatedPanelRadius))
    }

    /// Daily Briefing Agent prompt. Keep verbatim in sync with `OwnerHubPrompts.dailyBriefing` in shared Kotlin.
    static var dailyBriefingPrompt: String {
        """
        You are Skydown Daily Briefing for the product owner.

        Produce:
        1) Executive summary — max 5 bullets (plain language).
        2) Risks — max 3 bullets with severity (low/med/high).
        3) Recommended actions — numbered list; each item must start with VERB and be executable today.
        4) Suggested metrics to track next week for Health / Growth / Quality / Release (one line each).

        Constraints:
        - If data is missing, say what you need and propose the smallest next instrumentation step.
        - Do not claim real user metrics unless provided in this chat; label assumptions clearly.
        """
    }
}

private struct OwnerHubMetricCard: View {
    let colorScheme: ColorScheme
    let titleKey: String
    let titleFallback: String
    let subtitleKey: String
    let subtitleFallback: String
    let accent: Color

    var body: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingMicro) {
            Text(AppLocalized.text(titleKey, fallback: titleFallback))
                .font(.inter(.caption).weight(.bold))
                .foregroundColor(accent)
            Text(AppLocalized.text(subtitleKey, fallback: subtitleFallback))
                .font(.inter(.caption2))
                .foregroundColor(AppColors.secondaryText(for: colorScheme))
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
            Text(AppLocalized.text("owner.hub.metric.placeholder", fallback: "—"))
                .font(.inter(.title).weight(.bold))
                .foregroundColor(AppColors.text(for: colorScheme))
            Text(AppLocalized.text("settings.owner_hub.no_measurement_yet", fallback: "Noch kein Messwert")).font(.inter(.caption)).foregroundStyle(.secondary)
        }
        .padding(12)
        .frame(maxWidth: .infinity, minHeight: 120, alignment: .topLeading)
        .skydownPanelSurface(colorScheme: colorScheme, accent: accent, cornerRadius: SkydownLayout.messageBubbleRadius, shadowRadius: 7, shadowYOffset: 3)
    }
}
