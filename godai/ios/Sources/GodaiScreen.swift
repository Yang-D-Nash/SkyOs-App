import SwiftUI

struct GodaiScreen: View {
    @State private var session = GodaiSession()
    @Environment(\.colorScheme) private var scheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @ScaledMetric(relativeTo: .largeTitle) private var titleSize: CGFloat = 66
    private var palette: GodaiPalette { GodaiPalette(scheme) }

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 12) {
                GodaiPrivacyPill()
                Spacer()
                if session.busy {
                    Button(action: session.stop) {
                        Image(systemName: "stop.circle.fill").font(.title2)
                            .frame(width: 44, height: 44)
                    }
                    .accessibilityLabel(String(localized: "godai.local.stop"))
                }
                Button(action: session.clear) {
                    Image(systemName: "trash")
                        .frame(width: 44, height: 44)
                        .contentShape(Rectangle())
                }
                .disabled(session.empty)
                .accessibilityLabel(String(localized: "godai.local.clear"))
            }
            .padding(.horizontal, 20)
            .padding(.top, 6)

            GeometryReader { bounds in
                ScrollViewReader { reader in
                    ScrollView {
                        VStack(spacing: 24) {
                            if let question = session.question {
                                reply(to: question)
                            } else {
                                Spacer(minLength: 0)
                                welcome
                            }
                            GodaiTopics(session: session)
                                .disabled(session.busy)
                                .opacity(session.busy ? 0.55 : 1)
                            Spacer(minLength: 0)
                            GodaiComposer(session: session).id("composer")
                        }
                        .padding(.horizontal, 20)
                        .padding(.vertical, 16)
                        .frame(minHeight: bounds.size.height)
                        .id("top")
                    }
                    .scrollBounceBehavior(.basedOnSize)
                    .onChange(of: session.keypadVisible) { _, visible in
                        if visible {
                            withAnimation(reduceMotion ? nil : .easeOut(duration: 0.18)) {
                                reader.scrollTo("composer", anchor: .bottom)
                            }
                        }
                    }
                    .onChange(of: session.question?.id) { _, _ in
                        reader.scrollTo("top", anchor: .top)
                    }
                }
            }
        }
        .frame(maxWidth: 680)
        .onDisappear(perform: session.clear)
        #if GODAI_GGUF
        .task(id: session.busy || session.draft.text.first?.isLetter == true) {
            if !session.busy && session.draft.text.first?.isLetter == true { await GodaiGGUF.prepareChi() }
        }
        #endif
        .task(id: session.busy ? session.question?.id : nil) { [request = session.question] in
            if let request { await session.respond(to: request) }
        }
    }

    private var welcome: some View {
        VStack(spacing: 15) {
            GodaiEclipse()
                .frame(width: 112, height: 112)
                .background {
                    RadialGradient(colors: [palette.brass.opacity(0.13), .clear],
                                   center: .center, startRadius: 0, endRadius: 151)
                        .frame(width: 302, height: 302)
                }
            Text(String(localized: "godai.local.title"))
                .font(.system(size: titleSize, weight: .regular, design: .serif))
                .tracking(-1.5)
                .lineLimit(1)
                .minimumScaleFactor(0.55)
                .accessibilityAddTraits(.isHeader)
            availability
            Text(String(localized: "godai.local.private_hint"))
                .font(.callout)
                .foregroundStyle(palette.muted)
                .frame(maxWidth: 420)
        }
        .multilineTextAlignment(.center)
    }

    private var availability: some View {
        let ready = GodaiDeviceModel.isAvailable
        return Text(ready ? String(localized: "godai.local.ready") : String(localized: "godai.local.limited"))
            .font(.subheadline.weight(.medium))
            .foregroundStyle(palette.brass)
    }

    private func reply(to question: GodaiSession.Question) -> some View {
        VStack(alignment: .leading, spacing: 22) {
            HStack(spacing: 12) {
                GodaiEclipse().frame(width: 48, height: 48)
                Text(String(localized: "godai.local.title"))
                    .font(.system(.largeTitle, design: .serif))
                    .accessibilityAddTraits(.isHeader)
            }
            Text(verbatim: question.display)
                .font(.headline)
                .foregroundStyle(palette.brass)
                .padding(.horizontal, 18)
                .padding(.vertical, 14)
                .background(palette.brass.opacity(0.09), in: RoundedRectangle(cornerRadius: 22))
                .frame(maxWidth: .infinity, alignment: .trailing)
            if session.reply.showsModelNotice {
                Label(session.reply.modelNotice, systemImage: "sparkles")
                    .font(.footnote.weight(.medium))
                    .foregroundStyle(palette.brass)
            }
            if let answer = session.reply.text {
                Text(verbatim: answer)
                    .font(.body)
                    .lineSpacing(5)
                    .fixedSize(horizontal: false, vertical: true)
            } else {
                ProgressView(session.reply.showsModelNotice
                             ? String(localized: "godai.local.model_start")
                             : String(localized: "godai.local.loading"))
                    .frame(maxWidth: .infinity)
            }
        }
        .padding(.vertical, 12)
    }
}
