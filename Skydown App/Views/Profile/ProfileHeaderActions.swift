import SwiftUI

struct ProfileAvatarRemovalContext: Equatable {
    let uid: String?
    let accountRevision: Int
    let imageURL: String?
}

/// Explicit actions below the identity, never floating over a name or role.
/// Premium-Audit 04.12.: ohne Box, Bearbeiten und Profilbild nebeneinander (wie Instagram/Threads);
/// „Bild hinzufügen“ steht nur noch an der Galerie.
struct ProfileHeaderActions: View {
    let colorScheme: ColorScheme
    let isEditing: Bool
    let canEdit: Bool
    let canUpload: Bool
    let hasAvatar: Bool
    let removalContext: ProfileAvatarRemovalContext
    let onEdit: () -> Void
    let onAvatar: () -> Void
    let onRemoveAvatar: (ProfileAvatarRemovalContext) -> Void
    @State private var pendingRemoval: ProfileAvatarRemovalContext?
    private var hasRemovableAvatar: Bool {
        hasAvatar && removalContext.imageURL?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false
    }

    private var editButton: some View {
        SkydownBrandActionButton(
            title: AppLocalized.text(isEditing ? "profile.action.finish" : "profile.action.edit",
                fallback: isEditing ? "Close editor" : "Edit profile"),
            systemImage: isEditing ? "xmark" : "pencil", accent: AppColors.accent(for: colorScheme),
            colorScheme: colorScheme, isEnabled: canEdit, action: onEdit)
            .accessibilityIdentifier("profile.edit.toggle")
    }

    private var avatarButton: some View {
        SkydownBrandActionButton(title: AppLocalized.text("profile.action.avatar", fallback: "Profile photo"),
            systemImage: "camera", accent: AppColors.accent(for: colorScheme), colorScheme: colorScheme,
            role: .muted, isEnabled: canUpload, action: onAvatar)
            .accessibilityIdentifier("profile.avatar.upload")
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 10) { editButton; avatarButton }
                VStack(spacing: 10) { editButton; avatarButton }
            }
            if hasRemovableAvatar {
                Button(role: .destructive, action: { pendingRemoval = removalContext }) {
                    Label(AppLocalized.text("profile.action.remove_avatar", fallback: "Remove profile photo"), systemImage: "trash")
                        .font(.inter(.subheadline)).fixedSize(horizontal: false, vertical: true)
                        .frame(minHeight: SkydownLayout.minimumTouchTarget, alignment: .leading)
                }
                .foregroundStyle(AppColors.error(for: colorScheme))
                .disabled(!canUpload).accessibilityIdentifier("profile.avatar.delete")
            }
        }
        .onChange(of: removalContext) { _, _ in pendingRemoval = nil }
        .onChange(of: canUpload) { _, allowed in if !allowed { pendingRemoval = nil } }
        .confirmationDialog(AppLocalized.text("profile.action.remove_avatar", fallback: "Remove profile photo"),
            isPresented: Binding(get: { pendingRemoval != nil }, set: { if !$0 { pendingRemoval = nil } }), titleVisibility: .visible) {
            if let pending = pendingRemoval {
                Button(AppLocalized.text("profile.action.remove_avatar", fallback: "Remove profile photo"), role: .destructive) {
                    pendingRemoval = nil
                    guard canUpload, hasRemovableAvatar, pending == removalContext else { return }
                    onRemoveAvatar(pending)
                }
                .accessibilityIdentifier("profile.avatar.confirm_delete")
            }
            Button(AppLocalized.text("common.cancel", fallback: "Cancel"), role: .cancel) { pendingRemoval = nil }
        } message: {
            Text(AppLocalized.text("profile.action.remove_avatar_detail", fallback: "Your profile photo will be removed. Your account will remain."))
        }
    }
}
