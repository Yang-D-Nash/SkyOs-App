import Combine
import Foundation

/// One injected app workspace. All account events are atomic, synchronous and transport-free.
@MainActor final class YouTubePlaybackSession: ObservableObject {
    @Published private(set) var accountRevision: UInt64 = 0
    private let checkpoint: YouTubePlaybackCheckpoint
    private var observation: AnyCancellable?
    private var identity: Identity?
    private struct Identity: Equatable { let uid: String?; let epoch: UUID }

    init(checkpoint: YouTubePlaybackCheckpoint = .init()) { self.checkpoint = checkpoint }

    func bindAccounts(_ accounts: AnyPublisher<(userID: String?, epoch: UUID), Never>) {
        observation = accounts.sink { [weak self] account in
            self?.bindAccount(uid: account.userID, epoch: account.epoch)
        }
    }

    func bindAccount(uid: String?, epoch: UUID) {
        let next = Identity(uid: uid, epoch: epoch)
        guard identity != next else { return }
        checkpoint.reset()
        identity = next
        accountRevision &+= 1
    }

    func begin(videoID: String, token: String) -> YouTubePlaybackLease? {
        guard identity != nil else { return nil }
        return checkpoint.begin(videoID: videoID, token: token)
    }
    @discardableResult
    func receive(_ sample: YouTubePlaybackSample, lease: YouTubePlaybackLease) -> Bool {
        identity != nil && checkpoint.receive(sample, lease: lease)
    }
    func isCurrent(_ lease: YouTubePlaybackLease) -> Bool { identity != nil && checkpoint.isCurrent(lease) }
    func close(_ lease: YouTubePlaybackLease) { checkpoint.close(lease) }
}
