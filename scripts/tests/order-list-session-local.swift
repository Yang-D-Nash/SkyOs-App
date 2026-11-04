import Foundation
import Combine

// Compile-only ports for the actual OrderViewModel; no Firebase, account or network.
struct Order: Equatable { let id: String }
enum ToastStyle { case info }
func skydownDebugLog(_ values: Any...) {}
@MainActor protocol OrderServicing {
    func observeOrders(_ callback: @escaping @MainActor (Result<[Order], Error>) -> Void) -> () -> Void
}
@MainActor final class FirebaseOrderService: OrderServicing {
    nonisolated init() {}
    var callbacks: [@MainActor (Result<[Order], Error>) -> Void] = []
    var stops = 0
    func observeOrders(_ callback: @escaping @MainActor (Result<[Order], Error>) -> Void) -> () -> Void {
        callbacks.append(callback)
        return { self.stops += 1 }
    }
}
@MainActor final class AuthManager {
    struct User { let id: String }
    var userSession: User? = User(id: "A")
    var currentSessionIdentity = UUID()
    private let changes = PassthroughSubject<(userID: String?, epoch: UUID), Never>()
    var sessionIdentityChanges: AnyPublisher<(userID: String?, epoch: UUID), Never> {
        changes.prepend((userID: userSession?.id, epoch: currentSessionIdentity)).eraseToAnyPublisher()
    }
    func switchTo(_ uid: String?) {
        userSession = uid.map(User.init); currentSessionIdentity = UUID()
        changes.send((userID: uid, epoch: currentSessionIdentity))
    }
}
@main struct OrderListChecks {
    @MainActor static func main() {
        let service = FirebaseOrderService(), auth = AuthManager()
        let model = OrderViewModel(orderService: service)
        precondition(service.callbacks.isEmpty)
        model.bind(to: auth)
        precondition(service.callbacks.count == 1 && model.isLoading)
        service.callbacks[0](.success([Order(id: "A-first")]))
        precondition(model.orders == [Order(id: "A-first")])
        model.fetchOrders()
        service.callbacks[0](.success([Order(id: "stale-refresh")]))
        precondition(model.orders == [Order(id: "A-first")])
        auth.switchTo("B"); auth.switchTo("A")
        precondition(model.orders.isEmpty && model.isLoading)
        service.callbacks[1](.success([Order(id: "old-A")]))
        service.callbacks[2](.failure(NSError(domain: "test", code: 1)))
        precondition(model.orders.isEmpty && model.errorMessage == nil && model.isLoading)
        service.callbacks[3](.success([Order(id: "new-A")]))
        precondition(model.orders == [Order(id: "new-A")] && !model.isLoading)
        auth.switchTo(nil)
        service.callbacks[3](.success([Order(id: "after-logout")]))
        precondition(model.orders.isEmpty && !model.isLoading && model.errorMessage == nil)
        model.fetchOrders(); model.bind(to: auth)
        precondition(service.callbacks.count == 4 && service.stops == 4)
        print("PASS: actual OrderViewModel with simulated ports: refresh, A→B→A, stale success/error, logout, listener teardown; no SDK or UI execution.")
    }
}
