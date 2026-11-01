import SwiftUI

/// Presentation only. Feature state, authorization and media IO stay with their owners.
struct HomeCompositionState {
    var showsVideo = false
    var workspaceExpanded = false
    var worldExpanded = false
    var artistLinksExpanded = false
}

struct HomeDestinationAccess: View {
    let colorScheme: ColorScheme
    let hidesThirdPartyMediaSurfaces: Bool
    let onOpenVideo: () -> Void
    let onOpenShop: () -> Void
    let onOpenStudio: (() -> Void)?
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let layout = typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 8))
            : AnyLayout(HStackLayout(spacing: 12))
        layout {
            if !hidesThirdPartyMediaSurfaces {
                destination("home.composition.film", fallback: "Film", icon: "play.rectangle", id: "video", action: onOpenVideo)
            }
            destination("home.composition.pieces", fallback: "Pieces", icon: "tshirt", id: "shop", action: onOpenShop)
            if !hidesThirdPartyMediaSurfaces, let onOpenStudio {
                destination("home.composition.studio", fallback: "Studio", icon: "waveform", id: "studio", action: onOpenStudio)
            }
        }
        .accessibilityIdentifier("home.destinations")
    }

    private func destination(_ key: String, fallback: String, icon: String, id: String,
                             action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 10) {
                Image(systemName: icon).font(.system(size: 19, weight: .medium))
                    .foregroundStyle(AppColors.accent(for: colorScheme))
                    .accessibilityHidden(true)
                Text(AppLocalized.text(key, fallback: fallback)).font(AppTypography.buttonLabel)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .foregroundStyle(AppColors.text(for: colorScheme))
            .frame(maxWidth: .infinity, minHeight: 56, alignment: .leading)
            .padding(.vertical, 10)
            .contentShape(Rectangle())
            .overlay(alignment: .bottom) {
                Rectangle().fill(AppColors.secondaryText(for: colorScheme).opacity(0.18)).frame(height: 1)
            }
        }
        .buttonStyle(SkydownTactileButtonStyle())
        .accessibilityIdentifier("home.destination.\(id)")
    }
}

struct HomeWorkspaceDisclosure<Content: View>: View {
    let colorScheme: ColorScheme
    @Binding var isExpanded: Bool
    let requiresAttention: Bool
    @ViewBuilder let content: Content

    var body: some View {
        if requiresAttention {
            SkydownSectionCard(title: AppLocalized.text("home.composition.workspace", fallback: "Dein Bereich"), colorScheme: colorScheme) {
                content
            }
            .accessibilityIdentifier("home.workspace.expand")
        } else {
            SkydownDisclosureSection(
                title: AppLocalized.text("home.composition.workspace", fallback: "Dein Bereich"),
                systemImage: "square.grid.2x2", colorScheme: colorScheme,
                isExpanded: $isExpanded,
                summary: AppLocalized.text("home.composition.workspace_summary", fallback: "Erinnerungen, Aufgaben und Notizen")
            ) { content }
            .accessibilityIdentifier("home.workspace.expand")
        }
    }
}

struct HomeWorldDisclosure: View {
    let colorScheme: ColorScheme
    @Binding var isExpanded: Bool
    @Binding var artistLinksExpanded: Bool
    let onOpenMerch: () -> Void
    let onOpenStudio: (() -> Void)?
    let onOpenArtist: (String) -> Void

    var body: some View {
        SkydownDisclosureSection(
            title: AppLocalized.text("home.composition.world_projects", fallback: "Welt & Projekte"),
            systemImage: "sparkle", colorScheme: colorScheme, isExpanded: $isExpanded,
            summary: AppLocalized.text("home.composition.world_summary", fallback: "Leistungen, Projekte und Künstlerlinks")
        ) {
            HomeServicesOverview(colorScheme: colorScheme, onOpenMerch: onOpenMerch, onOpenStudio: onOpenStudio)
            HomeHorizonStatement(colorScheme: colorScheme)
            DisclosureGroup(AppLocalized.text("home.artist_links.title", fallback: "Artist links"), isExpanded: $artistLinksExpanded) {
                HomeArtistSocialLinksRow(colorScheme: colorScheme, onOpenArtistPage: onOpenArtist)
            }
            .tint(AppColors.accent(for: colorScheme))
            .accessibilityIdentifier("home.artist_links.expand")
        }
        .accessibilityIdentifier("home.world.expand")
    }
}
