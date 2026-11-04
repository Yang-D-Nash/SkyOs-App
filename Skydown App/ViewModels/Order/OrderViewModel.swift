//
//  OrderViewModel.swift
//  Skydown App
//
//  Created by Yang D. Nash on 23.08.25.
//

import Foundation
import Combine

@MainActor
class OrderViewModel: ObservableObject {
    @Published var orders: [Order] = []
    @Published var isLoading = false
    @Published var errorMessage: String?

    @Published var toastMessage = ""
    @Published var showToast = false
    @Published var toastStyle: ToastStyle = .info
    private let orderService: OrderServicing
    private var stopObservingOrders: (() -> Void)?
    private var generation = UUID()
    private var sessionObservation: AnyCancellable?
    private weak var authManager: AuthManager?

    func bind(to authManager: AuthManager) {
        guard self.authManager !== authManager else { return }
        self.authManager = authManager
        sessionObservation = authManager.sessionIdentityChanges.sink { [weak self] event in
            guard let self else { return }
            self.generation = UUID()
            self.stopObservingOrders?(); self.stopObservingOrders = nil
            self.orders = []; self.errorMessage = nil; self.isLoading = false
            self.showToast = false; self.toastMessage = ""
            if event.userID != nil { self.fetchOrders() }
        }
    }

    init(orderService: OrderServicing = FirebaseOrderService()) {
        self.orderService = orderService
    }

    func fetchOrders() {
        guard let authManager, authManager.userSession?.id != nil else { return }
        generation = UUID()
        let request = generation
        let epoch = authManager.currentSessionIdentity
        isLoading = true
        errorMessage = nil
        stopObservingOrders?()

        stopObservingOrders = orderService.observeOrders { [weak self] result in
            guard let self, self.generation == request,
                  self.authManager?.currentSessionIdentity == epoch else { return }
            self.isLoading = false

            switch result {
            case .success(let orders):
                self.errorMessage = nil
                self.orders = orders
            case .failure(let error):
                skydownDebugLog("Dev Fehler fetchOrders:", error.localizedDescription)
                self.orders = []
                self.errorMessage = Self.userFacingListLoadError(error)
            }
        }
    }


    private static func userFacingListLoadError(_ error: Error) -> String {
        let ns = error as NSError
        if ns.domain == NSURLErrorDomain {
            switch ns.code {
            case NSURLErrorNotConnectedToInternet, NSURLErrorNetworkConnectionLost, NSURLErrorTimedOut, -1009:
                return "Keine Verbindung. Bestellungen koennen gerade nicht geladen werden."
            default:
                break
            }
        }
        return "Bestellungen konnten gerade nicht geladen werden. Bitte spaeter erneut."
    }

    deinit {
        stopObservingOrders?()
    }
}
