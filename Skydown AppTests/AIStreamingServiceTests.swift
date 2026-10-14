import Foundation
import Testing
import FirebaseFunctions
@testable import Skydown_App

@MainActor
struct AIStreamingServiceTests {
    @Test func streamingAdapterStopAfterFirstChunkRejectsBufferedUpdatesAndCompletion() async {
        var calls = 0
        var partials: [String] = []
        let service = ServerStreamingAITextService { _ in
            calls += 1
            return AsyncThrowingStream { stream in
                stream.yield(.delta("Hello "))
                stream.yield(.delta("world"))
                stream.yield(.result(["reply": "Hello world", "historyRetentionDays": 30,
                                     "usage": ["remainingForKind": 4, "limitForKind": 5]]))
                stream.finish()
            }
        }
        let task = Task {
            try await service.generateText(prompt: "Question", mode: "general", aiLevel: "standard") { text in
                partials.append(text)
                withUnsafeCurrentTask { $0?.cancel() }
            }
        }
        do { _ = try await task.value; Issue.record("Stopped request returned completion") }
        catch { #expect(error is CancellationError) }
        #expect(partials == ["Hello "])
        #expect(calls == 1)
    }

    @Test func streamingAdapterPublishesDeltasAndValidatesQuota() async throws {
        var calls = 0
        let service = ServerStreamingAITextService { _ in
            calls += 1
            return AsyncThrowingStream { stream in
                stream.yield(.delta("Hello "))
                stream.yield(.delta("world"))
                stream.yield(.result(["reply": "Hello world", "historyRetentionDays": 30,
                                     "usage": ["remainingForKind": 4, "limitForKind": 5]]))
                stream.finish()
            }
        }
        var partials: [String] = []
        let response = try await service.generateText(prompt: "Question", mode: "general", aiLevel: "standard") {
            partials.append($0)
        }
        #expect(partials == ["Hello ", "Hello world"])
        #expect(response.text == "Hello world")
        #expect(response.usage?.remainingForKind == 4)
        #expect(calls == 1)
    }

    @Test func streamingAdapterRejectsMissingFinalOrInvalidQuotaWithoutRetry() async {
        for invalidFinal in [false, true] {
            var calls = 0
            let service = ServerStreamingAITextService { _ in
                calls += 1
                return AsyncThrowingStream { stream in
                    stream.yield(.delta("Hello"))
                    if invalidFinal {
                        stream.yield(.result(["reply": "Hello", "historyRetentionDays": 30,
                                             "usage": ["remainingForKind": true, "limitForKind": 5]]))
                    }
                    stream.finish()
                }
            }
            do {
                _ = try await service.generateText(prompt: "Question", mode: "general", aiLevel: "standard")
                Issue.record("Invalid stream accepted")
            } catch { #expect(error is AIChatServiceError) }
            #expect(calls == 1)
        }
    }

    @Test func streamingAdapterCancellationDoesNotStartTransport() async {
        var calls = 0
        let service = ServerStreamingAITextService { _ in
            calls += 1
            return AsyncThrowingStream { $0.finish() }
        }
        let task = Task {
            withUnsafeCurrentTask { $0?.cancel() }
            return try await service.generateText(prompt: "Question", mode: "general", aiLevel: "standard")
        }
        do { _ = try await task.value; Issue.record("Cancellation ignored") }
        catch { #expect(error is CancellationError) }
        #expect(calls == 0)
    }

    @Test func serverStreamAccumulatesAndRequiresMatchingFinalText() throws {
        var stream = ServerAIStreamAccumulator()
        #expect(try stream.append(delta: "Hello ") == "Hello ")
        #expect(try stream.append(delta: "world") == "Hello world")
        #expect(throws: AIChatServiceError.self) { try stream.finish(reply: "Different") }
        #expect(!stream.completed)
        #expect(try stream.finish(reply: " Hello world ") == "Hello world")
        #expect(throws: AIChatServiceError.self) { try stream.append(delta: "late") }
        #expect(throws: AIChatServiceError.self) { try stream.finish(reply: "Hello world") }
    }

    @Test func serverStreamRejectsOversizedDeltaAndAllowsFinalOnlyResponse() throws {
        var stream = ServerAIStreamAccumulator()
        #expect(throws: AIChatServiceError.self) {
            try stream.append(delta: String(repeating: "😀", count: 32_001))
        }
        #expect(stream.text.isEmpty)
        #expect(try stream.finish(reply: "Complete response") == "Complete response")
    }
    @Test func serverAdapterAcceptsOwnerQuotaAndExhaustedValidResponse() async throws {
        for (remaining, limit) in [(999_999, 1_000_000), (0, 5)] {
            let service = ServerBackedAITextService { _ in
                ["reply": "Answer", "historyRetentionDays": 30,
                 "usage": ["remainingForKind": remaining, "limitForKind": limit]]
            }
            let response = try await service.generateText(prompt: "Question", mode: "general", aiLevel: "standard")
            #expect(response.usage?.remainingForKind == remaining)
            #expect(response.usage?.limitForKind == limit)
        }
    }
    @Test func serverAdapterRejectsInvalidInputBeforeTransport() async {
        var calls = 0
        let service = ServerBackedAITextService { _ in calls += 1; return [:] }
        let invalid = [(" ", "general", "standard"), ("Hi", "unsupported", "standard"),
                       ("Hi", "general", "unsupported"), (String(repeating: "😀", count: 6001), "general", "standard")]
        for (prompt, mode, level) in invalid {
            do {
                _ = try await service.generateText(prompt: prompt, mode: mode, aiLevel: level)
                Issue.record("Invalid request reached transport")
            } catch { #expect(error is AIChatServiceError) }
        }
        #expect(calls == 0)
    }
    @Test func serverAdapterRejectsBooleanFractionalAndUnboundedQuota() async {
        let invalid: [Any] = [true, -1, 1.5, Double.infinity, Double.nan, Double(Int32.max) + 1]
        for value in invalid {
            var published = false
            let service = ServerBackedAITextService { _ in
                ["reply": "Answer", "historyRetentionDays": 7,
                 "usage": ["remainingForKind": 0, "limitForKind": value]]
            }
            do {
                _ = try await service.generateText(prompt: "Question", mode: "general", aiLevel: "standard") { _ in published = true }
                Issue.record("Invalid quota was accepted")
            } catch { #expect(error is AIChatServiceError) }
            #expect(!published)
        }
    }

    @Test func serverAdapterCancellationAfterTransportDoesNotPublish() async {
        var calls = 0
        var published = false
        let service = ServerBackedAITextService { _ in
            calls += 1
            withUnsafeCurrentTask { $0?.cancel() }
            return ["reply": "Answer", "historyRetentionDays": 7,
                    "usage": ["remainingForKind": 4, "limitForKind": 5]]
        }
        let task = Task { @MainActor in
            try await service.generateText(prompt: "Question", mode: "general", aiLevel: "standard") { _ in published = true }
        }
        do { _ = try await task.value; Issue.record("Cancellation was ignored") }
        catch { #expect(error is CancellationError) }
        #expect(calls == 1)
        #expect(!published)
    }
    @Test func completeResponsesAndEmptyUpdatesAreNotStreaming() {
        #expect(!AITextDelivery.completeResponse.isStreamingUpdate("Final answer"))
        #expect(!AITextDelivery.streaming.isStreamingUpdate("  \n"))
        #expect(AITextDelivery.streaming.isStreamingUpdate("First content"))
    }
    @Test func callableErrorsAreClassifiedOnlyForFunctionsDomain() {
        let cases: [(FunctionsErrorCode, String)] = [
            (.permissionDenied, "ai.server.access_denied"), (.unauthenticated, "ai.server.sign_in"),
            (.unavailable, "ai.server.unavailable"), (.deadlineExceeded, "ai.server.timeout"),
            (.internal, "ai.server.internal")
        ]
        for (code, key) in cases {
            #expect(AICallableErrorMessage.localizationKey(for: NSError(domain: FunctionsErrorDomain, code: code.rawValue)) == key)
            #expect(AICallableErrorMessage.localizationKey(for: NSError(domain: "other", code: code.rawValue)) == nil)
        }
        #expect(AICallableErrorMessage.localizationKey(for: NSError(domain: FunctionsErrorDomain, code: FunctionsErrorCode.resourceExhausted.rawValue)) == nil)
    }
    @Test func serverAdapterValidatesResponseAndPublishesOnlyCompleteText() async throws {
        var requests: [[String: Any]] = []
        let service = ServerBackedAITextService { payload in
            requests.append(payload)
            return ["reply": "  Server answer  ", "historyRetentionDays": 7,
                    "usage": ["remainingForKind": 4, "limitForKind": 5]]
        }
        var partials: [String] = []
        let response = try await service.generateText(prompt: "Question", mode: "general", aiLevel: "standard") {
            partials.append($0)
        }
        #expect(response.text == "Server answer")
        #expect(response.usage?.remainingForKind == 4)
        #expect(response.historyRetentionDays == 7)
        #expect(partials == ["Server answer"])
        #expect(service.textDelivery == .completeResponse)
        #expect(requests.count == 1)
        #expect(UUID(uuidString: requests[0]["requestId"] as? String ?? "") != nil)
    }

    @Test func serverAdapterRejectsMissingQuotaAndDoesNotRetryFailures() async {
        let malformed = ServerBackedAITextService { _ in ["reply": "answer", "historyRetentionDays": 7] }
        do {
            _ = try await malformed.generateText(prompt: "Question", mode: "general", aiLevel: "standard")
            Issue.record("Missing quota must not look like a valid server reply")
        } catch { #expect(error is AIChatServiceError) }
        var calls = 0
        let failing = ServerBackedAITextService { _ in
            calls += 1
            throw NSError(domain: "quota denied", code: 429)
        }
        do {
            _ = try await failing.generateText(prompt: "Question", mode: "general", aiLevel: "standard")
            Issue.record("Server failures must propagate")
        } catch { #expect((error as NSError).code == 429) }
        #expect(calls == 1)
    }
    @Test func boundedContextPreservesCurrentQuestionAndNewestWholeMessages() throws {
        let question = String(repeating: "Q", count: 10_000)
        let result = try AITextContextBuilder.build(userPrompt: question, historyMessages: [
            "Nutzer: older", String(repeating: "X", count: 3_000), "Bot: newest"
        ])
        #expect(result.count <= AITextContextBuilder.maximumRequestCharacters)
        #expect(result.hasSuffix(question))
        #expect(result.contains("Bot: newest"))
        #expect(!result.contains("older"))
        #expect(!result.contains("XXX"))
    }

    @Test func boundedContextKeepsConversationOrderAndRejectsOversizedInput() throws {
        let result = try AITextContextBuilder.build(userPrompt: "Current", historyMessages: ["Nutzer: first", "Bot: second"])
        #expect(result.contains("Nutzer: first\nBot: second"))
        #expect(throws: AITextContextBuilder.BuildError.self) {
            try AITextContextBuilder.build(userPrompt: String(repeating: "Q", count: 10_001), historyMessages: [])
        }
    }

    @Test func nonStreamingServiceStillWorksWithPartialCallback() async throws {
        let service: any AIChatServicing = CompleteResponseService()
        var partials: [String] = []
        let response = try await service.generateText(prompt: "Test", mode: "general", aiLevel: "standard") {
            partials.append($0)
        }
        #expect(partials == ["Test response"])
        #expect(response.text == "Test response")
    }

    @Test func cancelledRequestDoesNotPublishFinalText() async throws {
        var didPublish = false
        let task = Task { @MainActor in
            let service: any AIChatServicing = CompleteResponseService()
            return try await service.generateText(prompt: "Test", mode: "general", aiLevel: "standard") { _ in
                didPublish = true
            }
        }
        task.cancel()
        do {
            _ = try await task.value
            Issue.record("Cancelled request unexpectedly completed")
        } catch {
            #expect(error is CancellationError)
        }
        #expect(!didPublish)
    }
}

private struct CompleteResponseService: AIChatServicing {
    func generateText(prompt: String, mode: String, aiLevel: String) async throws -> AITextResponse {
        AITextResponse(text: "Test response", historyRetentionDays: 3, usage: nil, decision: nil)
    }

    func generateVisual(prompt: String, aiLevel: String) async throws -> AIGeneratedVisual {
        throw AIChatServiceError.invalidResponse
    }
}
