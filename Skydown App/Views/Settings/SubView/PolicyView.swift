//
//  PolicyView.swift
//  Skydown App
//
//  Created by Yang D. Nash on 29.07.25.
//

import SwiftUI

struct PolicyView: View {
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.dismiss) private var dismiss
    let title: String
    let text: String
    /// Optional line shown under the title, e.g. "Stand: …"
    var lastUpdated: String? = nil
    /// Shown in the footer; optional.
    var supportEmail: String? = nil
    /// Short operational disclaimer — not the legal text itself. Keep distinct styling.
    var showTransparencyNote: Bool = true
    /// Optional public counterpart; the local policy and its revision stay available offline.
    var websiteURL: URL? = nil

    private var parsedParagraphs: [String] {
        text
            .components(separatedBy: "\n\n")
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingSection) {
                    SkydownScreenHeading(title: title, colorScheme: colorScheme)

                    if let lastUpdated, !lastUpdated.isEmpty {
                        Text(
                            String(
                                format: AppLocalized.text("legal.ui.last_updated_format", fallback: "Last updated: %@"),
                                lastUpdated
                            )
                        )
                        .font(.inter(.subheadline).weight(.semibold))
                        .foregroundStyle(AppColors.secondaryText(for: colorScheme))
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }

                    if let websiteURL {
                        Link(destination: websiteURL) {
                            Label(AppLocalized.text("settings.legal.skydown_link_cta", fallback: "SKYDOWN website"),
                                  systemImage: "arrow.up.right")
                                .font(AppTypography.bodyCaption)
                                .frame(minHeight: SkydownLayout.minimumTouchTarget)
                        }
                    }

                    if showTransparencyNote {
                        Text(
                            AppLocalized.text(
                                "legal.ui.transparency_note",
                                fallback: "This information is provided for transparency and is updated on an ongoing basis."
                            )
                        )
                        .font(AppTypography.bodyCaption)
                        .foregroundStyle(AppColors.secondaryText(for: colorScheme))
                        .padding(12)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .skydownPanelSurface(colorScheme: colorScheme, cornerRadius: SkydownLayout.tightRadius, appearance: .quiet)
                        .accessibilityLabel(
                            AppLocalized.text("legal.ui.transparency_a11y", fallback: "Transparency notice before policy text")
                        )
                    }

                    if parsedParagraphs.count > 1 {
                        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingRelaxed) {
                            ForEach(Array(parsedParagraphs.enumerated()), id: \.offset) { _, paragraph in
                                Text(paragraph)
                                    .font(AppTypography.body)
                                    .foregroundStyle(AppColors.text(for: colorScheme))
                                    .lineSpacing(3)
                                    .textSelection(.enabled)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                            }
                        }
                    } else {
                        Text(text)
                            .font(AppTypography.body)
                            .foregroundStyle(AppColors.text(for: colorScheme))
                            .lineSpacing(3)
                            .textSelection(.enabled)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }

                    if let supportEmail, !supportEmail.isEmpty {
                        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingDense) {
                            Text(AppLocalized.text("legal.ui.contact_header", fallback: "Contact"))
                                .font(.inter(.subheadline).weight(.semibold))
                                .foregroundStyle(AppColors.text(for: colorScheme))
                            Text(supportEmail)
                                .font(.inter(.subheadline))
                                .textSelection(.enabled)
                                .foregroundStyle(AppColors.accent(for: colorScheme))
                        }
                        .padding(.top, 4)
                    }
                }
                .padding(SkydownLayout.screenHorizontalPadding)
            }
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .skydownNavigationChrome(colorScheme: colorScheme)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    SkydownToolbarActionButton(
                        title: AppLocalized.text("common.done", fallback: "Done"),
                        accent: AppColors.accent(for: colorScheme),
                        colorScheme: colorScheme,
                        role: .muted,
                        font: .inter(.subheadline).weight(.semibold),
                        cornerRadius: SkydownLayout.denseRadius,
                        verticalPadding: 8,
                        expandToFullWidth: false,
                        action: { dismiss() }
                    )
                }
            }
            .background {
                ZStack {
                    AppColors.primaryBackground(for: colorScheme)
                    SkydownAtmosphereBackdrop(colorScheme: colorScheme, world: .administration, showsBrandMark: false)
                }
                .ignoresSafeArea()
            }
        }
    }
}
