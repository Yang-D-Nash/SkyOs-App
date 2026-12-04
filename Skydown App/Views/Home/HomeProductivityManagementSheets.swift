import SwiftUI

private struct HomeManageableItemRow: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let colorScheme: ColorScheme
    let title: String
    let subtitle: String?
    let isEditing: Bool
    let isSaving: Bool
    @FocusState private var titleFocused: Bool
    @Binding var draftTitle: String
    let fieldPlaceholder: String
    let onEdit: () -> Void
    let onDelete: () -> Void
    let onSave: () -> Void
    private var editAccessibilityLabel: String {
        String(
            format: AppLocalized.text("home.manager.edit_item", fallback: "Edit %@"),
            title
        )
    }
    private var deleteAccessibilityLabel: String {
        String(
            format: AppLocalized.text("home.manager.delete_item", fallback: "Delete %@"),
            title
        )
    }

    var body: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingPill) {
            HStack(alignment: .top, spacing: SkydownLayout.stackSpacingPill) {
                VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingNano) {
                    Text(title)
                        .font(.inter(.subheadline).weight(.semibold))
                        .foregroundColor(AppColors.text(for: colorScheme))
                        .lineLimit(2)
                    if let subtitle, !subtitle.isEmpty {
                        Text(subtitle)
                            .font(.inter(.caption2))
                            .foregroundColor(AppColors.secondaryText(for: colorScheme))
                    }
                }
                Spacer(minLength: 8)
                HStack(spacing: SkydownLayout.stackSpacingHairline) {
                    SkydownBrandActionButton(
                        title: "",
                        systemImage: "pencil",
                        accent: AppColors.accent(for: colorScheme),
                        colorScheme: colorScheme,
                        role: .muted,
                        font: .inter(.caption).weight(.semibold),
                        cornerRadius: SkydownLayout.denseRadius,
                        verticalPadding: 8,
                        expandToFullWidth: false,
                        action: onEdit
                    )
                    .accessibilityLabel(editAccessibilityLabel)
                    .disabled(isEditing)

                    SkydownBrandActionButton(
                        title: "",
                        systemImage: "trash",
                        accent: AppColors.error(for: colorScheme),
                        colorScheme: colorScheme,
                        role: .muted,
                        font: .inter(.caption).weight(.semibold),
                        cornerRadius: SkydownLayout.denseRadius,
                        verticalPadding: 8,
                        expandToFullWidth: false,
                        action: onDelete
                    )
                    .accessibilityLabel(deleteAccessibilityLabel)
                }
            }

            if isEditing {
                VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingMicro) {
                    TextField(fieldPlaceholder, text: $draftTitle)
                        .textInputAutocapitalization(.sentences)
                        .focused($titleFocused)
                        .submitLabel(.done)
                        .onSubmit(onSave)
                        .padding(12)
                        .background(AppColors.secondaryBackground(for: colorScheme).opacity(0.55))
                        .clipShape(RoundedRectangle(cornerRadius: SkydownLayout.compactRadius, style: .continuous))
                    SkydownBrandActionButton(
                        title: AppLocalized.text("common.save", fallback: "Save"),
                        accent: AppColors.accent(for: colorScheme),
                        colorScheme: colorScheme,
                        isEnabled: !draftTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
                        isLoading: isSaving,
                        font: .inter(.caption).weight(.semibold),
                        cornerRadius: SkydownLayout.compactRadius,
                        verticalPadding: 10,
                        action: onSave
                    )
                    .accessibilityLabel(AppLocalized.text("common.save", fallback: "Save"))
                }
                .onAppear { titleFocused = true }
                .transition(
                    reduceMotion
                        ? .opacity
                        : .opacity.combined(with: .move(edge: .top))
                )
            }
        }
        .padding(14)
        .skydownPanelSurface(colorScheme: colorScheme, shadowRadius: 7, shadowYOffset: 3)
        .animation(
            SkydownMotion.preferredStatusTransition(accessibilityReduceMotion: reduceMotion),
            value: isEditing
        )
    }
}

struct HomeReminderManagerSheet: View {
    let colorScheme: ColorScheme
    let reminders: [HomeViewModel.ProductivityReminder]
    let onUpdateTitle: (_ id: String, _ title: String) async throws -> Void
    let onDelete: (_ id: String) async throws -> Void

    var body: some View {
        HomeManageableListSheet(
            colorScheme: colorScheme,
            title: AppLocalized.text("home.manager.reminders.title", fallback: "Reminders"),
            items: reminders,
            itemTitle: { $0.title },
            itemSubtitle: { reminder in
                reminder.dueAt.map {
                    DateFormatter.localizedString(from: $0, dateStyle: .short, timeStyle: .short)
                }
            },
            onUpdateTitle: onUpdateTitle,
            onDelete: onDelete
        )
    }
}

struct HomeTaskManagerSheet: View {
    let colorScheme: ColorScheme
    let tasks: [HomeViewModel.ProductivityTask]
    let onUpdateTitle: (_ id: String, _ title: String) async throws -> Void
    let onDelete: (_ id: String) async throws -> Void

    var body: some View {
        HomeManageableListSheet(
            colorScheme: colorScheme,
            title: AppLocalized.text("tasks.title", fallback: "Tasks"),
            items: tasks,
            itemTitle: { $0.title },
            itemSubtitle: { _ in nil },
            onUpdateTitle: onUpdateTitle,
            onDelete: onDelete
        )
    }
}

struct HomeNoteManagerSheet: View {
    let colorScheme: ColorScheme
    let notes: [HomeViewModel.ProductivityNote]
    let onUpdateTitle: (_ id: String, _ title: String) async throws -> Void
    let onDelete: (_ id: String) async throws -> Void

    var body: some View {
        HomeManageableListSheet(
            colorScheme: colorScheme,
            title: AppLocalized.text("notes.title", fallback: "Notes"),
            items: notes,
            itemTitle: { $0.title },
            itemSubtitle: { note in
                note.updatedAt.map {
                    DateFormatter.localizedString(from: $0, dateStyle: .short, timeStyle: .short)
                }
            },
            onUpdateTitle: onUpdateTitle,
            onDelete: onDelete
        )
    }
}

private struct HomeManageableListSheet<Item: Identifiable>: View where Item.ID == String {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let colorScheme: ColorScheme
    let title: String
    let items: [Item]
    let itemTitle: (Item) -> String
    let itemSubtitle: (Item) -> String?
    let onUpdateTitle: (_ id: String, _ title: String) async throws -> Void
    let onDelete: (_ id: String) async throws -> Void

    @Environment(\.dismiss) private var dismiss
    @StateObject private var mutation = HomeProductivityMutationStore()
    @State private var savingID: String?
    @State private var editingID: String?
    @State private var draftTitle: String = ""

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingCompact) {
                if items.isEmpty {
                    SkydownStatePanel(title: title,
                        message: AppLocalized.text("home.manager.empty", fallback: "All clear."),
                        colorScheme: colorScheme, systemImage: "checklist")
                } else {
                    ForEach(items) { item in
                        let rowTitle = itemTitle(item)
                        let rowSubtitle = itemSubtitle(item)
                        HomeManageableItemRow(
                            colorScheme: colorScheme,
                            title: rowTitle,
                            subtitle: rowSubtitle,
                            isEditing: editingID == item.id,
                            isSaving: savingID == item.id,
                            draftTitle: $draftTitle,
                            fieldPlaceholder: AppLocalized.text("home.manager.rename_placeholder", fallback: "New title"),
                            onEdit: {
                                withAnimation(
                                    SkydownMotion.preferredStatusTransition(accessibilityReduceMotion: reduceMotion)
                                ) {
                                    editingID = item.id
                                    draftTitle = rowTitle
                                }
                            },
                            onDelete: {
                                Task {
                                    if await mutation.perform({ try await onDelete(item.id) }),
                                       editingID == item.id {
                                        editingID = nil
                                    }
                                }
                            },
                            onSave: {
                                let normalized = draftTitle.trimmingCharacters(in: .whitespacesAndNewlines)
                                guard !normalized.isEmpty, savingID == nil, !mutation.isSaving else { return }
                                savingID = item.id
                                Task {
                                    defer { savingID = nil }
                                    guard await mutation.perform({ try await onUpdateTitle(item.id, normalized) }) else { return }
                                    await MainActor.run {
                                        withAnimation(
                                            SkydownMotion.preferredStatusTransition(
                                                accessibilityReduceMotion: reduceMotion
                                            )
                                        ) {
                                            editingID = nil
                                        }
                                    }
                                }
                            }
                        )
                    }
                }
            }
            .padding(.horizontal, SkydownLayout.screenHorizontalPadding - 4)
            .padding(.vertical, 8)
        }
        .modifier(HomeProductivityMutationFeedback(store: mutation, showsSavingInset: savingID == nil))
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
                .disabled(mutation.isSaving)
            }
        }
    }
}
