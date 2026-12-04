import SwiftUI

enum SettingsCommerceArea: String, CaseIterable, Identifiable {
    case shipping = "Kundenversand"
    case invoice = "Rechnung & Steuer"
    case protection = "Kosten & Margenschutz"
    var id: String { rawValue }
}

struct SettingsCommerceAreaPicker: View {
    @Binding var selection: SettingsCommerceArea
    var body: some View {
        Picker("Shop-Konfiguration", selection: $selection) {
            ForEach(SettingsCommerceArea.allCases) { Text($0.rawValue).tag($0) }
        }
        .pickerStyle(.menu)
        .frame(maxWidth: .infinity, minHeight: SkydownLayout.minimumTouchTarget, alignment: .leading)
        .padding(.horizontal)
        .background(.regularMaterial)
    }
}

enum SettingsAdminWorkspaceSection: String, CaseIterable, Identifiable, Equatable {
    case payments = "Zahlungen"
    case users = "User"
    case artists = "Artists"
    case headers = "Header"
    case commerce = "Versand"
    case visuals = "Visuals"
    case automation = "Automation"
    case aiPrompts = "KI Prompts"
    case membershipOps = "Membership Ops"

    var id: String { rawValue }

    var accessibilityKey: String {
        switch self {
        case .payments:
            return "payments"
        case .users:
            return "users"
        case .artists:
            return "artists"
        case .headers:
            return "headers"
        case .commerce:
            return "commerce"
        case .visuals:
            return "visuals"
        case .automation:
            return "automation"
        case .aiPrompts:
            return "aiPrompts"
        case .membershipOps:
            return "membershipOps"
        }
    }

    var iconName: String {
        switch self {
        case .payments:
            return "creditcard.fill"
        case .users:
            return "person.2.fill"
        case .artists:
            return "music.mic.circle.fill"
        case .headers:
            return "photo.on.rectangle.angled"
        case .commerce:
            return "shippingbox.fill"
        case .visuals:
            return "photo.stack.fill"
        case .automation:
            return "bolt.fill"
        case .aiPrompts:
            return "sparkles"
        case .membershipOps:
            return "chart.xyaxis.line"
        }
    }

    /// Human-facing copy is independent of the stable routing and saved raw values.
    var displayTitle: String {
        let fallback: String
        switch self {
        case .payments: fallback = "Payments"
        case .users: fallback = "Accounts & access"
        case .artists: fallback = "Artist pages"
        case .headers: fallback = "Cover images"
        case .commerce: fallback = "Shipping & invoices"
        case .visuals: fallback = "Image references"
        case .automation: fallback = "Connections"
        case .aiPrompts: fallback = "AI instructions"
        case .membershipOps: fallback = "Plans & metrics"
        }
        return AppLocalized.text("settings.admin.workspace.\(accessibilityKey).title", fallback: fallback)
    }

    var subtitle: String {
        let fallback: String
        switch self {
        case .payments: fallback = "Connect payment services and choose what customers see at checkout."
        case .users: fallback = "Manage roles, AI access and usage limits for each account."
        case .artists: fallback = "Edit artist pages and choose who can maintain each page."
        case .headers: fallback = "Choose opening images and copy for Home, Music, Shop and Video."
        case .commerce: fallback = "Maintain customer shipping, VAT and invoice details."
        case .visuals: fallback = "Maintain reference-image links and guidance for image requests."
        case .automation: fallback = "Connect the app to your Activepieces or n8n workflow."
        case .aiPrompts: fallback = "Maintain the instructions used by the AI chat, image tools and agent."
        case .membershipOps: fallback = "Review plan performance, trends and experiments; missing data stays unknown."
        }
        return AppLocalized.text("settings.admin.workspace.\(accessibilityKey).subtitle", fallback: fallback)
    }
}

struct SettingsAdminWorkspaceChip: View {
    let section: SettingsAdminWorkspaceSection
    let isSelected: Bool
    let colorScheme: ColorScheme
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: SkydownLayout.stackSpacingMicro) {
                Image(systemName: section.iconName)
                    .font(.caption.weight(.bold))
                Text(section.displayTitle)
                    .font(.inter(.subheadline).weight(.semibold))
            }
            .foregroundColor(isSelected ? .white : AppColors.text(for: colorScheme))
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .frame(minHeight: SkydownLayout.minimumTouchTarget)
            .background(
                Capsule()
                    .fill(
                        isSelected
                        ? AppColors.accent(for: colorScheme)
                        : AppColors.secondaryBackground(for: colorScheme)
                    )
            )
            .overlay(
                Capsule()
                    .stroke(
                        AppColors.accent(for: colorScheme).opacity(isSelected ? 1 : 0.14),
                        lineWidth: 1
                    )
            )
        }
        .buttonStyle(.plain)
        .skydownTactileAction()
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

struct SettingsAdminWorkspaceListRow: View {
    let section: SettingsAdminWorkspaceSection
    let colorScheme: ColorScheme
    let detailText: String
    let accessibilityIdentifier: String
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: SkydownLayout.stackSpacingCompact) {
                ZStack {
                    RoundedRectangle(cornerRadius: SkydownLayout.denseRadius, style: .continuous)
                        .fill(AppColors.accent(for: colorScheme).opacity(0.12))
                        .frame(width: 44, height: 44)

                    Image(systemName: section.iconName)
                        .font(.subheadline.weight(.bold))
                        .foregroundColor(AppColors.accent(for: colorScheme))
                }

                VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingNano) {
                    Text(section.displayTitle)
                        .font(.inter(.headline))
                        .foregroundColor(AppColors.text(for: colorScheme))

                    Text(section.subtitle)
                        .font(.inter(.footnote))
                        .foregroundColor(AppColors.secondaryText(for: colorScheme))
                        .multilineTextAlignment(.leading)
                }

                Spacer(minLength: 0)

                VStack(alignment: .trailing, spacing: SkydownLayout.stackSpacingDense) {
                    Text(detailText)
                        .font(.inter(.caption).weight(.semibold))
                        .foregroundColor(AppColors.accentMystic(for: colorScheme))
                        .multilineTextAlignment(.trailing)

                    Image(systemName: "chevron.right")
                        .font(.caption.weight(.bold))
                        .foregroundColor(AppColors.secondaryText(for: colorScheme))
                }
            }
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(AppColors.secondaryBackground(for: colorScheme))
            .overlay(
                RoundedRectangle(cornerRadius: SkydownLayout.cardCornerRadius, style: .continuous)
                    .stroke(AppColors.hairline(for: colorScheme), lineWidth: 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: SkydownLayout.cardCornerRadius, style: .continuous))
        }
        .accessibilityIdentifier(accessibilityIdentifier)
        .buttonStyle(.plain)
        .skydownTactileAction()
    }
}

struct SettingsAdminWorkspaceSidebarButton: View {
    let section: SettingsAdminWorkspaceSection
    let isSelected: Bool
    let colorScheme: ColorScheme
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: SkydownLayout.stackSpacingPill) {
                Image(systemName: section.iconName)
                    .font(.subheadline.weight(.bold))
                    .frame(width: 20)

                Text(section.displayTitle)
                    .font(.inter(.subheadline).weight(.semibold))
                    .multilineTextAlignment(.leading)

                Spacer(minLength: 0)
            }
            .foregroundColor(isSelected ? .white : AppColors.text(for: colorScheme))
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
            .frame(minHeight: SkydownLayout.minimumTouchTarget)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: SkydownLayout.messageBubbleRadius, style: .continuous)
                    .fill(
                        isSelected
                        ? AppColors.accent(for: colorScheme)
                        : AppColors.secondaryBackground(for: colorScheme)
                    )
            )
            .overlay(
                RoundedRectangle(cornerRadius: SkydownLayout.messageBubbleRadius, style: .continuous)
                    .stroke(
                        AppColors.accent(for: colorScheme).opacity(isSelected ? 1 : 0.14),
                        lineWidth: 1
                    )
            )
        }
        .buttonStyle(.plain)
        .skydownTactileAction()
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

struct SettingsAdminWorkspaceSummaryCard: View {
    let section: SettingsAdminWorkspaceSection
    let colorScheme: ColorScheme

    var body: some View {
        HStack(alignment: .top, spacing: SkydownLayout.stackSpacingCompact) {
            ZStack {
                Circle()
                    .fill(AppColors.accent(for: colorScheme).opacity(0.12))
                    .frame(width: 34, height: 34)

                Image(systemName: section.iconName)
                    .font(.subheadline.weight(.bold))
                    .foregroundColor(AppColors.accent(for: colorScheme))
            }

            VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingDense) {
                Text(section.displayTitle)
                    .font(.inter(.headline))
                    .foregroundColor(AppColors.text(for: colorScheme))

                Text(section.subtitle)
                    .font(.inter(.footnote))
                    .foregroundColor(AppColors.secondaryText(for: colorScheme))
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AppColors.secondaryBackground(for: colorScheme))
        .clipShape(RoundedRectangle(cornerRadius: SkydownLayout.messageBubbleRadius, style: .continuous))
    }
}
