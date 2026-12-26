import SwiftUI
import WebKit

struct YouTubeResumeSurface: UIViewRepresentable {
    let videoID: String
    let session: YouTubePlaybackSession
    let commands: YouTubeResumeCommands
    var onLoadError: ((String?) -> Void)? = nil
    var onLoadingChange: ((Bool) -> Void)? = nil
    var mediaIsVisible = true
    var externalOpener: ((URL) -> Void)? = nil

    func makeCoordinator() -> YouTubeResumeCoordinator {
        .init(videoID: videoID, session: session, commands: commands, externalOpener: externalOpener)
    }

    func makeUIView(context: Context) -> WKWebView {
        let configuration = WKWebViewConfiguration()
        configuration.allowsInlineMediaPlayback = true
        configuration.mediaTypesRequiringUserActionForPlayback = .all
        configuration.defaultWebpagePreferences.allowsContentJavaScript = true
        configuration.preferences.javaScriptCanOpenWindowsAutomatically = false
        configuration.websiteDataStore = .nonPersistent()
        configuration.userContentController.add(YouTubeResumeWeakHandler(context.coordinator), name: "skydownYouTube")
        let view = WKWebView(frame: .zero, configuration: configuration)
        view.isOpaque = false; view.backgroundColor = .black
        view.scrollView.backgroundColor = .black
        view.scrollView.isScrollEnabled = false
        view.scrollView.contentInsetAdjustmentBehavior = .never
        context.coordinator.attach(view)
        return view
    }

    func updateUIView(_ webView: WKWebView, context: Context) {
        context.coordinator.onLoadError = onLoadError
        context.coordinator.onLoadingChange = onLoadingChange
        context.coordinator.setVisible(mediaIsVisible)
    }

    static func dismantleUIView(_ webView: WKWebView, coordinator: YouTubeResumeCoordinator) { coordinator.dismantle(webView) }
}

/// Inline/Home YouTube routes use the same RAM owner, never the unrestricted generic web surface.
struct YouTubeResumePlayer: View {
    let videoID: String
    @ObservedObject var session: YouTubePlaybackSession
    var onLoadError: ((String?) -> Void)? = nil
    var onLoadingChange: ((Bool) -> Void)? = nil
    var mediaIsVisible = true
    @StateObject private var commands = YouTubeResumeCommands()
    @State private var attempt = UUID()
    @State private var loadError: String?
    @State private var isLoading = true
    @State private var isPresented = false
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        let expectedAttempt = attempt
        let expectedAccount = session.accountRevision
        YouTubeResumeSurface(videoID: videoID, session: session, commands: commands,
            onLoadError: {
                guard attempt == expectedAttempt, session.accountRevision == expectedAccount else { return }
                loadError = $0; onLoadError?($0)
            },
            onLoadingChange: {
                guard attempt == expectedAttempt, session.accountRevision == expectedAccount else { return }
                isLoading = $0; onLoadingChange?($0)
            },
            mediaIsVisible: mediaIsVisible && isPresented && scenePhase == .active)
            .id(videoID + attempt.uuidString + String(session.accountRevision))
            .overlay {
                if mediaIsVisible && onLoadError == nil {
                    if let loadError {
                        VStack(spacing: 8) {
                            Text(loadError).font(.inter(.caption)).multilineTextAlignment(.center)
                            Button(AppLocalized.text("videohub.youtube.reload", fallback: "Player neu laden")) {
                                commands.finish {
                                    guard attempt == expectedAttempt, session.accountRevision == expectedAccount else { return }
                                    self.loadError = nil; isLoading = true; attempt = UUID()
                                }
                            }.frame(minHeight: 44)
                        }.foregroundStyle(.white).padding(12).background(.black.opacity(0.85))
                    } else if isLoading {
                        ProgressView().tint(.white)
                            .accessibilityLabel(AppLocalized.text("videohub.youtube.loading", fallback: "Loading player…"))
                    }
                }
            }
            .onAppear { isPresented = true }
            .onDisappear { isPresented = false; commands.captureAndPause() }
            .onChange(of: session.accountRevision) { _, _ in
                loadError = nil; isLoading = true; attempt = UUID()
            }
    }
}
