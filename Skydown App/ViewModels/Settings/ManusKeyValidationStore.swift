import Foundation
import Combine

@MainActor
final class ManusKeyValidationStore: ObservableObject {
    @Published private(set) var isValidating = false
    @Published private(set) var status: ManusKeyValidationStatus = .unvalidated
    @Published private(set) var message = AppLocalized.text("settings.manus.validation.unchecked", fallback: "Not checked yet.")

    private let validator: any ManusKeyValidating
    private var requestToken: UUID?
    private var isActive = false

    init(validator: any ManusKeyValidating) {
        self.validator = validator
    }

    func activate() { isActive = true }

    func deactivate() {
        isActive = false
        invalidate()
    }

    /// Drops ownership of local results, not an already submitted server request.
    func invalidate() {
        requestToken = nil
        isValidating = false
        status = .unvalidated
        message = AppLocalized.text("settings.manus.validation.unchecked", fallback: "Not checked yet.")
    }

    func syncConfiguration(hasStoredKey: Bool, isEnabled: Bool) {
        guard !isValidating else { return }
        if !hasStoredKey {
            status = .awaitingExternalAuth
            message = AppLocalized.text("settings.manus.validation.missing", fallback: "No key stored. Add a key to check the connection.")
        } else if !isEnabled || status == .unvalidated {
            status = .fallbackInternal
            message = AppLocalized.text("settings.manus.validation.stored", fallback: "Key stored. Connection has not been verified for this state.")
        }
    }

    func validate(apiKey: String, userID: String?, contextIsCurrent: () -> Bool) async -> ManusKeyValidationFeedback? {
        guard isActive, !isValidating, contextIsCurrent() else { return nil }
        guard userID != nil else {
            status = .awaitingExternalAuth
            message = AppLocalized.text("settings.manus.validation.login", fallback: "Sign in before checking your key.")
            return ManusKeyValidationFeedback(message: message, kind: .warning)
        }
        let key = apiKey.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !key.isEmpty else {
            status = .awaitingExternalAuth
            message = AppLocalized.text("settings.manus.validation.missing", fallback: "No key stored. Add a key to check the connection.")
            return ManusKeyValidationFeedback(message: message, kind: .warning)
        }
        let token = UUID()
        requestToken = token
        isValidating = true
        status = .unvalidated
        message = AppLocalized.text("settings.manus.validation.checking", fallback: "Checking connection…")
        defer {
            if requestToken == token {
                requestToken = nil
                isValidating = false
            }
        }
        do {
            let response = try await validator.validate(apiKey: key)
            guard acceptsResponse(token: token, contextIsCurrent: contextIsCurrent) else { return nil }
            status = response.isValid ? .keyValid : .keyInvalid
            message = response.isValid
                ? AppLocalized.text("settings.manus.validation.valid", fallback: "Key accepted by the validation service.")
                : AppLocalized.text("settings.manus.validation.invalid", fallback: "Key could not be confirmed. Check the key and try again.")
            return ManusKeyValidationFeedback(message: message, kind: response.isValid ? .success : .error)
        } catch {
            guard acceptsResponse(token: token, contextIsCurrent: contextIsCurrent) else { return nil }
            status = .externalFailed
            // Raw transport/provider errors may include sensitive request details.
            message = AppLocalized.text("settings.manus.validation.failed", fallback: "Connection check failed. Please try again later.")
            return ManusKeyValidationFeedback(message: message, kind: .error)
        }
    }

    private func acceptsResponse(token: UUID, contextIsCurrent: () -> Bool) -> Bool {
        guard requestToken == token else { return false }
        guard contextIsCurrent() else {
            invalidate()
            return false
        }
        return true
    }
}
