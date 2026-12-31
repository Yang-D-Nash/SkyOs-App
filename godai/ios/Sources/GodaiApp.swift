import SwiftUI

@main
struct GodaiApp: App {
    var body: some Scene {
        WindowGroup {
            GodaiWindow()
        }
    }
}

private struct GodaiWindow: View {
    @Environment(\.scenePhase) private var phase
    @Environment(\.isSceneCaptured) private var captured
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        let palette = GodaiPalette(scheme)
        ZStack {
            palette.ink.ignoresSafeArea()
            // Removing the entire session also drops draft, reply, keyboard and task state.
            if phase == .active && !captured {
                GodaiScreen()
                    .privacySensitive()
                    .textSelection(.disabled)
                    .writingToolsBehavior(.disabled)
                    .transition(.identity)
            } else {
                VStack(spacing: 20) {
                    GodaiEclipse().frame(width: 108, height: 108)
                    GodaiPrivacyPill()
                }
                .padding()
                .accessibilityLabel(String(localized: "godai.local.privacy"))
                .transition(.identity)
            }
        }
        .tint(palette.brass)
        .foregroundStyle(palette.text)
    }
}
