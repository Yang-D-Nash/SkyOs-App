import SwiftUI

struct SettingsArtistPageCard: View {
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    let page: ArtistPage
    let users: [User]
    let colorScheme: ColorScheme
    let canDelete: Bool
    let onSave: (ArtistPage) -> Void
    let onDelete: () -> Void

    @State private var artistNameDraft: String
    @State private var selectedEditorUids: Set<String>

    init(
        page: ArtistPage,
        users: [User],
        colorScheme: ColorScheme,
        canDelete: Bool = false,
        onSave: @escaping (ArtistPage) -> Void,
        onDelete: @escaping () -> Void = {}
    ) {
        self.page = page
        self.users = users
        self.colorScheme = colorScheme
        self.canDelete = canDelete
        self.onSave = onSave
        self.onDelete = onDelete
        _artistNameDraft = State(initialValue: page.artistName)
        let initialEditors = page.brand == .nicma ? Array(page.editorUids.prefix(1)) : page.editorUids
        _selectedEditorUids = State(initialValue: Set(initialEditors))
    }

    var body: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingRelaxed) {
            SkydownActionGroup {
                VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingSubtle) {
                    Text(page.artistName)
                        .font(AppTypography.cardTitle)
                        .accessibilityAddTraits(.isHeader)
                        .foregroundColor(AppColors.text(for: colorScheme))

                    Text(page.hasCustomPresentation ? "Seite hat schon Inhalt." : "Noch als Platzhalter. Nach dem ersten Speichern ist die Artist-Seite live.")
                        .font(.footnote)
                        .foregroundColor(AppColors.secondaryText(for: colorScheme))
                }

                Spacer()

                VStack(alignment: .trailing, spacing: SkydownLayout.stackSpacingDense) {
                    SettingsBadge(text: page.hasCustomPresentation ? "Live" : "Platzhalter", colorScheme: colorScheme)
                    SettingsBadge(
                        text: page.brand == .nicma
                            ? (selectedEditorUids.isEmpty ? "Kein Editor" : "1 Editor")
                            : "\(selectedEditorUids.count) Editoren",
                        colorScheme: colorScheme
                    )
                }
            }

            SkydownPremiumTextInput(
                title: "Artist-Name", text: $artistNameDraft, colorScheme: colorScheme,
                autocapitalization: .words, autocorrectionDisabled: true
            )
                .onChange(of: artistNameDraft) { _, newValue in
                    if newValue.count > 64 {
                        artistNameDraft = String(newValue.prefix(64)).trimmingCharacters(in: .whitespacesAndNewlines)
                    }
                }

            if users.isEmpty {
                Text(AppLocalized.text("settings.roles.more_accounts_more_editors", fallback: "More accounts means more editors here."))
                    .font(.footnote)
                    .foregroundColor(AppColors.secondaryText(for: colorScheme))
            } else {
                Text(page.brand == .nicma ? "Editor" : "Editoren")
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(AppColors.text(for: colorScheme))

                LazyVGrid(
                    columns: dynamicTypeSize.isAccessibilitySize
                        ? [GridItem(.flexible())]
                        : [GridItem(.adaptive(minimum: 132), spacing: SkydownLayout.stackSpacingMicro)],
                    alignment: .leading,
                    spacing: SkydownLayout.stackSpacingMicro
                ) {
                    ForEach(users) { user in
                        let isSelected = selectedEditorUids.contains(user.id ?? "")

                        Button {
                            guard let userId = user.id, !userId.isEmpty else { return }
                            if page.brand == .nicma {
                                selectedEditorUids = isSelected ? [] : [userId]
                            } else {
                                if isSelected {
                                    selectedEditorUids.remove(userId)
                                } else {
                                    selectedEditorUids.insert(userId)
                                }
                            }
                        } label: {
                            HStack(spacing: SkydownLayout.stackSpacingDense) {
                                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                                    .font(.caption.weight(.bold))
                                Text(user.username)
                                    .font(.footnote.weight(.semibold))
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .foregroundColor(AppColors.text(for: colorScheme))
                            .padding(.horizontal, 12)
                            .padding(.vertical, 9)
                            .background(
                                Capsule()
                                    .fill(
                                        isSelected
                                        ? AppColors.accent(for: colorScheme).opacity(0.16)
                                        : AppColors.cardBackground(for: colorScheme)
                                    )
                            )
                        }
                        .buttonStyle(.plain)
                        .frame(minHeight: SkydownLayout.minimumTouchTarget)
                        .accessibilityAddTraits(isSelected ? .isSelected : [])
                        .skydownTactileAction()
                    }
                }
            }

            SkydownBrandActionButton(
                title: AppLocalized.text("settings.roles.save_artist", fallback: "Save artist"),
                systemImage: "person.crop.circle.badge.checkmark",
                accent: AppColors.accent(for: colorScheme),
                colorScheme: colorScheme,
                font: .subheadline.weight(.semibold),
                cornerRadius: SkydownLayout.denseRadius,
                verticalPadding: 11,
                action: {
                    let normalizedArtistName = String(
                        artistNameDraft
                            .trimmingCharacters(in: .whitespacesAndNewlines)
                            .prefix(64)
                    )
                        .trimmingCharacters(in: .whitespacesAndNewlines)
                    guard !normalizedArtistName.isEmpty else { return }
                    onSave(
                        ArtistPage(
                            id: artistPageDocumentID(brand: page.brand, artistName: String(normalizedArtistName)),
                            brand: page.brand,
                            artistName: String(normalizedArtistName),
                            tagline: page.tagline,
                            bio: page.bio,
                            profileImageURL: page.profileImageURL,
                            heroImageURL: page.heroImageURL,
                            heroVideoURL: page.heroVideoURL,
                            instagramURL: page.instagramURL,
                            spotifyURL: page.spotifyURL,
                            youtubeURL: page.youtubeURL,
                            studioPriceList: page.studioPriceList,
                            editorUids: page.brand == .nicma
                                ? Array(selectedEditorUids.prefix(1))
                                : Array(selectedEditorUids).sorted(),
                            createdAt: page.createdAt,
                            updatedAt: .now,
                            isPlaceholder: false
                        )
                    )
                }
            )
            .skydownInteractiveFeedback()

            if canDelete {
                SkydownBrandActionButton(
                    title: "Artist loeschen",
                    systemImage: "trash",
                    accent: AppColors.error(for: colorScheme),
                    colorScheme: colorScheme,
                    role: .muted,
                    font: .subheadline.weight(.semibold),
                    cornerRadius: SkydownLayout.denseRadius,
                    verticalPadding: 11,
                    action: onDelete
                )
                .skydownInteractiveFeedback()
            }
        }
        .padding(SkydownLayout.cardPadding)
        .skydownPanelSurface(colorScheme: colorScheme, appearance: .quiet)
    }
}
