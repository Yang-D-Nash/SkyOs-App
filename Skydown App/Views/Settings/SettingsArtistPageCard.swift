import SwiftUI

struct SettingsArtistPageCard: View {
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    let page: ArtistPage
    let users: [User]
    let colorScheme: ColorScheme
    let canDelete: Bool
    let onSave: (ArtistPage) async -> Bool
    let onDelete: (ArtistPage) async -> Bool

    @State private var draft: ArtistPageEditorDraft
    @State private var deletion = ArtistPageDeletionState()
    private var isWorking: Bool { draft.pending != nil || !deletion.allowsEditing }
    private var selectedEditorUids: Set<String> { draft.values.editorUIDs }

    init(
        page: ArtistPage,
        users: [User],
        colorScheme: ColorScheme,
        canDelete: Bool = false,
        onSave: @escaping (ArtistPage) async -> Bool,
        onDelete: @escaping (ArtistPage) async -> Bool = { _ in false }
    ) {
        self.page = page
        self.users = users
        self.colorScheme = colorScheme
        self.canDelete = canDelete
        self.onSave = onSave
        self.onDelete = onDelete
        let initialEditors = page.brand == .nicma ? Array(page.editorUids.prefix(1)) : page.editorUids
        _draft = State(initialValue: ArtistPageEditorDraft(name: page.artistName, editorUIDs: Set(initialEditors)))
    }

    var body: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingRelaxed) {
            SkydownActionGroup {
                VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingSubtle) {
                    Text(page.artistName)
                        .font(AppTypography.cardTitle)
                        .accessibilityAddTraits(.isHeader)
                        .foregroundColor(AppColors.text(for: colorScheme))

                    Text(AppLocalized.text("settings.artist_page.metadata_hint", fallback: "Manage the name and editors here. Profile content is edited on the artist page."))
                        .font(.inter(.footnote))
                        .foregroundColor(AppColors.secondaryText(for: colorScheme))
                }

                Spacer()

                VStack(alignment: .trailing, spacing: SkydownLayout.stackSpacingDense) {
                    SettingsBadge(text: page.hasCustomPresentation ? "Live" : AppLocalized.text("settings.artist_copy.placeholder", fallback: "Platzhalter"), colorScheme: colorScheme)
                    SettingsBadge(
                        text: page.brand == .nicma && selectedEditorUids.isEmpty
                            ? AppLocalized.text("settings.artist_copy.no_editor", fallback: "Kein Editor")
                            : String.localizedStringWithFormat(
                                AppLocalized.text("settings.artist_copy.editor_count", fallback: "%d Editoren"),
                                Int32(page.brand == .nicma ? 1 : selectedEditorUids.count)
                            ),
                        colorScheme: colorScheme
                    )
                }
            }

            SkydownPremiumTextInput(
                title: AppLocalized.text("settings.artist_copy.name", fallback: "Artist-Name"), text: Binding(get: { draft.values.name }, set: { draft.editName($0) }), colorScheme: colorScheme,
                autocapitalization: .words, autocorrectionDisabled: true
            )
            .disabled(isWorking)

            if users.isEmpty {
                Text(AppLocalized.text("settings.roles.more_accounts_more_editors", fallback: "More accounts means more editors here."))
                    .font(.inter(.footnote))
                    .foregroundColor(AppColors.secondaryText(for: colorScheme))
            } else {
                Text(page.brand == .nicma ? AppLocalized.text("settings.artist_copy.editor", fallback: "Editor") : AppLocalized.text("settings.artist_copy.editors", fallback: "Editoren"))
                    .font(.inter(.subheadline).weight(.semibold))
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
                            guard !isWorking, let userId = user.id, !userId.isEmpty else { return }
                            let isCurrentSelected = selectedEditorUids.contains(userId)
                            if page.brand == .nicma {
                                draft.editEditors(isCurrentSelected ? [] : [userId])
                            } else {
                                draft.editEditors(isCurrentSelected ? selectedEditorUids.subtracting([userId]) : selectedEditorUids.union([userId]))
                            }
                        } label: {
                            HStack(spacing: SkydownLayout.stackSpacingDense) {
                                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                                    .contentTransition(.symbolEffect(.replace))
                                    .animation(SkydownMotion.microInteraction, value: isSelected)
                                    .font(.caption.weight(.bold))
                                Text(user.username)
                                    .font(.inter(.footnote).weight(.semibold))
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
                        .disabled(isWorking)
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
                isEnabled: draft.canSave && deletion.allowsEditing,
                isLoading: draft.pending != nil,
                font: .inter(.subheadline).weight(.semibold),
                cornerRadius: SkydownLayout.denseRadius,
                verticalPadding: 11,
                action: beginSaving
            )

            if draft.saveFailed {
                SkydownStatusCard(
                    title: AppLocalized.text("settings.artist_page.save_unconfirmed.title", fallback: "Save not confirmed"),
                    message: AppLocalized.text("settings.artist_page.save_unconfirmed.body", fallback: "Your draft is still here. Check the current page before trying again."),
                    systemImage: "exclamationmark.triangle", accent: AppColors.error(for: colorScheme), colorScheme: colorScheme)
            } else if draft.isDirty && draft.pending == nil {
                Text(AppLocalized.text("settings.artist_page.unsaved", fallback: "Unsaved changes"))
                    .font(.inter(.footnote)).foregroundStyle(AppColors.secondaryText(for: colorScheme))
            }

            SettingsArtistDeleteAction(page: page, colorScheme: colorScheme, allowed: canDelete,
                saveBusy: draft.pending != nil, state: $deletion, onDelete: onDelete)
        }
        .padding(SkydownLayout.cardPadding)
        .skydownPanelSurface(colorScheme: colorScheme, appearance: .quiet)
        .onChange(of: page) { _, incoming in
            draft.refresh(name: incoming.artistName, editorUIDs: Set(incoming.brand == .nicma ? Array(incoming.editorUids.prefix(1)) : incoming.editorUids))
        }
    }

    private func beginSaving() {
        guard deletion.allowsEditing else { return }
        guard let attempt = draft.beginSave() else { return }
        SettingsKeyboard.dismiss()
        let payload = updatedPage(for: attempt)
        let save = onSave
        Task {
            let succeeded = await save(payload)
            guard !Task.isCancelled else { return }
            draft.finish(attempt, succeeded: succeeded)
        }
    }

    private func updatedPage(for attempt: ArtistPageEditorDraft.Attempt) -> ArtistPage {
        ArtistPage(
            id: page.id,
            brand: page.brand, artistName: attempt.values.name, tagline: page.tagline, bio: page.bio,
            profileImageURL: page.profileImageURL, heroImageURL: page.heroImageURL, heroVideoURL: page.heroVideoURL,
            instagramURL: page.instagramURL, spotifyURL: page.spotifyURL, youtubeURL: page.youtubeURL,
            studioPriceList: page.studioPriceList,
            editorUids: page.brand == .nicma ? Array(attempt.values.editorUIDs.prefix(1)) : attempt.values.editorUIDs.sorted(),
            createdAt: page.createdAt, updatedAt: .now, isPlaceholder: false, mutationVersion: page.mutationVersion,
            catalogArtistNames: page.catalogArtistNames)
    }
}
