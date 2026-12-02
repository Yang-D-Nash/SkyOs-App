import SwiftUI

/// One top-level world on the SKYDOWN Deep reel. Same order and meaning as Compose `SkydownReelItem`.
struct SkydownReelItem<ID: Hashable>: Identifiable {
    let id: ID
    let title: String
}

private let skydownRecRed = Color(red: 224 / 255, green: 48 / 255, blue: 43 / 255)
private let skydownCutCurve = Animation.timingCurve(0.7, 0, 0.2, 1, duration: 0.5)

/// SKYDOWN Deep navigation: a film timeline with a playhead instead of the system tab bar.
/// Plain buttons with tab semantics; the playhead only shows where you are.
struct SkydownReelNavigation<ID: Hashable>: View {
    let items: [SkydownReelItem<ID>]
    @Binding var selection: ID
    let colorScheme: ColorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Namespace private var playhead

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 0) {
                ForEach(items) { item in
                    Button { selection = item.id } label: {
                        VStack(spacing: 4) {
                            ZStack(alignment: .top) {
                                Color.clear.frame(height: 22)
                                if item.id == selection {
                                    VStack(spacing: 0) {
                                        Circle().fill(skydownRecRed).frame(width: 8, height: 8)
                                        Rectangle().fill(AppColors.text(for: colorScheme)).frame(width: 2, height: 16)
                                    }
                                    .matchedGeometryEffect(id: "reel.playhead", in: playhead)
                                }
                            }
                            Text(item.title.uppercased())
                                .font(AppTypography.sectionEyebrow)
                                .tracking(2)
                                .lineLimit(1)
                                .minimumScaleFactor(0.8)
                                .foregroundStyle(item.id == selection
                                    ? AppColors.text(for: colorScheme)
                                    : AppColors.secondaryText(for: colorScheme))
                        }
                        .frame(maxWidth: .infinity, minHeight: 56)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(item.title)
                    .accessibilityAddTraits(item.id == selection ? [.isSelected, .isButton] : .isButton)
                }
            }
            .background(alignment: .top) { ticks.frame(height: 22) }
        }
        .padding(.horizontal, 12)
        .padding(.top, 6)
        .background {
            LinearGradient(colors: [.clear, AppColors.primaryBackground(for: colorScheme).opacity(0.94),
                                    AppColors.primaryBackground(for: colorScheme)],
                           startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea(edges: .bottom)
        }
        .animation(reduceMotion ? nil : skydownCutCurve, value: selection)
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
