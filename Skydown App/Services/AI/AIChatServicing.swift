import Foundation
import CoreFoundation
import FirebaseAI
import FirebaseFunctions

struct AITextResponse {
    let text: String
    let historyRetentionDays: Int
    let usage: AIUsageSnapshot?
    let decision: AIBotDecision?
}

struct AIGeneratedVisual {
    let text: String
    let imageData: Data
    let mimeType: String
    let historyRetentionDays: Int
    let usage: AIUsageSnapshot?
    let decision: AIBotDecision?
}

struct AIUsageSnapshot {
    let remainingForKind: Int
    let limitForKind: Int
    let warningLevel: String
    let userFacingReason: String
    let suggestedUpgrade: String
    let resetHint: String
    let retryAfterSeconds: Int
    let lowerCostOption: String
}

struct AIBotDecision: Equatable {
    let state: String
    let route: String
    let topic: String
    let summary: String
    let promptVersion: String
    let qualityMode: String
    let faqMode: String
    let ownerMode: String
    let answerLength: String
    let personalityStyle: String
    let loggingLevel: String
    let diagnosticsMode: String
    let ownerDiagnosticActive: Bool
    let selectedModel: String
    let selectedProvider: String
    let fallbackActivated: Bool
    let fallbackReason: String
    let responseLimited: Bool
    let responseLimitReason: String
    let blocked: Bool
    let blockReason: String
    let retryable: Bool
    let retryReason: String
    let trace: [String]
}

enum AITextDelivery {
    case streaming
    case completeResponse

    func isStreamingUpdate(_ text: String) -> Bool {
        self == .streaming && !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
}

enum AICallableErrorMessage {
    static func localizationKey(for error: Error) -> String? {
        let error = error as NSError
        guard error.domain == FunctionsErrorDomain,
              let code = FunctionsErrorCode(rawValue: error.code) else { return nil }
        switch code {
        case .permissionDenied: return "ai.server.access_denied"
        case .unauthenticated: return "ai.server.sign_in"
        case .unavailable: return "ai.server.unavailable"
        case .deadlineExceeded: return "ai.server.timeout"
        case .internal: return "ai.server.internal"
        default: return nil
        }
    }
}

protocol AIChatServicing {
    var textDelivery: AITextDelivery { get }
    func generateText(prompt: String, mode: String, aiLevel: String) async throws -> AITextResponse
    func generateText(prompt: String, mode: String, aiLevel: String,
                      onPartial: @escaping @MainActor (String) -> Void) async throws -> AITextResponse
    func generateVisual(prompt: String, aiLevel: String) async throws -> AIGeneratedVisual
}

extension AIChatServicing {
    var textDelivery: AITextDelivery { .completeResponse }
    func generateText(prompt: String, mode: String, aiLevel: String,
                      onPartial: @escaping @MainActor (String) -> Void) async throws -> AITextResponse {
        let result = try await generateText(prompt: prompt, mode: mode, aiLevel: aiLevel)
        try Task.checkCancellation()
        await onPartial(result.text)
        return result
    }
}

enum AIChatServiceError: LocalizedError {
    case invalidResponse
    case invalidImageData
    case textServiceUnavailable
    case visualRequiresServerPlan
    case promptTooLong
    case invalidRequest

    var errorDescription: String? {
        switch self {
        case .invalidResponse:
            return "Der 22kydwn Bot hat keine gueltige Antwort geliefert."
        case .invalidImageData:
            return "Das generierte Visual konnte nicht gelesen werden."
        case .textServiceUnavailable:
            return "Der Text-Bot ist gerade nicht erreichbar. Bitte versuche es spaeter noch einmal."
        case .visualRequiresServerPlan:
            return "Die Bildgenerierung ist derzeit nicht verfügbar. Bitte prüfe die Server-Konfiguration und deine Zugriffsberechtigung."
        case .promptTooLong:
            return "Die Anfrage samt Verlauf ist zu lang. Bitte kuerzen oder einen neuen Chat starten."
        case .invalidRequest:
            return "Die KI-Anfrage enthält einen ungültigen Modus oder keine Nachricht."
        }
    }
}

struct FirebaseFunctionsAIChatService: AIChatServicing {
    var textDelivery: AITextDelivery { .streaming }
    private static let freeTextModelName = "gemini-3.5-flash-lite"
    private static let maximumPromptCharacters = 12_000

    private let functions: Functions
    private let textModel: GenerativeModel

    init(
        functions: Functions = Functions.functions(region: "us-central1"),
        textModel: GenerativeModel? = nil
    ) {
        self.functions = functions
        self.textModel = textModel ?? FirebaseAI
            .firebaseAI(backend: .googleAI())
            .generativeModel(
                modelName: Self.freeTextModelName,
                generationConfig: GenerationConfig(
                    temperature: 0.65,
                    maxOutputTokens: 1_024
                )
            )
    }

    func generateText(prompt: String, mode: String, aiLevel: String) async throws -> AITextResponse {
        try await generateText(prompt: prompt, mode: mode, aiLevel: aiLevel, onPartial: { _ in })
    }

    func generateText(prompt: String, mode: String, aiLevel: String,
                      onPartial: @escaping @MainActor (String) -> Void) async throws -> AITextResponse {
        guard prompt.count <= Self.maximumPromptCharacters else { throw AIChatServiceError.promptTooLong }
        try await ensureConnectivity()
        try Task.checkCancellation()
        let request = Self.directTextPrompt(
            prompt: prompt,
            mode: mode,
            aiLevel: aiLevel
        )

        let reply: String
        do {
            var accumulated = ""
            var lastPublishedAt = 0.0
            for try await response in try textModel.generateContentStream(request) {
                try Task.checkCancellation()
                guard let delta = response.text, !delta.isEmpty else { continue }
                accumulated += delta
                let now = ProcessInfo.processInfo.systemUptime
                if now - lastPublishedAt >= 0.06 {
                    await onPartial(accumulated)
                    lastPublishedAt = now
                }
            }
            try Task.checkCancellation()
            guard let generatedText = accumulated.trimmedNilIfEmpty else {
                throw AIChatServiceError.invalidResponse
            }
            reply = generatedText
        } catch is CancellationError {
            throw CancellationError()
        } catch let serviceError as AIChatServiceError {
            throw serviceError
        } catch {
            if Task.isCancelled { throw CancellationError() }
            skydownDebugLog("Firebase AI Logic text request failed: \(error.localizedDescription)")
            throw AIChatServiceError.textServiceUnavailable
        }

        return AITextResponse(
            text: reply,
            historyRetentionDays: UserRole.user.defaultAIHistoryRetentionDays,
            usage: nil,
            decision: Self.directTextDecision(mode: mode)
        )
    }

    func generateVisual(prompt: String, aiLevel: String) async throws -> AIGeneratedVisual {
        try Task.checkCancellation()
        return try await generateVisualOnce(prompt: prompt, aiLevel: aiLevel)
    }

    private func ensureConnectivity() async throws {
        let isOnline = await MainActor.run { NetworkStatusMonitor.shared.isOnline }
        guard isOnline else {
            throw NSError(
                domain: "AIChatServicing",
                code: -1009,
                userInfo: [NSLocalizedDescriptionKey: "Du bist offline. Bot und Visuals werden wieder verfuegbar, sobald Internet da ist."]
            )
        }
    }

    private func generateVisualOnce(prompt: String, aiLevel: String) async throws -> AIGeneratedVisual {
        try await ensureConnectivity()
        let result: HTTPSCallableResult
        do {
            result = try await functions.callAIOnce("generateAiVisual", payload: [
                "prompt": prompt,
                "aiLevel": aiLevel
            ])
        } catch {
            if Self.serverAIIsUnavailable(error) {
                throw AIChatServiceError.visualRequiresServerPlan
            }
            throw error
        }

        guard let payload = result.data as? [String: Any] else {
            throw AIChatServiceError.invalidResponse
        }

        guard
            let imageBase64 = (payload["imageBase64"] as? String)?.trimmedNilIfEmpty,
            let imageData = Data(base64Encoded: imageBase64, options: [.ignoreUnknownCharacters])
        else {
            throw AIChatServiceError.invalidImageData
        }

        try Task.checkCancellation()
        return AIGeneratedVisual(
            text: (payload["text"] as? String)?.trimmedNilIfEmpty ?? "Visual generiert.",
            imageData: imageData,
            mimeType: (payload["mimeType"] as? String)?.trimmedNilIfEmpty ?? "image/png",
            historyRetentionDays: (payload["historyRetentionDays"] as? NSNumber)?.intValue
                ?? UserRole.user.defaultAIHistoryRetentionDays,
            usage: Self.parseUsage(payload["usage"] as? [String: Any]),
            decision: Self.parseDecision(payload["botDecision"] as? [String: Any])
        )
    }

    static func parseUsage(_ payload: [String: Any]?) -> AIUsageSnapshot? {
        guard let payload else { return nil }
        let hints = payload["guardrailHints"] as? [String: Any]
        return AIUsageSnapshot(
            remainingForKind: (payload["remainingForKind"] as? NSNumber)?.intValue ?? 0,
            limitForKind: (payload["limitForKind"] as? NSNumber)?.intValue ?? 0,
            warningLevel: (payload["warningLevel"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() ?? "ok",
            userFacingReason: (hints?["userFacingReason"] as? String) ?? "",
            suggestedUpgrade: (hints?["suggestedUpgrade"] as? String) ?? "",
            resetHint: (hints?["resetHint"] as? String) ?? "",
            retryAfterSeconds: (hints?["retryAfterSeconds"] as? NSNumber)?.intValue ?? 0,
            lowerCostOption: (hints?["lowerCostOption"] as? String) ?? ""
        )
    }

    private static func directTextPrompt(prompt: String, mode: String, aiLevel: String) -> String {
        let boundedPrompt = prompt
        return """
        Du bist der 22kydwn Bot, ein klarer und hilfreicher Assistent fuer Creator, Musik, Content, Planung und Alltag.
        Antworte in der Sprache der Nutzeranfrage. Bleibe konkret, ehrlich und kompakt. Erfinde keine angeblichen App-Aktionen, Uploads, Bestellungen oder externen Ergebnisse. Weise bei rechtlichen, medizinischen oder finanziellen Themen knapp darauf hin, dass deine Antwort keine Fachberatung ersetzt.

        Gewaehlter Textmodus: \(mode)
        Gewaehltes KI-Level: \(aiLevel)

        Anfrage und freigegebener Chat-Kontext:
        \(boundedPrompt)
        """
    }

    private static func directTextDecision(mode: String) -> AIBotDecision {
        AIBotDecision(
            state: "complete",
            route: "assistant",
            topic: "",
            summary: "Antwort ueber Firebase AI Logic.",
            promptVersion: "spark-direct-v1",
            qualityMode: mode,
            faqMode: "",
            ownerMode: "",
            answerLength: "standard",
            personalityStyle: "clear_creator_assistant",
            loggingLevel: "minimal",
            diagnosticsMode: "",
            ownerDiagnosticActive: false,
            selectedModel: freeTextModelName,
            selectedProvider: "firebase_ai_logic_google_ai",
            fallbackActivated: false,
            fallbackReason: "",
            responseLimited: false,
            responseLimitReason: "",
            blocked: false,
            blockReason: "",
            retryable: false,
            retryReason: "",
            trace: ["spark_direct_text"]
        )
    }

    private static func serverAIIsUnavailable(_ error: Error) -> Bool {
        let nsError = error as NSError
        guard nsError.domain == FunctionsErrorDomain,
              let code = FunctionsErrorCode(rawValue: nsError.code) else {
            return false
        }

        switch code {
        case .notFound, .unimplemented, .failedPrecondition:
            return true
        default:
            return false
        }
    }

    static func parseDecision(_ payload: [String: Any]?) -> AIBotDecision? {
        guard let payload else { return nil }
        return AIBotDecision(
            state: (payload["state"] as? String) ?? "complete",
            route: (payload["route"] as? String) ?? "assistant",
            topic: (payload["topic"] as? String) ?? "",
            summary: (payload["summary"] as? String) ?? "",
            promptVersion: (payload["promptVersion"] as? String) ?? "",
            qualityMode: (payload["qualityMode"] as? String) ?? "",
            faqMode: (payload["faqMode"] as? String) ?? "",
            ownerMode: (payload["ownerMode"] as? String) ?? "",
            answerLength: (payload["answerLength"] as? String) ?? "",
            personalityStyle: (payload["personalityStyle"] as? String) ?? "",
            loggingLevel: (payload["loggingLevel"] as? String) ?? "",
            diagnosticsMode: (payload["diagnosticsMode"] as? String) ?? "",
            ownerDiagnosticActive: payload["ownerDiagnosticActive"] as? Bool ?? false,
            selectedModel: (payload["selectedModel"] as? String) ?? "",
            selectedProvider: (payload["selectedProvider"] as? String) ?? "",
            fallbackActivated: payload["fallbackActivated"] as? Bool ?? false,
            fallbackReason: (payload["fallbackReason"] as? String) ?? "",
            responseLimited: payload["responseLimited"] as? Bool ?? false,
            responseLimitReason: (payload["responseLimitReason"] as? String) ?? "",
            blocked: payload["blocked"] as? Bool ?? false,
            blockReason: (payload["blockReason"] as? String) ?? "",
            retryable: payload["retryable"] as? Bool ?? false,
            retryReason: (payload["retryReason"] as? String) ?? "",
            trace: payload["trace"] as? [String] ?? []
        )
    }

    private func shouldRetryVisualGeneration(after error: Error) -> Bool {
        if let serviceError = error as? AIChatServiceError {
            switch serviceError {
            case .invalidResponse, .invalidImageData:
                return true
            case .textServiceUnavailable, .visualRequiresServerPlan, .promptTooLong, .invalidRequest:
                return false
            }
        }

        let nsError = error as NSError
        if nsError.domain == FunctionsErrorDomain,
           let code = FunctionsErrorCode(rawValue: nsError.code) {
            switch code {
            case .internal, .unavailable, .deadlineExceeded:
                return true
            default:
                break
            }
        }

        let message = nsError.localizedDescription.lowercased()
        return message.contains("server responded with an error") ||
            message.contains("nicht sauber geantwortet")
    }
}

/// Opt-in adapter for the complete-response callable. Not a streaming transport.
struct ServerBackedAITextService: AIChatServicing {
    typealias Transport = ([String: Any]) async throws -> [String: Any]
    private let transport: Transport

    init(transport: @escaping Transport) {
        self.transport = transport
    }

    init(functions: Functions) {
        transport = { payload in
            let result = try await functions.callAIOnce("generateAiText", payload: payload)
            guard let response = result.data as? [String: Any] else {
                throw AIChatServiceError.invalidResponse
            }
            return response
        }
    }

    func generateText(prompt: String, mode: String, aiLevel: String) async throws -> AITextResponse {
        let normalizedPrompt = prompt.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !normalizedPrompt.isEmpty,
              ["general", "faq", "caption", "release_plan", "briefing", "merch_copy", "video_concept"].contains(mode),
              ["standard", "advanced", "pro"].contains(aiLevel) else {
            throw AIChatServiceError.invalidRequest
        }
        guard normalizedPrompt.utf16.count <= AITextContextBuilder.maximumRequestCharacters else {
            throw AIChatServiceError.promptTooLong
        }
        try Task.checkCancellation()
        // No automatic retry: backend charging/idempotency must be verified separately.
        let payload = try await transport([
            "prompt": normalizedPrompt, "mode": mode, "aiLevel": aiLevel,
            "requestId": UUID().uuidString
        ])
        try Task.checkCancellation()
        return try Self.parseResponse(payload)
    }

    static func parseResponse(_ payload: [String: Any]) throws -> AITextResponse {
        guard let reply = (payload["reply"] as? String)?.trimmedNilIfEmpty,
              let retention = Self.wholeNonNegative(payload["historyRetentionDays"], maximum: 3650),
              let usage = payload["usage"] as? [String: Any],
              let remaining = Self.wholeNonNegative(usage["remainingForKind"]),
              let limit = Self.wholeNonNegative(usage["limitForKind"]),
              remaining <= limit else {
            throw AIChatServiceError.invalidResponse
        }
        return AITextResponse(text: reply, historyRetentionDays: retention,
                              usage: FirebaseFunctionsAIChatService.parseUsage(usage),
                              decision: FirebaseFunctionsAIChatService.parseDecision(payload["botDecision"] as? [String: Any]))
    }

    func generateVisual(prompt: String, aiLevel: String) async throws -> AIGeneratedVisual {
        throw AIChatServiceError.visualRequiresServerPlan
    }

    private static func wholeNonNegative(_ value: Any?, maximum: Int = Int(Int32.max)) -> Int? {
        guard let number = value as? NSNumber,
              CFGetTypeID(number) != CFBooleanGetTypeID() else { return nil }
        let value = number.doubleValue
        guard value.isFinite, value >= 0, value <= Double(maximum),
              value.rounded(.towardZero) == value else { return nil }
        return Int(value)
    }
}

/// Explicit opt-in only; the active direct-provider service is unchanged.
struct ServerStreamingAITextService: AIChatServicing {
    enum Event { case delta(String), result([String: Any]) }
    typealias Transport = ([String: String]) throws -> AsyncThrowingStream<Event, Error>
    private let transport: Transport
    var textDelivery: AITextDelivery { .streaming }

    init(transport: @escaping Transport) { self.transport = transport }

    init(functions: Functions) {
        transport = { request in
            let callable: Callable<[String: String], StreamResponse<AIStreamChunk, AIStreamJSON>> =
                functions.httpsCallable("generateAiText")
            let source = try callable.stream(request)
            return AsyncThrowingStream { continuation in
                let task = Task {
                    do {
                        for try await event in source {
                            try Task.checkCancellation()
                            switch event {
                            case .message(let chunk): continuation.yield(.delta(chunk.delta))
                            case .result(let result):
                                guard let payload = result.value as? [String: Any] else {
                                    throw AIChatServiceError.invalidResponse
                                }
                                continuation.yield(.result(payload))
                            }
                        }
                        continuation.finish()
                    } catch { continuation.finish(throwing: error) }
                }
                continuation.onTermination = { _ in task.cancel() }
            }
        }
    }

    func generateText(prompt: String, mode: String, aiLevel: String) async throws -> AITextResponse {
        try await generateText(prompt: prompt, mode: mode, aiLevel: aiLevel, onPartial: { _ in })
    }

    func generateText(prompt: String, mode: String, aiLevel: String,
                      onPartial: @escaping @MainActor (String) -> Void) async throws -> AITextResponse {
        let prompt = prompt.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !prompt.isEmpty,
              ["general", "faq", "caption", "release_plan", "briefing", "merch_copy", "video_concept"].contains(mode),
              ["standard", "advanced", "pro"].contains(aiLevel) else { throw AIChatServiceError.invalidRequest }
        guard prompt.utf16.count <= AITextContextBuilder.maximumRequestCharacters else {
            throw AIChatServiceError.promptTooLong
        }
        try Task.checkCancellation()
        var accumulator = ServerAIStreamAccumulator()
        var response: AITextResponse?
        for try await event in try transport(["prompt": prompt, "mode": mode, "aiLevel": aiLevel,
                                              "requestId": UUID().uuidString]) {
            try Task.checkCancellation()
            switch event {
            case .delta(let delta):
                let text = try accumulator.append(delta: delta)
                if !delta.isEmpty { await onPartial(text) }
            case .result(let payload):
                let validated = try ServerBackedAITextService.parseResponse(payload)
                _ = try accumulator.finish(reply: validated.text)
                response = validated
            }
        }
        try Task.checkCancellation()
        guard let response else { throw AIChatServiceError.invalidResponse }
        return response
    }

    func generateVisual(prompt: String, aiLevel: String) async throws -> AIGeneratedVisual {
        throw AIChatServiceError.visualRequiresServerPlan
    }
}

private struct AIStreamChunk: Decodable, Sendable { let delta: String }

/// Preserve all server metadata for the existing strict response validator.
private indirect enum AIStreamJSON: Decodable, Sendable {
    case object([String: AIStreamJSON]), array([AIStreamJSON]), string(String), number(Double), bool(Bool), null
    init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        if container.decodeNil() { self = .null }
        else if let value = try? container.decode(Bool.self) { self = .bool(value) }
        else if let value = try? container.decode(String.self) { self = .string(value) }
        else if let value = try? container.decode(Double.self) { self = .number(value) }
        else if let value = try? container.decode([String: AIStreamJSON].self) { self = .object(value) }
        else { self = .array(try container.decode([AIStreamJSON].self)) }
    }
    var value: Any {
        switch self {
        case .object(let values): return values.mapValues { $0.value }
        case .array(let values): return values.map { $0.value }
        case .string(let value): return value
        case .number(let value): return NSNumber(value: value)
        case .bool(let value): return NSNumber(value: value)
        case .null: return NSNull()
        }
    }
}

private extension Functions {
    func callAIOnce(_ name: String, payload: [String: Any]) async throws -> HTTPSCallableResult {
        try Task.checkCancellation()
        let result: HTTPSCallableResult = try await withCheckedThrowingContinuation { continuation in
            httpsCallable(name).call(payload) { result, error in
                if let error { continuation.resume(throwing: error) }
                else if let result { continuation.resume(returning: result) }
                else { continuation.resume(throwing: AIChatServiceError.invalidResponse) }
            }
        }
        try Task.checkCancellation()
        return result
    }
}

private extension String {
    var trimmedNilIfEmpty: String? {
        let value = trimmingCharacters(in: .whitespacesAndNewlines)
        return value.isEmpty ? nil : value
    }
}
