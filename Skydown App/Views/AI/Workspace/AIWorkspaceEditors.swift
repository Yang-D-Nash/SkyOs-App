import SwiftUI

/// Projekt anlegen/bearbeiten: Name, Symbol und gemeinsame Anweisungen für alle Chats darin.
struct AIWorkspaceProjectEditor: View {
    @ObservedObject var store: AIWorkspaceStore
    let existing: AIWorkspaceProject?
    let colorScheme: ColorScheme
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var instructions = ""
    @State private var icon = "folder"

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField(AppLocalized.text("ai.workspace.editor.name", fallback: "Name"), text: $name)
                        .font(.inter(.body))
                } footer: {
                    Text(AppLocalized.text("ai.workspace.project.footer", fallback: "Alle Chats in diesem Projekt bekommen die Anweisungen unten automatisch mit."))
                }
                AIWorkspaceIconPicker(selection: $icon, colorScheme: colorScheme)
                Section {
                    AIWorkspaceInstructionsField(text: $instructions,
                        placeholder: AppLocalized.text("ai.workspace.project.placeholder",
                            fallback: "Zum Beispiel: Mein Album „Nachtflug“, dunkler Trap, Themen Heimat und Aufbruch. Antworte kurz und auf Deutsch."))
                } header: {
                    Text(AppLocalized.text("ai.workspace.editor.instructions", fallback: "Anweisungen"))
                }
            }
            .navigationTitle(existing == nil ? AppLocalized.text("ai.sidebar.new_project", fallback: "Neues Projekt")
                                             : AppLocalized.text("ai.sidebar.edit", fallback: "Bearbeiten"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                AIWorkspaceEditorToolbar(isSaving: store.isSaving,
                                         canSave: !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
                                         onCancel: { dismiss() }, onSave: {
                    Task {
                        if await store.saveProject(existing, name: name, instructions: instructions, icon: icon) != nil { dismiss() }
                    }
                })
            }
            .safeAreaInset(edge: .bottom) { AIWorkspaceEditorError(message: store.errorMessage) }
        }
        .onAppear {
            name = existing?.name ?? ""; instructions = existing?.instructions ?? ""; icon = existing?.icon ?? "folder"
        }
    }
}

/// Eigener Assistent: Name, Symbol, Anweisungen (Rolle, Ton, Format) und bis zu vier Startfragen.
struct AIWorkspaceAssistantEditor: View {
    @ObservedObject var store: AIWorkspaceStore
    let existing: AIWorkspaceAssistant?
    let colorScheme: ColorScheme
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var instructions = ""
    @State private var icon = "sparkles"
    @State private var starters = ["", "", "", ""]

    private var canSave: Bool {
        !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
            !instructions.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField(AppLocalized.text("ai.workspace.editor.name", fallback: "Name"), text: $name)
                        .font(.inter(.body))
                } footer: {
                    Text(AppLocalized.text("ai.workspace.assistant.footer", fallback: "Ein Assistent ist die KI mit festen Anweisungen. Du schreibst einmal, wie sie arbeiten soll – jeder neue Chat mit ihm startet so."))
                }
                AIWorkspaceIconPicker(selection: $icon, colorScheme: colorScheme)
                Section {
                    AIWorkspaceInstructionsField(text: $instructions,
                        placeholder: AppLocalized.text("ai.workspace.assistant.placeholder",
                            fallback: "Zum Beispiel: Du bist mein Hook-Coach. Schlag mir pro Frage 3 kurze Hooks auf Deutsch vor, mit Doppelreimen, und erklär in einem Satz, warum sie hängen bleiben."))
                } header: {
                    Text(AppLocalized.text("ai.workspace.editor.instructions", fallback: "Anweisungen"))
                }
                Section {
                    ForEach(starters.indices, id: \.self) { index in
                        TextField(AppLocalized.text("ai.workspace.assistant.starter", fallback: "Startfrage (optional)"),
                                  text: Binding(get: { starters[index] },
                                                set: { starters[index] = String($0.prefix(AIWorkspaceLimitsCatalog.starterMax)) }))
                            .font(.inter(.body))
                    }
                } header: {
                    Text(AppLocalized.text("ai.workspace.assistant.starters", fallback: "Startfragen"))
                }
            }
            .navigationTitle(existing == nil ? AppLocalized.text("ai.sidebar.new_assistant", fallback: "Neuer Assistent")
                                             : AppLocalized.text("ai.sidebar.edit", fallback: "Bearbeiten"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                AIWorkspaceEditorToolbar(isSaving: store.isSaving, canSave: canSave, onCancel: { dismiss() }, onSave: {
                    let cleaned = starters.map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }.filter { !$0.isEmpty }
                    Task {
                        if await store.saveAssistant(existing, name: name, instructions: instructions, icon: icon,
                                                     starters: cleaned) != nil { dismiss() }
                    }
                })
            }
            .safeAreaInset(edge: .bottom) { AIWorkspaceEditorError(message: store.errorMessage) }
        }
        .onAppear {
            name = existing?.name ?? ""; instructions = existing?.instructions ?? ""; icon = existing?.icon ?? "sparkles"
            let loaded = existing?.starters ?? []
            starters = (0..<AIWorkspaceLimitsCatalog.startersMax).map { $0 < loaded.count ? loaded[$0] : "" }
        }
    }
}

private struct AIWorkspaceEditorToolbar: ToolbarContent {
    let isSaving: Bool
    let canSave: Bool
    let onCancel: () -> Void
    let onSave: () -> Void

    var body: some ToolbarContent {
        ToolbarItem(placement: .cancellationAction) {
            Button(AppLocalized.text("common.cancel", fallback: "Abbrechen"), action: onCancel)
        }
        ToolbarItem(placement: .confirmationAction) {
            if isSaving { ProgressView() } else {
                Button(AppLocalized.text("common.save", fallback: "Sichern"), action: onSave)
                    .disabled(!canSave)
            }
        }
    }
}

private struct AIWorkspaceInstructionsField: View {
    @Binding var text: String
    let placeholder: String

    var body: some View {
        VStack(alignment: .trailing, spacing: 6) {
            TextField(placeholder, text: Binding(get: { text },
                                                 set: { text = String($0.prefix(AIWorkspaceLimitsCatalog.instructionsMax)) }),
                      axis: .vertical)
                .font(.inter(.body))
                .lineLimit(5...14)
            Text("\(text.count)/\(AIWorkspaceLimitsCatalog.instructionsMax)")
                .font(.inter(.caption2))
                .foregroundStyle(.secondary)
                .monospacedDigit()
        }
    }
}

private struct AIWorkspaceIconPicker: View {
    @Binding var selection: String
    let colorScheme: ColorScheme

    var body: some View {
        Section {
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 8), spacing: 8) {
                ForEach(AIWorkspaceLimitsCatalog.icons, id: \.self) { icon in
                    let selected = icon == selection
                    Button { selection = icon } label: {
                        Image(systemName: AIWorkspaceLimitsCatalog.systemImage(for: icon))
                            .frame(maxWidth: .infinity, minHeight: 36)
                            .foregroundStyle(selected ? AppColors.accent(for: colorScheme) : AppColors.secondaryText(for: colorScheme))
                            .background(selected ? AppColors.accent(for: colorScheme).opacity(0.14) : .clear,
                                        in: RoundedRectangle(cornerRadius: 8, style: .continuous))
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(icon)
                    .accessibilityAddTraits(selected ? .isSelected : [])
                }
            }
            .padding(.vertical, 4)
        } header: {
            Text(AppLocalized.text("ai.workspace.editor.icon", fallback: "Symbol"))
        }
    }
}

private struct AIWorkspaceEditorError: View {
    let message: String?

    var body: some View {
        if let message {
            Text(message)
                .font(.inter(.footnote))
                .foregroundStyle(.secondary)
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(.bar)
        }
    }
}
