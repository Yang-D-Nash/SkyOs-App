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
    @State private var availableWidth: CGFloat = 320

    var body: some View {
        let compact = availableWidth >= 320 && typeSize <= .xLarge
        let layout = !compact
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 8))
            : AnyLayout(HStackLayout(alignment: .top, spacing: 12))
        layout {
            if !hidesThirdPartyMediaSurfaces {
                HomeDestinationButton(title: AppLocalized.text("home.composition.film", fallback: "Film"),
                    detail: AppLocalized.text("home.destination.film.detail", fallback: "Videos & projects"),
                    icon: "play.rectangle", id: "video", colorScheme: colorScheme, compact: compact, action: onOpenVideo)
            }
            HomeDestinationButton(title: AppLocalized.text("home.composition.pieces", fallback: "Pieces"),
                detail: AppLocalized.text("home.destination.shop.detail", fallback: "Collections & pieces"),
                icon: "tshirt", id: "shop", colorScheme: colorScheme, compact: compact, action: onOpenShop)
            if !hidesThirdPartyMediaSurfaces, let onOpenStudio {
                HomeDestinationButton(title: AppLocalized.text("home.composition.studio", fallback: "Studio"),
                    detail: AppLocalized.text("home.destination.studio.detail", fallback: "Recording, mix & master"),
                    icon: "waveform", id: "studio", colorScheme: colorScheme, compact: compact, action: onOpenStudio)
            }
        }
        .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { availableWidth = $0 }
        .accessibilityIdentifier("home.destinations")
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
