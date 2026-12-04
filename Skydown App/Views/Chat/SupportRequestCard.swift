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
    @State private var showsDetails = false
    @Environment(\.colorScheme) private var scheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(item.title).font(AppTypography.sectionHeadline).fixedSize(horizontal: false, vertical: true)
            Label(item.statusLabel, systemImage: item.status == "closed" ? "checkmark.circle" : "clock")
                .font(AppTypography.bodyCaption).foregroundStyle(AppColors.secondaryText(for: scheme))
            if item.liveRequested { Text("Live-Unterstützung angefragt · noch keine Verbindungszusage").font(.inter(.caption)).foregroundStyle(.secondary) }
            Text(item.createdAt, style: .date).font(.inter(.caption)).foregroundStyle(.secondary)
            DisclosureGroup("Anliegen anzeigen", isExpanded: $showsDetails.animation(reduceMotion ? nil : SkydownMotion.statusTransition)) {
                Text(item.body).font(AppTypography.body).textSelection(.enabled).fixedSize(horizontal: false, vertical: true)
            }
            .frame(minHeight: SkydownActionTokens.minimumTarget)
            SkydownBrandActionButton(title: "Unterhaltung öffnen", systemImage: "bubble.left.and.bubble.right",
                accent: AppColors.accent(for: scheme), colorScheme: scheme, isEnabled: !busy, action: onOpen)
            if queue && SupportRequestActions.canManage(status: item.status) {
                DisclosureGroup(isExpanded: $showsAssignment.animation(reduceMotion ? nil : SkydownMotion.statusTransition)) {
                    Button("Mir zuweisen") { onAssign(nil) }
                    SkydownTextInput(title: "Supportkonto-ID", text: $target, colorScheme: scheme, placeholder: "Supportkonto-ID",
                        keyboardType: .asciiCapable, capitalization: .never, showsKeyboardDone: false)
                        .autocorrectionDisabled()
                    Button("Diesem Supportkonto zuweisen") { onAssign(target.trimmingCharacters(in: .whitespacesAndNewlines)) }
                        .disabled(target.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                } label: { Label("Zuweisung bearbeiten", systemImage: "person.badge.key").frame(minHeight: SkydownActionTokens.minimumTarget) }
            }
            if (queue || assigned) && item.status == "assigned" { Button("Bearbeitung übernehmen", action: onTake).frame(minHeight: SkydownActionTokens.minimumTarget) }
            if SupportRequestActions.canManage(status: item.status) {
                Button("Anfrage schließen", role: .destructive, action: onClose).frame(minHeight: SkydownActionTokens.minimumTarget)
            }
        }
        .padding(16).skydownPanelSurface(colorScheme: scheme, accent: AppColors.accent(for: scheme), cornerRadius: SkydownLayout.elevatedPanelRadius, appearance: .quiet)
        .buttonStyle(.borderless)
        .disabled(busy)
    }
}
