import Foundation

/// One validated chat request, shared by streaming and complete-response transports.
public struct GodaiTextRequest: Equatable, Sendable {
    public enum ValidationError: Error {
        case invalidRequest
        case promptTooLong
    }

    public static let maximumRequestCharacters = 12_000
    public let prompt: String
    public let mode: String
    public let aiLevel: String
    public let appLanguage: String
    public let requestID: UUID
    public let workspace: AIWorkspaceSelection?

    public init(prompt: String, mode: String, aiLevel: String, appLanguage: String,
                requestID: UUID = UUID(), workspace: AIWorkspaceSelection? = nil) throws {
        let prompt = prompt.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !prompt.isEmpty,
              ["general", "faq", "caption", "release_plan", "briefing", "merch_copy", "video_concept"].contains(mode),
              ["standard", "advanced", "pro"].contains(aiLevel) else {
            throw ValidationError.invalidRequest
        }
        guard prompt.utf16.count <= Self.maximumRequestCharacters else { throw ValidationError.promptTooLong }
        self.prompt = prompt
        self.mode = mode
        self.aiLevel = aiLevel
        self.appLanguage = appLanguage
        self.requestID = requestID
        self.workspace = workspace
    }

    public var payload: [String: String] {
        let request = ["prompt": prompt, "mode": mode, "aiLevel": aiLevel,
                       "requestId": requestID.uuidString, "appLanguage": appLanguage]
        return workspace?.addingFields(to: request) ?? request
    }
}
