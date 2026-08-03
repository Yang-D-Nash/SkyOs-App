import Foundation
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

protocol AIChatServicing {
    func generateText(prompt: String, mode: String, aiLevel: String) async throws -> AITextResponse
    func generateVisual(prompt: String, aiLevel: String) async throws -> AIGeneratedVisual
}

enum AIChatServiceError: LocalizedError {
    case invalidResponse
    case invalidImageData
    case textServiceUnavailable
    case visualRequiresServerPlan

    var errorDescription: String? {
        switch self {
        case .invalidResponse:
            return "Der 22kydwn Bot hat keine gueltige Antwort geliefert."
        case .invalidImageData:
            return "Das generierte Visual konnte nicht gelesen werden."
        case .textServiceUnavailable:
            return "Der Text-Bot ist gerade nicht erreichbar. Bitte versuche es spaeter noch einmal."
        case .visualRequiresServerPlan:
            return "Visuals brauchen aktuell den kostenpflichtigen Server-Tarif. Der Text-Bot funktioniert auch im kostenlosen Modus."
        }
    }
}

struct FirebaseFunctionsAIChatService: AIChatServicing {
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
        try await ensureConnectivity()
        let request = Self.directTextPrompt(
            prompt: prompt,
            mode: mode,
            aiLevel: aiLevel
        )

        let reply: String
        do {
            let response = try await textModel.generateContent(request)
            guard let generatedText = response.text?.trimmedNilIfEmpty else {
                throw AIChatServiceError.invalidResponse
            }
            reply = generatedText
        } catch let serviceError as AIChatServiceError {
            throw serviceError
        } catch {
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
        var lastError: Error?
        for attempt in 1...2 {
            do {
                return try await generateVisualOnce(prompt: prompt, aiLevel: aiLevel)
            } catch {
                lastError = error
                guard attempt < 2, shouldRetryVisualGeneration(after: error) else {
                    throw error
                }

                try? await Task.sleep(nanoseconds: 800_000_000)
            }
        }

        throw lastError ?? AIChatServiceError.invalidResponse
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
            result = try await functions.invokeCallable("generateAiVisual", payload: [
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

    private static func parseUsage(_ payload: [String: Any]?) -> AIUsageSnapshot? {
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
        let boundedPrompt = String(prompt.prefix(maximumPromptCharacters))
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
            summary: "Antwort ueber Firebase AI Logic im kostenlosen Modus.",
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

    private static func parseDecision(_ payload: [String: Any]?) -> AIBotDecision? {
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
            case .textServiceUnavailable, .visualRequiresServerPlan:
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

private extension String {
    var trimmedNilIfEmpty: String? {
        let value = trimmingCharacters(in: .whitespacesAndNewlines)
        return value.isEmpty ? nil : value
    }
}
