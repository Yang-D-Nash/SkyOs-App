import SwiftUI

/// Assignment drafts belong to this stable ticket identity, not every row in the inbox.
struct SupportRequestCard: View {
    let item: SupportRequestItem
    let queue: Bool
    let assigned: Bool
    let busy: Bool
    let onAssign: (String?) -> Void
    let onTake: () -> Void
    let onClose: () -> Void
    let onOpen: () -> Void
    @State private var target = ""
    @State private var showsAssignment = false
    @Environment(\.colorScheme) private var scheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(item.title).font(.headline).fixedSize(horizontal: false, vertical: true)
            Text(item.body).font(.subheadline).lineLimit(3)
            Label(item.statusLabel, systemImage: item.status == "closed" ? "checkmark.circle" : "clock")
                .font(.caption.weight(.semibold)).foregroundStyle(AppColors.accent(for: scheme))
            if item.liveRequested { Text("Live-Unterstützung angefragt · noch keine Verbindungszusage").font(.caption).foregroundStyle(.secondary) }
            Text(item.createdAt, style: .date).font(.caption).foregroundStyle(.secondary)
            SkydownBrandActionButton(title: "Unterhaltung öffnen", systemImage: "bubble.left.and.bubble.right",
                accent: AppColors.accent(for: scheme), colorScheme: scheme, isEnabled: !busy, action: onOpen)
            if queue && item.status != "closed" {
                DisclosureGroup(isExpanded: $showsAssignment.animation(reduceMotion ? nil : SkydownMotion.statusTransition)) {
                    Button("Mir zuweisen") { onAssign(nil) }
                    SkydownTextInput(title: "Supportkonto-ID", text: $target, colorScheme: scheme, placeholder: "Supportkonto-ID",
                        keyboardType: .asciiCapable, capitalization: .never, showsKeyboardDone: false)
                        .autocorrectionDisabled()
                    Button("Diesem Supportkonto zuweisen") { onAssign(target.trimmingCharacters(in: .whitespacesAndNewlines)) }
                        .disabled(target.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                } label: { Label("Zuweisung bearbeiten", systemImage: "person.badge.key").frame(minHeight: 44) }
            }
            if (queue || assigned) && item.status == "assigned" { Button("Bearbeitung übernehmen", action: onTake).frame(minHeight: 44) }
            if item.status != "closed" {
                Button("Anfrage schließen", role: .destructive, action: onClose).frame(minHeight: 44)
            }
        }
        .padding(16).skydownPanelSurface(colorScheme: scheme, accent: AppColors.accent(for: scheme), cornerRadius: SkydownLayout.elevatedPanelRadius, appearance: .quiet)
        .buttonStyle(.borderless)
        .disabled(busy)
    }
}
