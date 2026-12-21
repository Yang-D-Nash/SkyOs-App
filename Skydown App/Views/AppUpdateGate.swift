import SwiftUI

struct AppUpdateGate<Content: View>: View {
    @EnvironmentObject private var flags: FeatureFlagsService
    @Environment(\.scenePhase) private var scenePhase
    @ViewBuilder let content: () -> Content

    var body: some View {
        Group {
            if flags.requiresAppUpdate {
                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Update erforderlich").font(AppTypography.workspaceTitle)
                            .accessibilityAddTraits(.isHeader)
                        Text("Installiere die aktuelle Version von Skydown, um weiterzumachen.")
                        if let url = URL(string: "https://apps.apple.com/de/app/skydown/id6761268946") {
                            Link("App Store öffnen", destination: url).buttonStyle(.borderedProminent)
                        }
                        Button("Erneut prüfen") { Task { await flags.refresh() } }
                    }.padding(24)
                    .frame(maxWidth: 480, alignment: .leading)
                }
            } else {
                content()
            }
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { Task { await flags.refresh() } }
        }
    }
}
