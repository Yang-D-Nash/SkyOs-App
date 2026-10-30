//
//  OrderView.swift
//  Skydown App
//
//  Created by Yang D. Nash on 23.08.25.
//

import SwiftUI

struct OrderView: View {
    let initialOrderID: String?
    @State private var initialOrderFocused = false
    init(initialOrderID: String? = nil) { self.initialOrderID = initialOrderID }
    @StateObject private var viewModel = OrderViewModel()
    @EnvironmentObject private var authManager: AuthManager
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @AppStorage("orders.postCheckoutHighlight") private var postCheckoutHighlight = ""
    private let sectionSpacing: CGFloat = 14
    @State private var orderPage = 0
    private var orderPageCount: Int { max(1, (viewModel.orders.count + 5) / 6) }
    private var currentOrderPage: Int { min(max(0, orderPage), orderPageCount - 1) }

    private var orderContentStateAnimation: Animation {
        SkydownMotion.preferredContentReveal(accessibilityReduceMotion: reduceMotion)
    }

    private var orderStripTransition: AnyTransition {
        reduceMotion ? .opacity : .opacity.combined(with: .move(edge: .top))
    }

    private var orderCardTransition: AnyTransition {
        reduceMotion ? .opacity : .opacity.combined(with: .move(edge: .bottom))
    }

    private func orderRowInsertionAnimation(index: Int) -> Animation {
        if reduceMotion {
            return .linear(duration: 0.01)
        }
        return .easeInOut(duration: 0.2).delay(Double(index) * 0.01)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVStack(alignment: .leading, spacing: sectionSpacing) {
                    OrdersHeroCard(
                        colorScheme: colorScheme,
                        orderCount: viewModel.orders.count,
                        completedCount: viewModel.orders.filter { $0.isCompleted }.count
                    )

                    if !postCheckoutHighlight.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                        OrdersPostCheckoutStrip(
                            colorScheme: colorScheme,
                            message: postCheckoutHighlight
                        ) {
                            postCheckoutHighlight = ""
                        }
                        .transition(orderStripTransition)
                    }

                    if viewModel.isLoading {
                        SkydownStatePanel(
                            title: AppLocalized.text("orders.loading.title", fallback: "Updating"),
                            message: AppLocalized.text("orders.loading.progress", fallback: "Loading orders…"),
                            colorScheme: colorScheme, isLoading: true
                        )
                        .transition(orderStripTransition)
                    } else if let loadError = viewModel.errorMessage {
                        SkydownStatePanel(
                            title: AppLocalized.text("orders.error.title", fallback: "Orders unavailable right now"),
                            message: loadError + "\n" + AppLocalized.text("orders.error.support_hint", fallback: "You will find support in Settings."),
                            colorScheme: colorScheme, systemImage: "exclamationmark.triangle",
                            actionTitle: AppLocalized.text("orders.retry", fallback: "Try again"),
                            action: { viewModel.fetchOrders() }
                        )
                        .transition(orderStripTransition)
                    } else if viewModel.orders.isEmpty {
                        SkydownStatePanel(
                            title: AppLocalized.text("orders.empty.title", fallback: "No orders yet"),
                            message: AppLocalized.text("orders.empty.body", fallback: "New orders appear here automatically with the latest status.") + "\n" + AppLocalized.text("orders.empty.support_hint", fallback: "You can always find support in Settings."),
                            colorScheme: colorScheme, systemImage: "shippingbox"
                        )
                        .transition(orderStripTransition)
                    } else {
                        ForEach(Array(viewModel.orders.dropFirst(currentOrderPage * 6).prefix(6).enumerated()), id: \.offset) { index, order in
                            OrdersOrderCard(
                                order: order,
                                colorScheme: colorScheme,
                                canManageOrders: canManageOrders
                            )
                            .id(order.id ?? "unidentified-order-\(currentOrderPage * 6 + index)")
                            .transition(orderCardTransition)
                            .animation(orderRowInsertionAnimation(index: index), value: viewModel.orders.count)
                        }
                        if orderPageCount > 1 {
                            SkydownPageControls(page: $orderPage, pageCount: orderPageCount)
                        }
                    }
                }
            }
            .padding(.horizontal, SkydownLayout.screenHorizontalPadding)
            .padding(.top, SkydownLayout.screenTopPadding)
            .padding(.bottom, SkydownLayout.screenBottomPadding)
            .scrollIndicators(.hidden)
            .onChange(of: viewModel.orders.map(\.id), initial: true) { _, _ in
                if let initialOrderID, !initialOrderFocused, let index = viewModel.orders.firstIndex(where: { $0.id == initialOrderID }) {
                    orderPage = index / 6; initialOrderFocused = true
                } else if initialOrderID == nil { orderPage = 0 }
            }
            .refreshable {
                viewModel.fetchOrders()
            }
            .background(backgroundGradient.ignoresSafeArea())
            .navigationTitle(AppLocalized.text("orders.nav_title", fallback: "Orders"))
            .navigationBarTitleDisplayMode(.inline)
            .skydownNavigationChrome(colorScheme: colorScheme)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    SkydownBrandActionButton(
                        title: AppLocalized.text("common.done", fallback: "Fertig"),
                        accent: AppColors.accent(for: colorScheme),
                        colorScheme: colorScheme,
                        role: .muted,
                        font: .subheadline.weight(.semibold),
                        cornerRadius: SkydownLayout.denseRadius,
                        verticalPadding: 8,
                        expandToFullWidth: false,
                        action: { dismiss() }
                    )
                    .skydownInteractiveFeedback()
                }
            }
        }
        .animation(orderContentStateAnimation, value: viewModel.isLoading)
        .animation(orderContentStateAnimation, value: viewModel.errorMessage != nil)
        .animation(orderContentStateAnimation, value: viewModel.orders.isEmpty)
        .animation(orderContentStateAnimation, value: viewModel.orders.count)
        .fancyToast(isPresented: $viewModel.showToast,
                    message: viewModel.toastMessage,
                    style: viewModel.toastStyle)
    }

    private var canManageOrders: Bool {
        authManager.userSession?.isPlatformOwner == true
    }

    private var backgroundGradient: LinearGradient {
        LinearGradient(
            colors: [
                AppColors.primaryBackground(for: colorScheme),
                AppColors.accent(for: colorScheme).opacity(0.14),
                AppColors.accentMystic(for: colorScheme).opacity(0.10),
                AppColors.primaryBackground(for: colorScheme)
            ],
            startPoint: .top,
            endPoint: .bottom
        )
    }
}

#Preview {
    OrderView()
}
