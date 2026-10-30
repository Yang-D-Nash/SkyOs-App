import SwiftUI

/// Optional local guide. No account access, permissions, analytics or model calls.
struct AppQuickStartEntry: View {
    @State private var show = false
    var body: some View {
        Button { show = true } label: { Label("App kennenlernen", systemImage: "sparkles.rectangle.stack") }
            .frame(minHeight: 44)
            .sheet(isPresented: $show) { AppQuickStartView() }
    }
}

struct AppQuickStartView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var page = 0
    private var entries: [AppFAQEntry] {
        AppFAQCatalog.quickStartIDs.compactMap { id in AppFAQCatalog.entries.first { $0.id == id } }
    }
    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 20) {
                if !entries.isEmpty {
                    Text("\(page + 1) von \(entries.count) · \(entries[page].category)").font(.subheadline).foregroundStyle(.secondary)
                    ProgressView(value: Double(page + 1), total: Double(entries.count))
                        .accessibilityLabel("Fortschritt").accessibilityValue("Schritt \(page + 1) von \(entries.count)")
                    ScrollView {
                        VStack(alignment: .leading, spacing: 20) {
                            Image(systemName: "sparkles").font(.largeTitle).foregroundStyle(.tint).accessibilityHidden(true)
                            Text(entries[page].question).font(.largeTitle.bold()).accessibilityAddTraits(.isHeader)
                            Text(entries[page].answer).font(.body).textSelection(.enabled)
                        }.frame(maxWidth: .infinity, alignment: .leading).id(page)
                            .transition(.opacity)
                    }.animation(reduceMotion ? nil : .easeInOut(duration: 0.2), value: page)
                    Text("Optional, jederzeit erneut aufrufbar. Keine KI-Anfrage und kein Kauf durch diese Tour.")
                        .font(.caption).foregroundStyle(.secondary)
                    HStack {
                        Button("Zurück") { page -= 1 }.disabled(page == 0)
                        Spacer()
                        Button(page == entries.count - 1 ? "Fertig" : "Weiter") {
                            if page == entries.count - 1 { dismiss() } else { page += 1 }
                        }.buttonStyle(.borderedProminent)
                    }.frame(minHeight: 44)
                }
            }.padding(24)
                .navigationTitle("Deine Welt. Dein Einstieg.").navigationBarTitleDisplayMode(.inline)
                .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Schließen") { dismiss() } } }
        }
    }
}
