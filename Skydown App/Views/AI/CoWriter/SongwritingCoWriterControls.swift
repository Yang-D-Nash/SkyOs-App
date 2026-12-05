import PhotosUI
import SwiftUI

/// Modus-Leiste: ausgewählter Modus als getönte Kapsel, die übrigen als ruhiger Text – keine Rahmen.
struct CoWriterModeRail: View {
    @Binding var mode: CoWriterMode
    let colorScheme: ColorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Namespace private var selection

    var body: some View {
        ScrollView(.horizontal) {
            HStack(spacing: SkydownLayout.stackSpacingDense) {
                ForEach(CoWriterMode.allCases) { item in
                    let isSelected = item == mode
                    Button {
                        withAnimation(reduceMotion ? nil : .spring(response: 0.32, dampingFraction: 0.86)) { mode = item }
                    } label: {
                        Label(item.title, systemImage: item.systemImage)
                            .font(.inter(.subheadline).weight(isSelected ? .semibold : .regular))
                            .lineLimit(1)
                            .padding(.horizontal, 14)
                            .frame(minHeight: SkydownLayout.minimumTouchTarget)
                            .foregroundStyle(isSelected ? AppColors.text(for: colorScheme) : AppColors.secondaryText(for: colorScheme))
                            .background {
                                if isSelected {
                                    Capsule().fill(AppColors.accent(for: colorScheme).opacity(0.22))
                                        .matchedGeometryEffect(id: "mode", in: selection)
                                }
                            }
                            .contentShape(Capsule())
                    }
                    .buttonStyle(SkydownTactileButtonStyle())
                    .sensoryFeedback(.selection, trigger: isSelected)
                    .accessibilityAddTraits(isSelected ? .isSelected : [])
                }
            }
            .padding(.horizontal, SkydownLayout.screenHorizontalPadding)
        }
        .scrollIndicators(.hidden)
        .padding(.horizontal, -SkydownLayout.screenHorizontalPadding)
    }
}

/// BPM und Bars für Strophe/Hook – zwei kompakte Zähler in einer Zeile.
struct CoWriterBeatRow: View {
    @Binding var bpm: Int
    @Binding var bars: Int
    let colorScheme: ColorScheme

    var body: some View {
        HStack(spacing: SkydownLayout.sectionSpacing) {
            counter(title: "BPM", value: $bpm, range: 50...220, step: 2)
            counter(title: "Bars", value: $bars, range: 2...64, step: 2)
        }
    }

    private func counter(title: String, value: Binding<Int>, range: ClosedRange<Int>, step: Int) -> some View {
        Stepper(value: value, in: range, step: step) {
            HStack(spacing: SkydownLayout.stackSpacingDense) {
                Text(title).font(.inter(.caption).weight(.semibold)).foregroundStyle(AppColors.secondaryText(for: colorScheme))
                Text("\(value.wrappedValue)").font(.inter(.body).monospacedDigit().weight(.semibold))
                    .foregroundStyle(AppColors.text(for: colorScheme))
                    .contentTransition(.numericText())
            }
            .lineLimit(1)
        }
        .sensoryFeedback(.selection, trigger: value.wrappedValue)
    }
}

/// Material: Foto/Video aus der Mediathek, Sprachmemo aus Dateien, Notizen als Text. Anhänge als Zeilen
/// mit Symbol und Entfernen – ohne Kästen.
struct CoWriterMaterialSection: View {
    @ObservedObject var model: SongwritingCoWriterViewModel
    let colorScheme: ColorScheme
    @State private var photoItems: [PhotosPickerItem] = []
    @State private var importsAudio = false
    @State private var showsNotes = false

    var body: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingLoft) {
            // Premium-Audit 04.12.: nie „Foto o…“/„Sprac…“ – volle Namen, sonst kurze, sonst untereinander.
            ViewThatFits(in: .horizontal) {
                HStack(spacing: SkydownLayout.stackSpacingSnug) { materialActions(short: false) }
                HStack(spacing: SkydownLayout.stackSpacingSnug) { materialActions(short: true) }
                VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingSnug) { materialActions(short: false) }
            }
            .disabled(model.isBusy)

            if showsNotes || !model.notes.isEmpty {
                TextField(AppLocalized.text("ai.songwriting_co_writer_controls.notes_thoughts_keywords", fallback: "Notizen, Gedanken, Stichworte …"), text: $model.notes, axis: .vertical)
                    .lineLimit(3...8)
                    .padding(12)
                    .background(AppColors.secondaryBackground(for: colorScheme).opacity(0.7),
                                in: RoundedRectangle(cornerRadius: SkydownLayout.buttonCornerRadius, style: .continuous))
                    .accessibilityLabel(AppLocalized.text("notes.title", fallback: "Notizen"))
            }

            ForEach(model.media) { item in
                HStack(spacing: SkydownLayout.stackSpacingSnug) {
                    Image(systemName: item.kind == .audio ? "waveform" : (item.source == .video ? "film" : "photo"))
                        .foregroundStyle(AppColors.accent(for: colorScheme))
                        .frame(width: 22)
                    Text(item.label).font(.inter(.subheadline)).lineLimit(1)
                        .foregroundStyle(AppColors.text(for: colorScheme))
                    Spacer(minLength: 8)
                    Button { withAnimation(.snappy) { model.remove(item) } } label: {
                        Image(systemName: "xmark").font(.caption.weight(.bold))
                            .frame(width: SkydownLayout.minimumTouchTarget, height: SkydownLayout.minimumTouchTarget)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(SkydownTactileButtonStyle())
                    .foregroundStyle(AppColors.secondaryText(for: colorScheme))
                    .accessibilityLabel(AppLocalized.format("ai.songwriting_co_writer_controls.remove", fallback: "%@ entfernen", "\(item.label)"))
                }
                .transition(.opacity.combined(with: .move(edge: .leading)))
            }

            if model.phase == .preparing {
                Label(AppLocalized.text("ai.songwriting_co_writer_controls.preparing_material", fallback: "Material wird vorbereitet …"), systemImage: "hourglass")
                    .font(.inter(.footnote)).foregroundStyle(AppColors.secondaryText(for: colorScheme))
            }
            if let notice = model.attachmentNotice {
                Text(notice).font(.inter(.footnote)).foregroundStyle(AppColors.secondaryText(for: colorScheme))
            }
        }
        .onChange(of: photoItems) { _, items in
            guard !items.isEmpty else { return }
            model.addPhotos(items)
            photoItems = []
        }
        .fileImporter(isPresented: $importsAudio, allowedContentTypes: [.audio, .mpeg4Audio, .mp3, .wav]) { result in
            if case let .success(url) = result { model.addAudio(url) }
        }
    }

    @ViewBuilder
    private func materialActions(short: Bool) -> some View {
        PhotosPicker(selection: $photoItems, maxSelectionCount: SongwritingCoWriterViewModel.maxImages,
                     matching: .any(of: [.images, .videos])) {
            pill(short ? "Medien" : "Foto oder Video", systemImage: "photo.on.rectangle")
        }
        .buttonStyle(SkydownTactileButtonStyle())
        .accessibilityLabel(AppLocalized.text("ai.songwriting_co_writer_controls.photo_or_video", fallback: "Foto oder Video"))
        Button { importsAudio = true } label: { pill(short ? "Memo" : "Sprachmemo", systemImage: "waveform") }
            .buttonStyle(SkydownTactileButtonStyle())
            .accessibilityLabel(AppLocalized.text("ai.songwriting_co_writer_controls.voice_memo", fallback: "Sprachmemo"))
        Button { withAnimation(.snappy) { showsNotes.toggle() } } label: {
            pill("Notizen", systemImage: showsNotes ? "note.text.badge.plus" : "note.text")
        }
        .buttonStyle(SkydownTactileButtonStyle())
    }

    private func pill(_ title: String, systemImage: String) -> some View {
        Label(title, systemImage: systemImage)
            .font(.inter(.subheadline).weight(.semibold))
            .lineLimit(1).fixedSize()
            .padding(.horizontal, 14)
            .frame(minHeight: SkydownLayout.minimumTouchTarget)
            .foregroundStyle(AppColors.text(for: colorScheme))
            .background(AppColors.secondaryBackground(for: colorScheme).opacity(0.75), in: Capsule())
            .contentShape(Capsule())
    }
}
