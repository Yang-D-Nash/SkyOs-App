import SwiftUI

/// Rap-Co-Writer (Owner 04.12.2026): eigener Bereich aus dem KI-Chat. Du bist der Autor – der Co-Writer liefert
/// Reime, Hooks, Strophen, Punchlines, Feedback und Zeilen aus deinem Material, auf Wunsch in deinem Stil.
struct SongwritingCoWriterView: View {
    let onClose: () -> Void
    @EnvironmentObject private var authManager: AuthManager
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @StateObject private var model = SongwritingCoWriterViewModel()
    @FocusState private var inputFocused: Bool
    @AppStorage(SongwritingCoWriterGuideContent.storageKey) private var guideSeen = false
    @State private var showingMemory = false

    var body: some View {
        NavigationStack {
            ScrollViewReader { proxy in
                ScrollView {
                    VStack(alignment: .leading, spacing: SkydownLayout.sectionSpacing) {
                        SkydownScreenHeading(title: "Co-Writer", colorScheme: colorScheme,
                                             subtitle: "Du schreibst. Ich liefere Reime, Zeilen und ehrliches Feedback.",
                                             section: "RAP · SONGWRITING", world: .intelligence)
                        if !guideSeen {
                            SongwritingCoWriterGuide(colorScheme: colorScheme, onTryExample: {
                                model.mode = .rhymes
                                model.input = SongwritingCoWriterGuideContent.exampleInput
                                guideSeen = true
                            }, onDismiss: { guideSeen = true })
                            .transition(.opacity)
                        }
                        CoWriterModeRail(mode: $model.mode, colorScheme: colorScheme)
                        Text(model.mode.hint).font(.inter(.subheadline))
                            .foregroundStyle(AppColors.secondaryText(for: colorScheme))
                            .contentTransition(.opacity)
                        inputField
                        if model.mode.usesBeat {
                            CoWriterBeatRow(bpm: $model.bpm, bars: $model.bars, colorScheme: colorScheme)
                                .transition(.opacity)
                        }
                        CoWriterMaterialSection(model: model, colorScheme: colorScheme)
                        profileLine
                        Toggle(isOn: $model.useLibrary) {
                            Text(AppLocalized.text("ai.songwriting_co_writer.use_matching_items_from", fallback: "Passendes aus meiner Bibliothek nutzen")).font(.inter(.subheadline).weight(.semibold)).lineLimit(1)
                        }
                        .tint(AppColors.accent(for: colorScheme))
                        .foregroundStyle(AppColors.text(for: colorScheme))
                        .disabled(model.mode == .style)
                        sendButton
                        Text(model.creditLine)
                            .font(.inter(.caption)).foregroundStyle(AppColors.secondaryText(for: colorScheme))
                            .frame(maxWidth: .infinity)
                            .contentTransition(.numericText())
                        if case let .failed(message) = model.phase {
                            Label(message, systemImage: "exclamationmark.circle")
                                .font(.inter(.subheadline)).foregroundStyle(AppColors.text(for: colorScheme))
                                .transition(.opacity)
                        }
                        if let result = model.result {
                            CoWriterResultView(result: result, colorScheme: colorScheme,
                                               librarySave: model.librarySave, onSaveToLibrary: model.saveResultToLibrary)
                                .id("result")
                                .transition(.opacity.combined(with: .move(edge: .bottom)))
                        }
                    }
                    .padding(.horizontal, SkydownLayout.screenHorizontalPadding)
                    .padding(.bottom, SkydownLayout.screenBottomPadding)
                    .animation(reduceMotion ? nil : .spring(response: 0.38, dampingFraction: 0.88), value: model.mode)
                    .animation(reduceMotion ? nil : .smooth(duration: 0.3), value: guideSeen)
                    .animation(reduceMotion ? nil : .spring(response: 0.42, dampingFraction: 0.9), value: model.result)
                }
                .scrollDismissesKeyboard(.interactively)
                .onChange(of: model.result) { _, result in
                    guard result != nil else { return }
                    withAnimation(reduceMotion ? nil : .smooth) { proxy.scrollTo("result", anchor: .top) }
                }
            }
            .background(SkydownScreenBackground(colorScheme: colorScheme, world: .intelligence))
            .navigationBarTitleDisplayMode(.inline)
            .skydownNavigationChrome(colorScheme: colorScheme)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    // Premium-Audit 04.12.: X statt abgeschnittenem „S…“ im runden Toolbar-Feld (wie Chats/Einstellungen).
                    Button(AppLocalized.text("common.close", fallback: "Schließen"), systemImage: "xmark", action: onClose)
                        .labelStyle(.iconOnly).frame(minWidth: 44, minHeight: 44)
                }
                ToolbarItem(placement: .primaryAction) {
                    Button(AppLocalized.text("ai.songwriting_co_writer.your_memory", fallback: "Dein Gedächtnis"), systemImage: "brain.head.profile") { showingMemory = true }
                        .labelStyle(.iconOnly).frame(minWidth: 44, minHeight: 44)
                        .accessibilityIdentifier("ai.cowriter.memory")
                }
                ToolbarItem(placement: .primaryAction) {
                    Button(AppLocalized.text("ai.songwriting_co_writer.how_it_works", fallback: "So funktioniert’s"), systemImage: "questionmark.circle") { guideSeen.toggle() }
                        .labelStyle(.iconOnly).frame(minWidth: 44, minHeight: 44)
                        .accessibilityIdentifier("ai.cowriter.guide.toggle")
                }
            }
            .skydownKeyboardDismissToolbar()
        }
        .task(id: authManager.userSession?.id) { model.bind(accountID: authManager.userSession?.id) }
        .sheet(isPresented: $showingMemory) {
            SongwritingMemoryView(onProfileChange: model.applyProfile).skydownSheet(.browse)
        }
        .onDisappear { model.cancel() }
    }

    private var inputField: some View {
        TextField(model.mode.placeholder, text: $model.input, axis: .vertical)
            .lineLimit(model.mode == .check || model.mode == .style ? 4...12 : 1...6)
            .font(.inter(.body))
            .focused($inputFocused)
            .padding(14)
            // Bewusst kein interaktives Glas: es nimmt den Tipp selbst an und die Tastatur öffnet nicht.
            .background(AppColors.secondaryBackground(for: colorScheme).opacity(0.8),
                        in: RoundedRectangle(cornerRadius: SkydownLayout.buttonCornerRadius, style: .continuous))
            .disabled(model.isBusy)
            .accessibilityLabel(model.mode.title)
    }

    @ViewBuilder
    private var profileLine: some View {
        if let profile = model.profile {
            HStack(spacing: SkydownLayout.stackSpacingSnug) {
                Toggle(isOn: $model.useProfile) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(AppLocalized.text("ai.songwriting_co_writer.write_in_my_style", fallback: "In meinem Stil schreiben")).font(.inter(.subheadline).weight(.semibold)).lineLimit(1)
                        if let date = profile.updatedAt {
                            Text(AppLocalized.format("ai.songwriting_co_writer.style_learned", fallback: "Stil gelernt %@", "\(date.formatted(.relative(presentation: .named)))"))
                                .font(.inter(.caption)).foregroundStyle(AppColors.secondaryText(for: colorScheme)).lineLimit(1)
                        }
                    }
                }
                .tint(AppColors.accent(for: colorScheme))
                .sensoryFeedback(.selection, trigger: model.useProfile)
                Menu {
                    Button(AppLocalized.text("ai.songwriting_co_writer.view_and_edit", fallback: "Ansehen und bearbeiten")) { showingMemory = true }
                    Button(AppLocalized.text("ai.songwriting_co_writer.add_to_style", fallback: "Stil ergänzen")) { model.mode = .style }
                    Button(AppLocalized.text("ai.songwriting_co_writer.delete_style", fallback: "Stil löschen"), role: .destructive) { model.clearProfile() }
                } label: {
                    Image(systemName: "ellipsis").frame(width: SkydownLayout.minimumTouchTarget,
                                                        height: SkydownLayout.minimumTouchTarget)
                }
                .accessibilityLabel(AppLocalized.text("ai.songwriting_co_writer.manage_style", fallback: "Stil verwalten"))
            }
            .foregroundStyle(AppColors.text(for: colorScheme))
        } else if model.mode != .style {
            Button { model.mode = .style } label: {
                Label(AppLocalized.text("ai.songwriting_co_writer.no_style_learned_yet", fallback: "Noch kein Stil gelernt – zeig mir ein paar deiner Zeilen"), systemImage: "person.text.rectangle")
                    .font(.inter(.footnote)).lineLimit(2).multilineTextAlignment(.leading)
            }
            .buttonStyle(SkydownTactileButtonStyle())
            .foregroundStyle(AppColors.secondaryText(for: colorScheme))
        }
    }

    private var sendButton: some View {
        SkydownBrandActionButton(
            title: model.phase == .working ? "Schreibt …" : (model.mode == .style ? "Stil lernen" : "Schreiben"),
            systemImage: "sparkles", accent: AppColors.accent(for: colorScheme), colorScheme: colorScheme,
            isEnabled: model.canSend, isLoading: model.phase == .working
        ) {
            inputFocused = false
            model.send()
        }
        .overlay(alignment: .trailing) {
            if model.phase == .working {
                Button(AppLocalized.text("ai.songwriting_co_writer.stop", fallback: "Stopp")) { model.cancel() }
                    .font(.inter(.subheadline).weight(.semibold))
                    .padding(.trailing, 16)
                    .foregroundStyle(AppColors.text(for: colorScheme))
            }
        }
    }
}
