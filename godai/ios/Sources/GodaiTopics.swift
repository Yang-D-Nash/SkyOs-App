import SwiftUI

struct GodaiTopics: View {
    let session: GodaiSession
    @Environment(\.colorScheme) private var scheme
    private var palette: GodaiPalette { GodaiPalette(scheme) }

    var body: some View {
        VStack(spacing: 16) {
            GodaiFlow(spacing: 8) {
                topic("SKYDOWN", "sparkles", "#skydown")
                topic(String(localized: "godai.local.music_video"), "music.note", "#music_video")
                topic(String(localized: "godai.local.films"), "film", "#films")
                topic(String(localized: "godai.local.prices"), "tag", "#prices")
                topic(String(localized: "godai.local.services"), "square.grid.2x2", "#services")
            }
            GodaiFlow(spacing: 14) {
                example(String(localized: "godai.local.calculate"), "function", "18 * (42 + 8)")
                example(String(localized: "godai.local.count"), "textformat.123", "#count ")
            }
        }
        .buttonStyle(.plain)
    }

    private func topic(_ name: String, _ symbol: String, _ query: String) -> some View {
        Button { session.ask(query, showing: name) } label: {
            HStack(spacing: 7) {
                Image(systemName: symbol).foregroundStyle(palette.brass).accessibilityHidden(true)
                Text(verbatim: name)
            }
            .font(.subheadline.weight(.medium))
            .padding(.horizontal, 15)
            .padding(.vertical, 7)
            .frame(minHeight: 44)
            .background(palette.surface.opacity(0.7), in: Capsule())
            .overlay(Capsule().stroke(palette.edge))
            .contentShape(Capsule())
        }
    }

    private func example(_ name: String, _ symbol: String, _ query: String) -> some View {
        Button { session.prefill(query) } label: {
            Label(name, systemImage: symbol)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(palette.brass)
                .frame(minHeight: 44)
                .contentShape(Rectangle())
        }
        .accessibilityHint(Text(verbatim: query))
        .disabled(!session.draft.isEmpty)
        .opacity(session.draft.isEmpty ? 1 : 0.55)
    }
}

/// Center each line independently; translated labels and large type may use more lines.
private struct GodaiFlow: Layout {
    let spacing: CGFloat

    private struct Line {
        var items: [(LayoutSubview, CGSize)] = []
        var width: CGFloat = 0
        var height: CGFloat = 0
    }

    private func lines(in width: CGFloat, _ subviews: Subviews) -> [Line] {
        var rows: [Line] = []
        var line = Line()
        for view in subviews {
            let ideal = view.sizeThatFits(.unspecified)
            let size = ideal.width > width ? view.sizeThatFits(.init(width: width, height: nil)) : ideal
            if !line.items.isEmpty && line.width + spacing + size.width > width {
                rows.append(line)
                line = Line()
            }
            if !line.items.isEmpty { line.width += spacing }
            line.width += size.width
            line.height = max(line.height, size.height)
            line.items.append((view, size))
        }
        if !line.items.isEmpty { rows.append(line) }
        return rows
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let rows = lines(in: proposal.width ?? .infinity, subviews)
        let gaps = CGFloat(max(0, rows.count - 1)) * spacing
        return CGSize(width: proposal.width ?? rows.map(\.width).max() ?? 0,
                      height: rows.reduce(gaps) { $0 + $1.height })
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var y = bounds.minY
        for line in lines(in: bounds.width, subviews) {
            var x = bounds.midX - line.width / 2
            for (item, size) in line.items {
                item.place(at: CGPoint(x: x, y: y + (line.height - size.height) / 2),
                           anchor: .topLeading, proposal: ProposedViewSize(size))
                x += size.width + spacing
            }
            y += line.height + spacing
        }
    }
}
