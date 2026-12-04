import SwiftUI

struct HomeTaskProductivityRow: View {
    let title: String
    let emptyText: String
    let onOpen: () -> Void
    let count: Int
    let tasks: [HomeViewModel.ProductivityTask]
    let colorScheme: ColorScheme
    private let maxVisibleItems = 2
    @State private var isExpanded = false
    private static let dueFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateStyle = .medium
        f.timeStyle = .short
        return f
    }()

    var body: some View {
        let now = Date()
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingNano) {
            Button(action: onOpen) {
                HStack(spacing: SkydownLayout.stackSpacingDense) {
                    Text(title)
                        .font(.inter(.caption).weight(.semibold))
                    HomeCountBadge(count: count)
                    Image(systemName: "chevron.right")
                        .font(.caption2.weight(.bold))
                        .foregroundColor(.secondary)
                }
            }
            .buttonStyle(.plain)
            if tasks.isEmpty {
                Text(emptyText)
                    .font(.inter(.caption2))
                    .foregroundColor(.secondary)
            } else {
                let visible = isExpanded ? tasks : Array(tasks.prefix(maxVisibleItems))
                ForEach(visible) { task in
                    let highlight = task.dueAt.map { $0 > now } == true
                    HStack(alignment: .top, spacing: 6) {
                        Text("•")
                            .font(.inter(.caption2))
                        Text(taskLineText(task))
                        .font(.inter(.caption2))
                        .lineLimit(1)
                    }
                    .padding(.horizontal, 6)
                    .padding(.vertical, 4)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(
                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                            .fill(
                                highlight
                                ? AppColors.accentMystic(for: colorScheme).opacity(colorScheme == .dark ? 0.2 : 0.14)
                                : Color.clear
                            )
                    )
                }
                if tasks.count > maxVisibleItems {
                    Button {
                        isExpanded.toggle()
                    } label: {
                        let moreText = isExpanded
                            ? AppLocalized.text("home.productivity.show_less", fallback: "Show less")
                            : String(
                                format: AppLocalized.text("home.productivity.more_count", fallback: "+%d more"),
                                tasks.count - maxVisibleItems
                            )
                        Text(moreText)
                            .font(.inter(.caption2).weight(.semibold))
                            .foregroundColor(.secondary)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private func taskLineText(_ task: HomeViewModel.ProductivityTask) -> String {
        if let d = task.dueAt {
            return "\(task.title) · \(Self.dueFormatter.string(from: d))"
        }
        return task.title
    }
}

struct HomeProductivityRow: View {
    let title: String
    let emptyText: String
    let onOpen: () -> Void
    let count: Int
    let items: [String]
    private let maxVisibleItems = 2
    @State private var isExpanded = false

    var body: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingNano) {
            Button(action: onOpen) {
                HStack(spacing: SkydownLayout.stackSpacingDense) {
                    Text(title)
                        .font(.inter(.caption).weight(.semibold))
                    HomeCountBadge(count: count)
                    Image(systemName: "chevron.right")
                        .font(.caption2.weight(.bold))
                        .foregroundColor(.secondary)
                }
            }
            .buttonStyle(.plain)
            if items.isEmpty {
                Text(emptyText)
                    .font(.inter(.caption2))
                    .foregroundColor(.secondary)
            } else {
                let visibleItems = isExpanded ? items : Array(items.prefix(maxVisibleItems))
                ForEach(Array(visibleItems.enumerated()), id: \.offset) { _, text in
                    Text("• \(text)")
                        .font(.inter(.caption2))
                        .lineLimit(1)
                }
                if items.count > maxVisibleItems {
                    Button {
                        isExpanded.toggle()
                    } label: {
                        Text(
                            isExpanded
                                ? AppLocalized.text("home.productivity.show_less", fallback: "Show less")
                                : String(
                                    format: AppLocalized.text(
                                        "home.productivity.more_count",
                                        fallback: "+%d more"
                                    ),
                                    items.count - maxVisibleItems
                                )
                        )
                        .font(.inter(.caption2).weight(.semibold))
                        .foregroundColor(.secondary)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
}

struct HomeCountBadge: View {
    let count: Int

    var body: some View {
        Text("\(count)")
            .font(.inter(.caption2).weight(.bold))
            .foregroundColor(.secondary)
            .padding(.horizontal, 6)
            .padding(.vertical, 2)
            .background(
                Capsule(style: .continuous)
                    .fill(Color.secondary.opacity(0.14))
            )
    }
}
