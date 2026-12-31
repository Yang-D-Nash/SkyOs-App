import SwiftUI

/// Neither the app account nor an app service is passed into a conversation.
struct GodaiLocalView: View {
    static let requested = Notification.Name("skydown.openLocalGodai")
    let onBack: () -> Void
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.isSceneCaptured) private var isCaptured
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        ZStack {
            AppColors.primaryBackground(for: scheme).ignoresSafeArea()
            if scenePhase == .active && !isCaptured {
                GodaiPrivateSession(onBack: onBack)
                    .privacySensitive()
                    .textSelection(.disabled)
                    .writingToolsBehavior(.disabled)
                    .transition(.identity)
            } else {
                Button(action: onBack) {
                    Label(String(localized: "godai.local.privacy"), systemImage: "lock.fill")
                }
                .accessibilityHint(String(localized: "godai.local.back"))
            }
        }
        .transaction { transaction in
            transaction.animation = nil
            transaction.disablesAnimations = true
        }
    }
}

private struct GodaiPrivateSession: View {
    let onBack: () -> Void
    @Environment(\.colorScheme) private var scheme
    @State private var draft = GodaiDraft()
    @State private var showsKeyboard = false
    @State private var question: Question?
    @State private var reply = GodaiReply.waiting
    @State private var window = GodaiTurnWindow()
    @State private var hint: GodaiSDKAdapter.Hint?
    @FocusState private var hardwareFocus: Bool

    private struct Question: Identifiable {
        let id = UUID()
        let text: String
        let guideKey: String?
    }

    private var accent: Color { AppColors.accentMystic(for: scheme) }
    private var busy: Bool { question != nil && reply.pending }

    var body: some View {
        VStack(spacing: 8) {
            header
            ScrollViewReader { reader in
                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        if let question {
                            exchange(question.text)
                        } else {
                            Label(String(localized: "godai.local.privacy"), systemImage: "lock.shield.fill")
                                .font(.title2.bold())
                            Text(String(localized: "godai.local.private_hint"))
                                .foregroundStyle(.secondary)
                            Text(String(localized: "godai.sdk.hint"))
                                .font(.footnote)
                                .foregroundStyle(.secondary)
                        }
                        suggestions
                        composer.id("composer")
                    }
                    .padding(.vertical, 12)
                    .id("top")
                }
                .onChange(of: question?.id) { _, _ in reader.scrollTo("top", anchor: .top) }
                .onChange(of: showsKeyboard) { _, shown in
                    if shown { reader.scrollTo("composer", anchor: .bottom) }
                }
            }
        }
        .frame(maxWidth: 660)
        .padding(.horizontal, 16)
        .tint(accent)
        .onDisappear(perform: clear)
        #if GODAI_GGUF
        .task(id: busy || draft.text.first?.isLetter == true) {
            if !busy && draft.text.first?.isLetter == true { await GodaiGGUF.prepareChi() }
        }
        #elseif canImport(FoundationModels)
        .task(id: !busy && draft.text.first?.isLetter == true) {
            if !busy && draft.text.first?.isLetter == true { await GodaiDeviceModel.prepareSystemModel() }
        }
        #endif
        .task(id: busy ? question?.id : nil) { [current = question] in
            guard let current, question?.id == current.id, case .waiting = reply, !Task.isCancelled else { return }
            let context = window.exchanges
            let seed = hint
            hint = nil
            if current.guideKey == nil, let local = await GodaiSDKAdapter.reply(to: current.text, hint: seed) {
                guard !Task.isCancelled, busy, question?.id == current.id else { return }
                window.clear()
                hint = local.hint
                reply = local.reply
                return
            }
            guard !Task.isCancelled, busy, question?.id == current.id else { return }
            let result = await GodaiLocalEngine.answer(
                current.guideKey ?? current.text, previous: context, memory: window.memory,
                route: GodaiV21Context.route(forFreeQuestion: current.guideKey == nil)
            ) { preview in
                guard !Task.isCancelled, busy, question?.id == current.id else { return false }
                reply = preview
                return true
            }
            guard !Task.isCancelled, busy, question?.id == current.id else { return }
            window.finish(result, question: current.guideKey == nil ? current.text : nil)
            reply = result
            if case .failed = result, draft.isEmpty { draft.insert(current.text) }
            if case .clarification = result, current.guideKey == nil, draft.isEmpty { draft.insert(current.text) }
        }
    }

    private var header: some View {
        HStack {
            Button {
                clear()
                onBack()
            } label: {
                Image(systemName: "chevron.backward").frame(width: 44, height: 44)
            }
            .accessibilityLabel(String(localized: "godai.local.back"))
            VStack(alignment: .leading, spacing: 3) {
                Text(verbatim: "SKYDOWN × GODAI")
                    .font(.headline)
                    .foregroundStyle(accent)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                Text(GodaiDeviceModel.isAvailable
                     ? String(localized: "godai.local.ready")
                     : String(localized: "godai.local.limited"))
                    .font(.caption)
            }
            Spacer()
            if busy {
                Button(action: stop) {
                    Image(systemName: "stop.circle.fill").font(.title2)
                        .frame(width: 44, height: 44)
                }
                .accessibilityLabel(String(localized: "godai.local.stop"))
            }
            Button(action: clear) {
                Image(systemName: "trash").frame(width: 44, height: 44)
            }
            .accessibilityLabel(String(localized: "godai.local.clear"))
            .disabled(question == nil && draft.isEmpty)
        }
    }

    private func exchange(_ prompt: String) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(verbatim: prompt)
                .padding(14)
                .background(accent.opacity(0.13), in: RoundedRectangle(cornerRadius: 18))
                .frame(maxWidth: .infinity, alignment: .trailing)
            if reply.showsModelNotice {
                Label(reply.modelNotice, systemImage: "sparkles")
                    .font(.footnote.weight(.medium))
                    .foregroundStyle(accent)
            }
            if let answer = reply.text {
                Text(verbatim: answer)
                    .textSelection(.disabled)
                    .padding(16)
                    .background(AppColors.cardBackground(for: scheme), in: RoundedRectangle(cornerRadius: 18))
            } else {
                ProgressView(reply.showsModelNotice
                             ? String(localized: "godai.local.model_start")
                             : String(localized: "godai.local.loading"))
                    .frame(maxWidth: .infinity)
            }
        }
    }

    private var suggestions: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 135))], alignment: .leading) {
            suggestion("SKYDOWN", key: "#skydown")
            suggestion(String(localized: "godai.local.music_video"), key: "#music_video")
            suggestion(String(localized: "godai.local.films"), key: "#films")
            suggestion(String(localized: "godai.local.prices"), key: "#prices")
            suggestion(String(localized: "godai.local.services"), key: "#services")
        }
        .disabled(busy)
    }

    private func suggestion(_ label: String, key: String) -> some View {
        Button {
            submit(label, guideKey: key)
        } label: {
            Text(verbatim: label)
                .font(.subheadline.weight(.semibold))
                .frame(maxWidth: .infinity, minHeight: 44)
                .background(accent.opacity(0.09), in: RoundedRectangle(cornerRadius: 14))
        }
    }

    // Not a text input responder. No keyboard extension, dictation, predictive input,
    // pasteboard, writing-tools menu or saved keyboard text can participate.
    private var composer: some View {
        VStack(spacing: 10) {
            HStack(spacing: 8) {
                Button {
                    showsKeyboard.toggle()
                    hardwareFocus = true
                } label: {
                    HStack {
                        Text(verbatim: draft.isEmpty ? String(localized: "godai.local.placeholder") : draft.text)
                            .multilineTextAlignment(.leading)
                            .lineLimit(4)
                            .truncationMode(.head)
                            .foregroundStyle(draft.isEmpty ? Color.secondary : .primary)
                        Spacer()
                        Image(systemName: showsKeyboard ? "keyboard.chevron.compact.down" : "keyboard")
                    }
                    .padding(.horizontal, 12)
                    .frame(minHeight: 50)
                    .background(AppColors.cardBackground(for: scheme), in: RoundedRectangle(cornerRadius: 16))
                }
                .accessibilityLabel(String(localized: "godai.local.keyboard"))
                .accessibilityValue(Text(verbatim: draft.text))
                .focused($hardwareFocus)
                .onKeyPress(phases: [.down, .repeat], action: handleKey)

                Button(action: submitDraft) {
                    Image(systemName: "arrow.up.circle.fill")
                        .font(.title)
                        .frame(width: 44, height: 44)
                }
                .accessibilityLabel(String(localized: "godai.local.send"))
                .disabled(!draft.canSubmit)
            }
            if draft.overflowed {
                Text(verbatim: GodaiDraft.overflowWarning)
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(AppColors.error(for: scheme))
            }
            if showsKeyboard {
                GodaiKeypad(insert: insert, delete: delete)
            }
        }
        .disabled(busy)
    }

    private func handleKey(_ press: KeyPress) -> KeyPress.Result {
        guard press.modifiers.isDisjoint(with: [.control, .command]), !busy else { return .ignored }
        if press.key == .delete {
            delete()
        } else if press.key == .return {
            submitDraft()
        } else if press.characters.count == 1, press.characters.first?.isNewline == false,
                  press.characters.rangeOfCharacter(from: .controlCharacters) == nil {
            insert(press.characters)
        } else {
            return .ignored
        }
        return .handled
    }

    private func insert(_ character: String) {
        if !busy { draft.insert(character) }
    }

    private func delete() {
        if !busy { draft.delete() }
    }

    private func submitDraft() {
        guard !busy, let text = draft.takeForSubmission() else { return }
        submit(text)
    }

    private func submit(_ text: String, guideKey: String? = nil) {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !busy, !trimmed.isEmpty else { return }
        showsKeyboard = false
        hardwareFocus = false
        if guideKey != nil { window.clear() }
        reply = .waiting
        question = Question(text: trimmed, guideKey: guideKey)
    }

    private func stop() {
        guard busy, let current = question else { return }
        if current.guideKey == nil && draft.isEmpty { draft.insert(current.text) }
        window.clear()
        hint = nil
        reply = .cancelled
    }

    private func clear() {
        hint = nil
        window.clear()
        question = nil
        reply = .waiting
        draft.clear()
        showsKeyboard = false
        hardwareFocus = false
    }
}
