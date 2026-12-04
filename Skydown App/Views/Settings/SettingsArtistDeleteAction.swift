import SwiftUI

/// One named confirmation; no transport, automatic retry, media or account deletion.
struct SettingsArtistDeleteAction: View {
    let page: ArtistPage
    let colorScheme: ColorScheme
    let allowed: Bool
    let saveBusy: Bool
    @Binding var state: ArtistPageDeletionState
    let onDelete: (ArtistPage) async -> Bool
    @State private var showsConfirmation = false
    @State private var target: Target?
    @State private var observedPage: ArtistPage
    private struct Target { let token = UUID(); let page: ArtistPage }

    init(page: ArtistPage, colorScheme: ColorScheme, allowed: Bool, saveBusy: Bool,
         state: Binding<ArtistPageDeletionState>, onDelete: @escaping (ArtistPage) async -> Bool) {
        self.page = page; self.colorScheme = colorScheme; self.allowed = allowed; self.saveBusy = saveBusy
        _state = state; self.onDelete = onDelete; _observedPage = State(initialValue: page)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingMicro) {
            if allowed {
                SkydownBrandActionButton(
                    title: AppLocalized.text("settings.artist_page.delete.action", fallback: "Remove artist page"),
                    systemImage: "trash", accent: AppColors.error(for: colorScheme), colorScheme: colorScheme,
                    role: .muted, isEnabled: !saveBusy && state.allowsEditing, isLoading: state.pending != nil,
                    font: .inter(.subheadline).weight(.semibold), cornerRadius: SkydownLayout.denseRadius, verticalPadding: 11,
                    action: {
                        guard !saveBusy, state.allowsEditing else { return }
                        SettingsKeyboard.dismiss()
                        target = Target(page: page); showsConfirmation = true
                    })
            }
            if state.failed || state.confirmed {
                SkydownStatusCard(
                    title: AppLocalized.text(state.confirmed ? "settings.artist_page.delete.done" : "settings.artist_page.delete.unconfirmed", fallback: "Check artist page"),
                    message: AppLocalized.text(state.confirmed ? "settings.artist_page.delete.done_body" : "settings.artist_page.delete.unconfirmed_body", fallback: "Check the current page before trying again."),
                    systemImage: state.confirmed ? "checkmark.circle" : "exclamationmark.triangle",
                    accent: state.confirmed ? AppColors.success(for: colorScheme) : AppColors.error(for: colorScheme), colorScheme: colorScheme)
            }
        }
        .confirmationDialog(AppLocalized.text("settings.artist_page.delete.title", fallback: "Remove saved artist page?"),
                            isPresented: $showsConfirmation, titleVisibility: .visible) {
            if let confirmedTarget = target {
                Button(AppLocalized.text("settings.artist_page.delete.action", fallback: "Remove artist page"), role: .destructive) {
                    guard target?.token == confirmedTarget.token else { return }
                    target = nil
                    guard confirmedTarget.page == page,
                          let attempt = state.begin(documentID: page.id, fingerprint: page.mutationVersion?.source.fingerprint,
                                                    allowed: allowed, saveBusy: saveBusy) else { return }
                    let remove = onDelete
                    Task {
                        let succeeded = await remove(confirmedTarget.page)
                        let matches = ArtistPageDeletionState.receiptMatches(attempt, currentID: observedPage.id,
                            currentExists: observedPage.mutationVersion?.source.exists ?? !observedPage.isPlaceholder,
                            currentFingerprint: observedPage.mutationVersion?.source.fingerprint)
                        state.finish(attempt, succeeded: succeeded, targetStillMatches: matches)
                    }
                }
            }
            Button(AppLocalized.text("common.cancel", fallback: "Cancel"), role: .cancel) { target = nil }
        } message: {
            Text(String(format: AppLocalized.text("settings.artist_page.delete.body", fallback: "Remove “%@”? Songs, videos and accounts are not deleted. Unsaved page changes are discarded."), target?.page.artistName ?? page.artistName))
        }
        .onChange(of: page) { _, incoming in
            observedPage = incoming; target = nil; showsConfirmation = false
            state.observeTarget(id: incoming.id, exists: incoming.mutationVersion?.source.exists ?? !incoming.isPlaceholder,
                                fingerprint: incoming.mutationVersion?.source.fingerprint)
        }
    }
}
