import Foundation
import CoreFoundation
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
    /// "credits" (gewichtete Tages-Credits) oder "requests" (alte Anfragezählung).
    var usageUnit: String = "requests"
    /// "day" (Gratis, täglich) oder "month" (Creator/Studio, Monatstopf); nur bei Credits gesetzt.
    var creditPeriod: String = "day"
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
        case .unavailable, .notFound, .unimplemented, .failedPrecondition: return "ai.server.unavailable"
        case .deadlineExceeded: return "ai.server.timeout"
        case .resourceExhausted: return "ai.server.limit"
        case .invalidArgument: return "ai.server.invalid"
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
    /// Mit Projekt/Assistent aus der Seitenleiste; der Server liest deren Anweisungen selbst.
    func generateText(prompt: String, mode: String, aiLevel: String, workspace: AIWorkspaceSelection?,
                      onPartial: @escaping @MainActor (String) -> Void) async throws -> AITextResponse
    func generateVisual(prompt: String, aiLevel: String) async throws -> AIGeneratedVisual
    /// Mit freigegebener Person: nur die Szene geht mit, der Server holt die Referenz selbst.
    func generateVisual(prompt: String, aiLevel: String, personaID: String?) async throws -> AIGeneratedVisual
}

extension AIChatServicing {
    var textDelivery: AITextDelivery { .completeResponse }

    func generateVisual(prompt: String, aiLevel: String, personaID: String?) async throws -> AIGeneratedVisual {
        // Ohne Server-Bildbearbeitung nie ein Personenbild aus Text raten.
        guard personaID == nil else { throw AIPersonaError(reason: "persona_edit_unavailable") }
        return try await generateVisual(prompt: prompt, aiLevel: aiLevel)
    }
    func generateText(prompt: String, mode: String, aiLevel: String,
                      onPartial: @escaping @MainActor (String) -> Void) async throws -> AITextResponse {
        let result = try await generateText(prompt: prompt, mode: mode, aiLevel: aiLevel)
        try Task.checkCancellation()
        await onPartial(result.text)
        return result
    }

    func generateText(prompt: String, mode: String, aiLevel: String, workspace: AIWorkspaceSelection?,
                      onPartial: @escaping @MainActor (String) -> Void) async throws -> AITextResponse {
        try await generateText(prompt: prompt, mode: mode, aiLevel: aiLevel, onPartial: onPartial)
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
            return "Der Skydown Bot hat keine gültige Antwort geliefert."
        case .invalidImageData:
            return "Das generierte Visual konnte nicht gelesen werden."
        case .textServiceUnavailable:
            return "Der Text-Bot ist gerade nicht erreichbar. Bitte versuche es später noch einmal."
        case .visualRequiresServerPlan:
            return "Die Bildgenerierung ist derzeit nicht verfügbar. Bitte prüfe die Server-Konfiguration und deine Zugriffsberechtigung."
        case .promptTooLong:
            return "Die Anfrage samt Verlauf ist zu lang. Bitte kürzen oder einen neuen Chat starten."
        case .invalidRequest:
            return "Die KI-Anfrage enthält einen ungültigen Modus oder keine Nachricht."
        }
    }
}

struct FirebaseFunctionsAIChatService: AIChatServicing {
    var textDelivery: AITextDelivery { .streaming }
    private let functions: Functions
    private let textService: ServerStreamingAITextService

    init(functions: Functions = Functions.functions(region: "us-central1")) {
        self.functions = functions
        self.textService = ServerStreamingAITextService(functions: functions)
    }

    func generateText(prompt: String, mode: String, aiLevel: String) async throws -> AITextResponse {
        try await generateText(prompt: prompt, mode: mode, aiLevel: aiLevel, onPartial: { _ in })
    }

    func generateText(prompt: String, mode: String, aiLevel: String,
                      onPartial: @escaping @MainActor (String) -> Void) async throws -> AITextResponse {
        try await ensureConnectivity()
        return try await textService.generateText(prompt: prompt, mode: mode, aiLevel: aiLevel, onPartial: onPartial)
    }

    func generateText(prompt: String, mode: String, aiLevel: String, workspace: AIWorkspaceSelection?,
                      onPartial: @escaping @MainActor (String) -> Void) async throws -> AITextResponse {
        try await ensureConnectivity()
        return try await textService.generateText(prompt: prompt, mode: mode, aiLevel: aiLevel, workspace: workspace,
                                                  onPartial: onPartial)
    }

    func generateVisual(prompt: String, aiLevel: String) async throws -> AIGeneratedVisual {
        try await generateVisual(prompt: prompt, aiLevel: aiLevel, personaID: nil)
    }

    func generateVisual(prompt: String, aiLevel: String, personaID: String?) async throws -> AIGeneratedVisual {
        try Task.checkCancellation()
        return try await generateVisualOnce(prompt: prompt, aiLevel: aiLevel, personaID: personaID)
    }

    private func ensureConnectivity() async throws {
        let isOnline = await MainActor.run { NetworkStatusMonitor.shared.isOnline }
        guard isOnline else {
            throw NSError(
                domain: "AIChatServicing",
                code: -1009,
                userInfo: [NSLocalizedDescriptionKey: "Du bist offline. Bot und Visuals werden wieder verfügbar, sobald Internet da ist."]
            )
        }
    }

    private func generateVisualOnce(prompt: String, aiLevel: String, personaID: String?) async throws -> AIGeneratedVisual {
        try await ensureConnectivity()
        let result: HTTPSCallableResult
        var payload: [String: Any] = ["prompt": prompt, "aiLevel": aiLevel]
        if let personaID { payload["personaId"] = personaID }
        do {
            // Bildbearbeitung mit Referenz dauert länger als reines Text-zu-Bild.
            result = try await functions.callAIOnce("generateAiVisual", payload: payload,
                                                    timeout: personaID == nil ? nil : 130)
        } catch {
            if let personaError = AIPersonaError.from(error) { throw personaError }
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
            // Nur Erfolgsantworten laufen hier durch: eine fertige Antwort braucht nie „erneut versuchen“.
            retryAfterSeconds: 0,
            lowerCostOption: (hints?["lowerCostOption"] as? String) ?? "",
            usageUnit: (payload["usageUnit"] as? String) ?? "requests",
            creditPeriod: (payload["creditPeriod"] as? String) ?? "day"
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
            "requestId": UUID().uuidString, "appLanguage": AppLocalized.languageCode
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

/// Server-authorized streaming transport used by the default app service.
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
        try await generateText(prompt: prompt, mode: mode, aiLevel: aiLevel, workspace: nil, onPartial: onPartial)
    }

    func generateText(prompt: String, mode: String, aiLevel: String, workspace: AIWorkspaceSelection?,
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
        var request = ["prompt": prompt, "mode": mode, "aiLevel": aiLevel, "requestId": UUID().uuidString,
                       "appLanguage": AppLocalized.languageCode]
        if let workspace {
            request["sessionId"] = workspace.sessionID.uuidString
            if let projectID = workspace.projectID { request["projectId"] = projectID }
            if let assistantID = workspace.assistantID { request["assistantId"] = assistantID }
        }
        for try await event in try transport(request) {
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
    func callAIOnce(_ name: String, payload: [String: Any], timeout: TimeInterval? = nil) async throws -> HTTPSCallableResult {
        try Task.checkCancellation()
        let callable = httpsCallable(name)
        if let timeout { callable.timeoutInterval = timeout }
        let result: HTTPSCallableResult = try await withCheckedThrowingContinuation { continuation in
            callable.call(payload) { result, error in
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
