import SwiftUI
import UIKit

/// Mikrofon im KI-Composer (wie bei ChatGPT, Claude, Gemini): tippen, sprechen, Text erscheint live im Entwurf.
/// Während der Aufnahme zeigt ein ruhiger Pegel aus drei Strichen die echte Lautstärke – keine Endlosanimation.
struct AIDictationButton: View {
    @ObservedObject var dictation: AIDictationController
    let colorScheme: ColorScheme
    let isDisabled: Bool
    let onToggle: () -> Void
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.openURL) private var openURL

    private var isActive: Bool { dictation.isListening || dictation.isStarting }

    var body: some View {
        Button(action: onToggle) {
            ZStack {
                if dictation.isListening {
                    levelBars
                        .transition(.opacity)
                } else {
                    Image(systemName: "mic")
                        .font(.body.weight(.semibold))
                        .opacity(dictation.isStarting ? 0.5 : 1)
                        .transition(.opacity)
                }
            }
            .frame(minWidth: SkydownLayout.minimumTouchTarget, minHeight: SkydownLayout.minimumTouchTarget)
            .contentShape(Rectangle())
        }
        .buttonStyle(SkydownTactileButtonStyle())
        .foregroundColor(AppColors.accent(for: colorScheme))
        .disabled(isDisabled && !isActive)
        .opacity(isDisabled && !isActive ? 0.45 : 1)
        .animation(reduceMotion ? nil : .spring(response: 0.3, dampingFraction: 0.8), value: dictation.isListening)
        .sensoryFeedback(.impact(weight: .medium), trigger: dictation.isListening)
        .accessibilityLabel(dictation.isListening
            ? AppLocalized.text("ai.dictation.stop.a11y", fallback: "Stop dictation")
            : AppLocalized.text("ai.dictation.start.a11y", fallback: "Dictate message"))
        .accessibilityIdentifier("ai.composer.dictation")
        .alert(failureTitle, isPresented: failureBinding) {
            if dictation.failure == .permissionDenied {
                Button(AppLocalized.text("ai.dictation.open_settings", fallback: "Open Settings")) {
                    if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
                }
            }
            Button(AppLocalized.text("common.close", fallback: "Close"), role: .cancel) {}
        } message: {
            Text(failureMessage)
        }
    }

    /// Drei Striche, deren Höhe dem gedrosselten Eingangspegel folgt; Reduce Motion = ohne Feder.
    private var levelBars: some View {
        HStack(spacing: 3) {
            ForEach(0..<3, id: \.self) { index in
                let weight: CGFloat = index == 1 ? 1 : 0.7
                Capsule()
                    .frame(width: 3.5, height: 6 + 14 * dictation.level * weight)
            }
        }
        .frame(height: 22)
        .animation(reduceMotion ? nil : .spring(response: 0.18, dampingFraction: 0.9), value: dictation.level)
    }

    private var failureBinding: Binding<Bool> {
        Binding(get: { dictation.failure != nil }, set: { if !$0 { dictation.failure = nil } })
    }

    private var failureTitle: String {
        dictation.failure == .permissionDenied
            ? AppLocalized.text("ai.dictation.denied.title", fallback: "Microphone not allowed")
            : AppLocalized.text("ai.dictation.unavailable.title", fallback: "Dictation unavailable")
    }

    private var failureMessage: String {
        dictation.failure == .permissionDenied
            ? AppLocalized.text("ai.dictation.denied.message", fallback: "Allow microphone and speech recognition in Settings to dictate messages.")
            : AppLocalized.text("ai.dictation.unavailable.message", fallback: "Speech recognition is not available right now. Please try again shortly.")
    }
}
