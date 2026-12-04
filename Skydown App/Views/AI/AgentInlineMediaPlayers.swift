import AVKit
import SwiftUI

struct AgentInlineVideoPlayer: View {
    let url: URL
    @EnvironmentObject private var services: AppServices
    @StateObject private var playback = AgentMediaPlaybackSession()

    var body: some View {
        VideoPlayer(player: playback.player)
            .background(Color.black)
            .onAppear { playback.prepare(url: url, epoch: services.authManager.currentSessionIdentity) }
            .onChange(of: url) { _, url in playback.prepare(url: url, epoch: services.authManager.currentSessionIdentity) }
            .onReceive(services.authManager.sessionIdentityChanges) { playback.observeAccount($0.epoch) }
            .onDisappear { playback.pause() }
    }
}

struct AgentInlineAudioPlayer: View {
    let url: URL
    let title: String
    let colorScheme: ColorScheme
    @EnvironmentObject private var services: AppServices
    @StateObject private var playback = AgentMediaPlaybackSession()

    var body: some View {
        HStack(spacing: SkydownLayout.stackSpacingCompact) {
            SkydownPremiumIconAction(
                systemImage: playback.isPlaying ? "pause.fill" : "play.fill",
                tint: AppColors.accentMystic(for: colorScheme), colorScheme: colorScheme,
                isSelected: playback.isPlaying, size: SkydownLayout.iconActionSurfaceSize, iconSize: 16,
                accessibilityLabel: playback.isPlaying
                    ? AppLocalized.text("agent.audio.pause", fallback: "Pause audio")
                    : AppLocalized.text("agent.audio.play", fallback: "Play audio")
            ) { playback.toggle(epoch: services.authManager.currentSessionIdentity) }
            VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingTick) {
                Text(title).font(.inter(.subheadline).weight(.bold))
                    .foregroundColor(AppColors.text(for: colorScheme)).lineLimit(1)
                Text(AppLocalized.text("agent.audio.player", fallback: "Audio player"))
                    .font(.inter(.caption).weight(.semibold)).foregroundColor(AppColors.secondaryText(for: colorScheme))
            }
            Spacer(minLength: 0)
        }
        .padding(10)
        .background(LinearGradient(colors: [AppColors.cardBackground(for: colorScheme).opacity(0.86),
            AppColors.accentMystic(for: colorScheme).opacity(colorScheme == .dark ? 0.10 : 0.06)],
            startPoint: .topLeading, endPoint: .bottomTrailing))
        .clipShape(RoundedRectangle(cornerRadius: SkydownLayout.messageBubbleRadius, style: .continuous))
        .onAppear { playback.prepare(url: url, epoch: services.authManager.currentSessionIdentity) }
        .onChange(of: url) { _, url in playback.prepare(url: url, epoch: services.authManager.currentSessionIdentity) }
        .onReceive(services.authManager.sessionIdentityChanges) { playback.observeAccount($0.epoch) }
        .onDisappear { playback.pause() }
    }
}
