//
//  OrderViewModel.swift
//  Skydown App
//
//  Created by Yang D. Nash on 23.08.25.
//

import Foundation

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

    init(orderService: OrderServicing = FirebaseOrderService()) {
        self.orderService = orderService
        fetchOrders()
    }

    func fetchOrders() {
        isLoading = true
        errorMessage = nil
        stopObservingOrders?()

        stopObservingOrders = orderService.observeOrders { [weak self] result in
            guard let self else { return }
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

    private static func hasFinalPaymentStatus(_ status: String?) -> Bool {
        guard let normalized = status?.trimmingCharacters(in: .whitespacesAndNewlines).lowercased(), !normalized.isEmpty else {
            return false
        }
        return ["confirmed", "paid", "success", "succeeded"].contains(normalized)
    }

    deinit {
        stopObservingOrders?()
    }
}
