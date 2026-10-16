import Foundation
import Combine

/// Owns one account-bound briefing request and its presentation state.
/// Invalidating drops local ownership; it does not cancel a server workflow.
@MainActor
final class HomeFounderBriefingStore: ObservableObject {
    @Published var presentation: FounderBriefingPresentation?
    @Published var errorMessage: String?
    @Published private(set) var modeInFlight: FounderBriefingMode?
    @Published private(set) var feedbackMessage: String?
    @Published private(set) var feedbackStyle: FounderBriefingFeedbackStyle = .success

    private let service: any FounderBriefingServing
    private var requestToken: UUID?

    init(service: any FounderBriefingServing) {
        self.service = service
    }

    @MainActor
    func invalidate() {
        requestToken = nil
        modeInFlight = nil
        presentation = nil
        feedbackMessage = nil
        feedbackStyle = .success
        errorMessage = nil
    }

    @MainActor
    func run(mode: FounderBriefingMode, uid: String?, isOwner: Bool, sessionIsCurrent: () -> Bool) async {
        guard modeInFlight == nil else { return }
        guard let uid, isOwner else {
            errorMessage = AppLocalized.text("home.owner.founder.error_login", fallback: "Please sign in first.")
            return
        }
        feedbackMessage = nil
        let token = UUID()
        requestToken = token
        modeInFlight = mode
        defer {
            if requestToken == token {
                modeInFlight = nil
                requestToken = nil
            }
        }
        do {
            let requestDate = Self.dateFormatter.string(from: Date())
            let requestId = "home-\(mode.rawValue)-\(token.uuidString)"

            let data: FounderBriefingResponse
            do {
                data = try await service.request(
                    uid: uid,
                    target: mode.rawValue,
                    date: requestDate,
                    requestID: requestId
                )
            } catch {
                guard requestToken == token,
                      sessionIsCurrent() else { return }
                if service.shouldRefreshClaims(after: error) {
                    await service.refreshClaims()
                    guard requestToken == token,
                          sessionIsCurrent() else { return }
                    data = try await service.request(
                        uid: uid,
                        target: mode.rawValue,
                        date: requestDate,
                        requestID: requestId
                    )
                } else {
                    throw error
                }
            }

            guard requestToken == token,
                  sessionIsCurrent() else { return }
            let text = mode == .privateBriefing ? data.privateText : data.groupText
            if text.isEmpty {
                feedbackMessage = AppLocalized.text("home.owner.founder.error_empty", fallback: "The briefing returned no content.")
                feedbackStyle = .error
                presentation = FounderBriefingPresentation(
                    mode: mode,
                    title: mode == .privateBriefing ?
                        AppLocalized.text("home.owner.founder.title_private", fallback: "Private intelligence") :
                        AppLocalized.text("home.owner.founder.title_group", fallback: "Team update"),
                    body: AppLocalized.text("home.owner.founder.error_empty_body", fallback: "The run completed, but no text was returned. Please try again."),
                    metaLine: data.metaLine,
                    isShareable: false
                )
                return
            }
            feedbackMessage = AppLocalized.text("home.owner.founder.success", fallback: "Briefing ready.")
            feedbackStyle = .success
            let metaLine = data.metaLine
            presentation = FounderBriefingPresentation(
                mode: mode,
                title: mode == .privateBriefing ?
                    AppLocalized.text("home.owner.founder.title_private", fallback: "Private intelligence") :
                    AppLocalized.text("home.owner.founder.title_group", fallback: "Team update"),
                body: text,
                metaLine: metaLine
            )
        } catch {
            guard requestToken == token,
                  sessionIsCurrent() else { return }
            let reason = (error as NSError).localizedDescription
                .trimmingCharacters(in: .whitespacesAndNewlines)
            let fallbackUnavailable = AppLocalized.text("home.owner.founder.error_unavailable", fallback: "Briefing is temporarily unavailable. Please try again shortly.")
            feedbackMessage = reason.isEmpty ? fallbackUnavailable : reason
            feedbackStyle = .error
            presentation = FounderBriefingPresentation(
                mode: mode,
                title: mode == .privateBriefing ?
                    AppLocalized.text("home.owner.founder.title_private", fallback: "Private intelligence") :
                    AppLocalized.text("home.owner.founder.title_group", fallback: "Team update"),
                body: reason.isEmpty ? fallbackUnavailable : reason,
                isShareable: false
            )
        }
    }


    private static let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = TimeZone(secondsFromGMT: 0)
        return formatter
    }()

}
