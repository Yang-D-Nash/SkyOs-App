import SwiftUI

/// One top-level world on the SKYDOWN Deep reel. Same order and meaning as Compose `SkydownReelItem`.
struct SkydownReelItem<ID: Hashable>: Identifiable {
    let id: ID
    let title: String
}

private let skydownRecRed = Color(red: 224 / 255, green: 48 / 255, blue: 43 / 255)
/// Snappy settle for the playhead: arrives fast, no slow start. Keep aligned with Compose `SkydownReelSpring`.
private let skydownPlayheadSpring = Animation.spring(response: 0.26, dampingFraction: 0.86)

/// SKYDOWN Deep navigation: a film timeline with a playhead instead of the system tab bar.
/// Tap a world, or drag the playhead along the timeline: it follows the finger, ticks at each world
/// and cuts to the world under it on release. Plain buttons with tab semantics stay the accessible path.
struct SkydownReelNavigation<ID: Hashable>: View {
    let items: [SkydownReelItem<ID>]
    @Binding var selection: ID
    let colorScheme: ColorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var width: CGFloat = 0
    @State private var dragX: CGFloat?
    @State private var hoverIndex: Int?

    private var selectedIndex: Int { items.firstIndex { $0.id == selection } ?? 0 }
    private var slot: CGFloat { items.isEmpty ? 0 : width / CGFloat(items.count) }
    private var focusIndex: Int { hoverIndex ?? selectedIndex }
    private var playheadX: CGFloat { dragX ?? slot * (CGFloat(selectedIndex) + 0.5) }

    private func index(at x: CGFloat) -> Int {
        guard slot > 0 else { return selectedIndex }
        return min(max(Int(x / slot), 0), items.count - 1)
    }

    var body: some View {
        HStack(spacing: 0) {
            ForEach(Array(items.enumerated()), id: \.element.id) { offset, item in
                Button { selection = item.id } label: {
                    VStack(spacing: 4) {
                        Color.clear.frame(height: 22)
                        Text(item.title.uppercased())
                            .font(AppTypography.sectionEyebrow)
                            .tracking(2)
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
                            .foregroundStyle(offset == focusIndex
                                ? AppColors.text(for: colorScheme)
                                : AppColors.secondaryText(for: colorScheme))
                    }
                    .frame(maxWidth: .infinity, minHeight: 56)
                    .contentShape(Rectangle())
                }
                .buttonStyle(SkydownTactileButtonStyle())
                .accessibilityLabel(item.title)
                .accessibilityAddTraits(item.id == selection ? [.isSelected, .isButton] : .isButton)
            }
        }
        .background(alignment: .top) { ticks.frame(height: 22) }
        .overlay(alignment: .topLeading) {
            if width > 0 {
                VStack(spacing: 0) {
                    Circle().fill(skydownRecRed).frame(width: 8, height: 8)
                    Rectangle().fill(AppColors.text(for: colorScheme)).frame(width: 2, height: 16)
                }
                .scaleEffect(reduceMotion || dragX == nil ? 1 : 1.25, anchor: .top)
                .offset(x: playheadX - 4)
                .animation(reduceMotion ? nil : skydownPlayheadSpring, value: selection)
                .animation(reduceMotion ? nil : skydownPlayheadSpring, value: dragX == nil)
                .allowsHitTesting(false)
                .accessibilityHidden(true)
            }
        }
        .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { width = $0 }
        .highPriorityGesture(scrub)
        .padding(.horizontal, 12)
        .padding(.top, 6)
        .background {
            LinearGradient(stops: [.init(color: AppColors.primaryBackground(for: colorScheme).opacity(0), location: 0),
                                   .init(color: AppColors.primaryBackground(for: colorScheme), location: 0.2), // voll deckend vor den Ticks (Audit 04.12.)
                                   .init(color: AppColors.primaryBackground(for: colorScheme), location: 1)],
                           startPoint: .top, endPoint: .bottom)
                .padding(.top, -24)
                .ignoresSafeArea(edges: .bottom)
        }
    }

    /// Scrubbing the timeline. Taps never start it (10 pt threshold), so buttons keep their tap.
    private var scrub: some Gesture {
        DragGesture(minimumDistance: 10)
            .onChanged { value in
                let x = min(max(value.location.x, 0), width)
                dragX = x
                let index = index(at: x)
                if index != hoverIndex {
                    hoverIndex = index
                    #if canImport(UIKit)
                    SkydownHaptics.selection()
                    #endif
                }
            }
            .onEnded { value in
                let targetIndex = index(at: min(max(value.location.x, 0), width))
                let target = items.indices.contains(targetIndex) ? items[targetIndex].id : nil
                dragX = nil
                hoverIndex = nil
                if let target, target != selection { selection = target }
            }
    }

    private var ticks: some View {
        Canvas { context, size in
            var x: CGFloat = 12
            while x < size.width - 12 {
                context.fill(Path(CGRect(x: x, y: 7, width: 1, height: 10)),
                             with: .color(AppColors.text(for: colorScheme).opacity(0.26)))
                x += 9
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

/// Hard cut between worlds: two letterbox bars open over the new scene.
/// Skipped with reduced motion; never intercepts touches.
private struct SkydownCutTransitionModifier<Trigger: Equatable>: ViewModifier {
    let trigger: Trigger
    @State private var cover: CGFloat = 0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        content
            .overlay {
                GeometryReader { proxy in
                    // Letterbox bars (10 % each) slide out; the new scene is never fully blacked out.
                    VStack(spacing: 0) {
                        Color.black.frame(height: proxy.size.height * 0.10 * cover)
                        Spacer(minLength: 0)
                        Color.black.frame(height: proxy.size.height * 0.10 * cover)
                    }
                }
                .ignoresSafeArea()
                .allowsHitTesting(false)
                .accessibilityHidden(true)
            }
            .onChange(of: trigger) { _, _ in
                guard !reduceMotion else { return }
                var instant = Transaction()
                instant.disablesAnimations = true
                withTransaction(instant) { cover = 1 }
                DispatchQueue.main.async {
                    withAnimation(.timingCurve(0.7, 0, 0.2, 1, duration: 0.55)) { cover = 0 }
                }
            }
    }
}

extension View {
    func skydownCutTransition<Trigger: Equatable>(trigger: Trigger) -> some View {
        modifier(SkydownCutTransitionModifier(trigger: trigger))
    }
}
