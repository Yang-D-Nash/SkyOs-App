import SwiftUI
import UIKit

struct FounderBriefingResultSheet: View {
    let colorScheme: ColorScheme
    let presentation: FounderBriefingPresentation
    let onCopy: () -> Void
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @State private var pendingExport: BriefingExport?
    @State private var showsPrivacyConfirmation = false
    @State private var showsShareSheet = false
    @State private var hasCopied = false

    private enum BriefingExport { case copy, share, whatsApp }

    private func requestExport(_ action: BriefingExport) {
        guard presentation.isShareable else { return }
        pendingExport = action
        if presentation.mode == .privateBriefing {
            showsPrivacyConfirmation = true
        } else {
            performExport()
        }
    }

    private func performExport() {
        let action = pendingExport
        pendingExport = nil
        switch action {
        case .copy:
            onCopy()
            hasCopied = true
            SkydownHaptics.notification(.success)
        case .share: showsShareSheet = true
        case .whatsApp:
            var components = URLComponents()
            components.scheme = "whatsapp"
            components.host = "send"
            components.queryItems = [URLQueryItem(name: "text", value: presentation.shareText)]
            guard let url = components.url,
                  url.absoluteString.utf8.count < 7000,
                  UIApplication.shared.canOpenURL(url) else {
                showsShareSheet = true
                return
            }
            UIApplication.shared.open(url) { opened in
                if !opened { showsShareSheet = true }
            }
        case nil: break
        }
    }

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingCompact) {
                Text(presentation.title)
                    .font(.inter(.headline).weight(.semibold))
                    .foregroundColor(AppColors.text(for: colorScheme))
                Text(
                    presentation.mode == .privateBriefing ?
                    AppLocalized.text("home.owner.founder.caption_private", fallback: "Confidential — your daily signal") :
                    AppLocalized.text("home.owner.founder.caption_group", fallback: "Ready to share with your team")
                )
                .font(.inter(.caption))
                .foregroundColor(AppColors.secondaryText(for: colorScheme))
                if let meta = presentation.metaLine, !meta.isEmpty {
                    Text(meta)
                        .font(.inter(.caption2))
                        .foregroundColor(AppColors.secondaryText(for: colorScheme).opacity(0.9))
                }
                Text(AppLocalized.text("home.owner.founder.snapshot_notice",
                    fallback: "Snapshot, not a live report. Source data may be older; changes after creation are not included."))
                    .font(.inter(.caption))
                    .foregroundColor(AppColors.secondaryText(for: colorScheme))

                ScrollView {
                    FounderBriefingReadableBody(
                        raw: presentation.body,
                        colorScheme: colorScheme
                    )
                    .textSelection(.enabled)
                    .padding(14)
                    .background(AppColors.cardBackground(for: colorScheme))
                    .clipShape(RoundedRectangle(cornerRadius: SkydownLayout.compactRadius, style: .continuous))
                }

                let exportLayout = dynamicTypeSize.isAccessibilitySize
                    ? AnyLayout(VStackLayout(spacing: 12))
                    : AnyLayout(HStackLayout(spacing: 8))
                exportLayout {
                    SkydownBrandActionButton(
                        title: "WhatsApp",
                        accent: AppColors.accent(for: colorScheme),
                        colorScheme: colorScheme,
                        font: .inter(.caption).weight(.semibold),
                        cornerRadius: SkydownLayout.compactRadius,
                        verticalPadding: 8,
                        action: { requestExport(.whatsApp) }
                    )
                    .frame(maxWidth: .infinity)
                    SkydownBrandActionButton(
                        title: hasCopied
                            ? AppLocalized.text("home.owner.founder.copied", fallback: "Copied")
                            : AppLocalized.text("common.copy", fallback: "Copy"),
                        accent: AppColors.accent(for: colorScheme),
                        colorScheme: colorScheme,
                        role: .muted,
                        font: .inter(.caption).weight(.semibold),
                        cornerRadius: SkydownLayout.compactRadius,
                        verticalPadding: 8,
                        action: { requestExport(.copy) }
                    )
                    .frame(maxWidth: .infinity)
                    SkydownBrandActionButton(
                        title: AppLocalized.text("home.owner.founder.share", fallback: "Share"),
                        accent: AppColors.accent(for: colorScheme),
                        colorScheme: colorScheme,
                        role: .muted,
                        font: .inter(.caption).weight(.semibold),
                        cornerRadius: SkydownLayout.compactRadius,
                        verticalPadding: 8,
                        action: { requestExport(.share) }
                    )
                    .frame(maxWidth: .infinity)
                }
                .disabled(!presentation.isShareable)
            }
            .padding()
            .sheet(isPresented: $showsShareSheet) {
                AIShareSheet(activityItems: [presentation.shareText])
            }
            .confirmationDialog(
                AppLocalized.text("home.owner.founder.export_private", fallback: "Export confidential briefing?"),
                isPresented: $showsPrivacyConfirmation,
                titleVisibility: .visible
            ) {
                Button(AppLocalized.text("home.owner.founder.export_confirm", fallback: "Export deliberately")) { performExport() }
                Button(AppLocalized.text("common.cancel", fallback: "Cancel"), role: .cancel) { pendingExport = nil }
            } message: {
                Text(AppLocalized.text("home.owner.founder.export_warning", fallback: "This text may contain private business information. Check it and its recipients before sharing."))
            }
            .navigationTitle(AppLocalized.text("home.owner.founder.sheet_nav", fallback: "Intelligence"))
            .navigationBarTitleDisplayMode(.inline)
            .skydownNavigationChrome(colorScheme: colorScheme)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    SkydownToolbarActionButton(
                        title: AppLocalized.text("common.close", fallback: "Close"),
                        systemImage: "xmark",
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
        }
    }
}

enum FounderBriefingReadableLineKind {
    case title
    case heading
    case bullet
    case numbered
    case divider
    case body
    case spacer
}

struct FounderBriefingReadableLine: Identifiable {
    let id: Int
    let kind: FounderBriefingReadableLineKind
    let text: String
}

struct FounderBriefingReadableBody: View {
    let raw: String
    let colorScheme: ColorScheme

    private var lines: [FounderBriefingReadableLine] {
        raw.components(separatedBy: .newlines).enumerated().map { index, line in
            let trimmed = line.trimmingCharacters(in: .whitespacesAndNewlines)
            if trimmed.isEmpty {
                return FounderBriefingReadableLine(id: index, kind: .spacer, text: "")
            }
            if trimmed == "---" {
                return FounderBriefingReadableLine(id: index, kind: .divider, text: "")
            }
            if trimmed.hasPrefix("# ") {
                return FounderBriefingReadableLine(
                    id: index,
                    kind: .title,
                    text: cleanFounderBriefingInline(String(trimmed.dropFirst(2)))
                )
            }
            if let heading = trimmed.range(of: "^#{2,6}\\s+", options: .regularExpression) {
                return FounderBriefingReadableLine(
                    id: index,
                    kind: .heading,
                    text: cleanFounderBriefingInline(String(trimmed[heading.upperBound...]))
                )
            }
            if trimmed.hasPrefix("- ") || trimmed.hasPrefix("* ") || trimmed.hasPrefix("• ") {
                return FounderBriefingReadableLine(
                    id: index,
                    kind: .bullet,
                    text: cleanFounderBriefingInline(String(trimmed.dropFirst(2)))
                )
            }
            if trimmed.range(of: #"^\d+\.\s+.+"#, options: .regularExpression) != nil {
                return FounderBriefingReadableLine(
                    id: index,
                    kind: .numbered,
                    text: cleanFounderBriefingInline(trimmed)
                )
            }
            return FounderBriefingReadableLine(
                id: index,
                kind: .body,
                text: cleanFounderBriefingInline(trimmed)
            )
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            ForEach(lines) { line in
                switch line.kind {
                case .title:
                    Text(line.text)
                        .font(AppTypography.sectionTitle).skydownLineHeight(.display)
                        .accessibilityAddTraits(.isHeader)
                        .foregroundColor(AppColors.text(for: colorScheme))
                        .frame(maxWidth: .infinity, alignment: .leading)
                case .heading:
                    Text(line.text)
                        .font(.inter(.headline).weight(.semibold))
                        .accessibilityAddTraits(.isHeader)
                        .foregroundColor(AppColors.accent(for: colorScheme))
                        .padding(.top, 6)
                        .frame(maxWidth: .infinity, alignment: .leading)
                case .bullet:
                    HStack(alignment: .top, spacing: 8) {
                        Text("-")
                            .font(.inter(.footnote).weight(.semibold))
                            .foregroundColor(AppColors.accent(for: colorScheme))
                        Text(line.text)
                            .font(.inter(.body))
                            .foregroundColor(AppColors.text(for: colorScheme).opacity(0.9))
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                case .numbered:
                    Text(line.text)
                        .font(.inter(.body).weight(.semibold))
                        .foregroundColor(AppColors.text(for: colorScheme))
                        .frame(maxWidth: .infinity, alignment: .leading)
                case .divider:
                    Rectangle()
                        .fill(AppColors.secondaryText(for: colorScheme).opacity(0.18))
                        .frame(height: 1)
                        .padding(.vertical, 4)
                case .body:
                    Text(line.text)
                        .font(.inter(.body))
                        .foregroundColor(AppColors.text(for: colorScheme).opacity(0.88))
                        .frame(maxWidth: .infinity, alignment: .leading)
                case .spacer:
                    Spacer(minLength: 2)
                }
            }
        }
        .lineSpacing(4)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
