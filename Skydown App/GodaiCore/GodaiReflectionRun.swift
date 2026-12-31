import Foundation

extension GodaiReflection {
    /// Explicit second opinion only. Neither candidate is streamed or passed into the next prompt.
    @MainActor
    func run(unavailable: String, onPreview: (GodaiReply) -> Bool) async -> GodaiReply {
        guard valid else { return .clarification(hint) }
        guard GodaiDeviceModel.isAvailable, let profile = GodaiProfile.current else { return .local(unavailable) }
        guard onPreview(.streaming("", profile)), !Task.isCancelled else { return .cancelled }
        let a = await GodaiDeviceModel.answer(first, profile: profile, previous: []) { _ in !Task.isCancelled }
        guard !Task.isCancelled else { return .cancelled }
        guard let a, !a.isEmpty else { return .failed }
        guard verdict(a) != nil else { return .clarification(unresolved) }
        let b = await GodaiDeviceModel.answer(second, profile: profile, previous: []) { _ in !Task.isCancelled }
        guard !Task.isCancelled else { return .cancelled }
        guard let b, !b.isEmpty else { return .failed }
        guard let answer = resolve(a, b) else { return .clarification(unresolved) }
        return .generated(answer, profile)
    }
}
