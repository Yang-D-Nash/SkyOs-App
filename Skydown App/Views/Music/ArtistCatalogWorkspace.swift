import SwiftUI

/// Retains each pane's presentation state without keeping an invisible renderer or hit area alive.
struct ArtistCatalogWorkspace<Songs: View, Videos: View>: View {
    let contextID: String
    let colorScheme: ColorScheme
    let songs: (Binding<ArtistCatalogWorkspaceState>) -> Songs
    let videos: (Binding<ArtistVideoCatalogPresentation>) -> Videos
    @State private var workspace: ArtistCatalogWorkspaceState
    @Binding var videoPresentation: ArtistVideoCatalogPresentation
    @State private var availableWidth: CGFloat = 320
    @Environment(\.dynamicTypeSize) private var typeSize

    init(contextID: String, colorScheme: ColorScheme, videoPresentation: Binding<ArtistVideoCatalogPresentation>,
         @ViewBuilder songs: @escaping (Binding<ArtistCatalogWorkspaceState>) -> Songs,
         @ViewBuilder videos: @escaping (Binding<ArtistVideoCatalogPresentation>) -> Videos) {
        self.contextID = contextID
        self.colorScheme = colorScheme
        self._videoPresentation = videoPresentation
        self.songs = songs
        self.videos = videos
        _workspace = State(initialValue: .init(contextID: contextID))
    }

    var body: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingSection) {
            SkydownScreenHeading(title: AppLocalized.text("artist.workspace.title", fallback: "Songs & Videos"),
                colorScheme: colorScheme,
                subtitle: AppLocalized.text(workspace.pane == .songs ? "artist.workspace.songs_hint" : "artist.workspace.videos_hint",
                    fallback: workspace.pane == .songs ? "Previews, originals and related videos."
                        : "Choose films. Search and filters stay saved."))
            if typeSize >= .xxLarge || availableWidth < 320 {
                VStack(spacing: SkydownLayout.stackSpacingCompact) {
                    paneChoice(.songs)
                    paneChoice(.videos)
                }
            } else {
                panePicker.pickerStyle(.segmented)
            }
            // Only the selected feature surface mounts; filters/windows are retained above it.
            if workspace.pane == .songs { songs($workspace) }
            else { videos($videoPresentation) }
        }
        .accessibilityIdentifier("artist.catalog.workspace")
        .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { availableWidth = $0 }
        .onChange(of: contextID) { _, next in
            workspace.enter(contextID: next)
            videoPresentation = .init()
        }
    }

    private var panePicker: some View {
        Picker(AppLocalized.text("artist.workspace.title", fallback: "Songs & Videos"),
            selection: Binding(get: { workspace.pane }, set: { workspace.select($0) })) {
            Text(AppLocalized.text("artist.workspace.songs", fallback: "Songs")).tag(ArtistCatalogPane.songs)
            Text(AppLocalized.text("artist.workspace.videos", fallback: "Videos")).tag(ArtistCatalogPane.videos)
        }
        .frame(minHeight: SkydownLayout.minimumTouchTarget, alignment: .leading)
        .accessibilityIdentifier("artist.catalog.pane")
    }

    private func paneChoice(_ pane: ArtistCatalogPane) -> some View {
        let selected = workspace.pane == pane
        return Button { workspace.select(pane) } label: {
            HStack(spacing: SkydownLayout.stackSpacingCompact) {
                Text(AppLocalized.text(pane == .songs ? "artist.workspace.songs" : "artist.workspace.videos",
                    fallback: pane == .songs ? "Songs" : "Videos"))
                    .font(AppTypography.buttonLabel).fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
                Image(systemName: selected ? "checkmark.circle.fill" : "circle")
                    .contentTransition(.symbolEffect(.replace))
                    .animation(SkydownMotion.microInteraction, value: selected)
                    .accessibilityHidden(true)
            }
            .foregroundStyle(AppColors.text(for: colorScheme))
            .padding(.horizontal, SkydownLayout.cardPadding)
            .frame(maxWidth: .infinity, minHeight: 48, alignment: .leading)
            .skydownPanelSurface(colorScheme: colorScheme, cornerRadius: 12, appearance: .quiet)
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(
                AppColors.accent(for: colorScheme).opacity(selected ? 0.7 : 0.12), lineWidth: selected ? 2 : 1))
            .contentShape(RoundedRectangle(cornerRadius: 12))
        }
        .buttonStyle(SkydownTactileButtonStyle())
        .accessibilityAddTraits(selected ? .isSelected : [])
        .accessibilityIdentifier("artist.catalog.pane.\(pane.rawValue)")
    }
}
