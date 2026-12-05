import AVFoundation
import Combine
import Foundation
import Speech

/// Diktat für den KI-Chat: Sprache wird auf dem Gerät live in Text umgewandelt und landet editierbar im Entwurf.
/// Nichts wird automatisch gesendet; Audio verlässt das Gerät nicht, wenn die Sprache on-device unterstützt wird.
/// Audio-Session und Engine laufen auf einer eigenen Queue, damit der Main-Thread nie hängt.
@MainActor
final class AIDictationController: ObservableObject {
    enum Failure: Equatable { case permissionDenied, unavailable }

    @Published private(set) var isListening = false
    @Published private(set) var isStarting = false
    /// Eingangspegel 0…1, gedrosselt auf ~12 Hz – treibt nur eine statische Pegelanzeige.
    @Published private(set) var level: CGFloat = 0
    @Published var failure: Failure?

    /// Liefert jeweils das vollständige bisherige Transkript dieser Aufnahme.
    var onTranscript: ((String) -> Void)?

    private let pipeline = AIDictationAudioPipeline()
    private var task: SFSpeechRecognitionTask?
    private var session = UUID()
    /// Bleibt nach dem Stopp gültig, damit das finale Transkript (mit Satzzeichen) noch ankommt; `cancel()` verwirft es.
    private var transcriptSession = UUID()

    func toggle() {
        if isListening || isStarting { stop() } else { start() }
    }

    func start() {
        guard !isListening, !isStarting else { return }
        isStarting = true
        failure = nil
        let token = UUID()
        session = token
        transcriptSession = token
        // Weak until permissions are granted: a dismissed chat must not stay alive behind the system dialog.
        Task { [weak self] in
            let granted = await Self.requestPermissions()
            guard let self else { return }
            guard granted else {
                finishStart(token, failure: .permissionDenied)
                return
            }
            guard session == token else { return }
            let recognizer = SFSpeechRecognizer(locale: Locale.current) ?? SFSpeechRecognizer(locale: Locale(identifier: "de-DE"))
            guard let recognizer, recognizer.isAvailable else {
                finishStart(token, failure: .unavailable)
                return
            }
            let request = SFSpeechAudioBufferRecognitionRequest()
            request.shouldReportPartialResults = true
            request.addsPunctuation = true
            if recognizer.supportsOnDeviceRecognition { request.requiresOnDeviceRecognition = true }

            let started = await pipeline.start(request: request) { [weak self] value in
                Task { @MainActor in
                    guard let self, self.session == token, self.isListening else { return }
                    self.level = value
                }
            }
            guard session == token else { await pipeline.stop(); return }
            guard started else {
                finishStart(token, failure: .unavailable)
                return
            }
            task = recognizer.recognitionTask(with: request) { [weak self] result, error in
                let text = result?.bestTranscription.formattedString
                let ended = error != nil || (result?.isFinal ?? false)
                Task { @MainActor in
                    guard let self, self.transcriptSession == token else { return }
                    if let text, !text.isEmpty { self.onTranscript?(text) }
                    if ended, self.session == token { self.stop() }
                }
            }
            isStarting = false
            isListening = true
        }
    }

    /// Beim Senden: Aufnahme beenden und späte Ergebnisse verwerfen, damit der geleerte Entwurf leer bleibt.
    func cancel() {
        transcriptSession = UUID()
        stop()
    }

    func stop() {
        session = UUID()
        task?.finish()
        task = nil
        isStarting = false
        isListening = false
        level = 0
        let pipeline = pipeline
        Task { await pipeline.stop() }
    }

    private func finishStart(_ token: UUID, failure: Failure) {
        guard session == token else { return }
        isStarting = false
        self.failure = failure
    }

    private static func requestPermissions() async -> Bool {
        let speech = await withCheckedContinuation { continuation in
            SFSpeechRecognizer.requestAuthorization { continuation.resume(returning: $0 == .authorized) }
        }
        guard speech else { return false }
        return await AVAudioApplication.requestRecordPermission()
    }
}

/// Besitzt Audio-Session und Engine; alle Aufrufe laufen seriell abseits des Main-Threads.
private actor AIDictationAudioPipeline {
    private let engine = AVAudioEngine()
    private var running = false

    func start(request: SFSpeechAudioBufferRecognitionRequest, onLevel: @escaping @Sendable (CGFloat) -> Void) -> Bool {
        let audioSession = AVAudioSession.sharedInstance()
        do {
            try audioSession.setCategory(.record, mode: .measurement, options: .duckOthers)
            try audioSession.setActive(true, options: .notifyOthersOnDeactivation)
        } catch {
            return false
        }
        let input = engine.inputNode
        let format = input.outputFormat(forBus: 0)
        guard format.sampleRate > 0, format.channelCount > 0 else {
            try? audioSession.setActive(false, options: .notifyOthersOnDeactivation)
            return false
        }
        var lastLevel = Date.distantPast
        input.removeTap(onBus: 0)
        input.installTap(onBus: 0, bufferSize: 1024, format: format) { buffer, _ in
            request.append(buffer)
            let now = Date()
            guard now.timeIntervalSince(lastLevel) > 0.08, let samples = buffer.floatChannelData?[0] else { return }
            lastLevel = now
            let count = Int(buffer.frameLength)
            guard count > 0 else { return }
            var sum: Float = 0
            for index in 0..<count { sum += samples[index] * samples[index] }
            let rms = sqrt(sum / Float(count))
            // ~-50 dB … 0 dB auf 0…1 abbilden.
            let decibels = 20 * log10(max(rms, 0.000_01))
            onLevel(CGFloat(min(max((decibels + 50) / 50, 0), 1)))
        }
        engine.prepare()
        do {
            try engine.start()
        } catch {
            input.removeTap(onBus: 0)
            try? audioSession.setActive(false, options: .notifyOthersOnDeactivation)
            return false
        }
        running = true
        return true
    }

    func stop() {
        guard running else { return }
        running = false
        engine.stop()
        engine.inputNode.removeTap(onBus: 0)
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
    }
}
