//
//  OrderView.swift
//  Skydown App
//
//  Created by Yang D. Nash on 23.08.25.
//

import SwiftUI

struct OrderView: View {
    let initialOrderID: String?
    init(initialOrderID: String? = nil) { self.initialOrderID = initialOrderID }
    @StateObject private var viewModel = OrderViewModel()
    @EnvironmentObject private var authManager: AuthManager
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @AppStorage("orders.postCheckoutHighlight") private var postCheckoutHighlight = ""
    private let sectionSpacing: CGFloat = 14
    @State private var presentation = OrdersPresentationState()
    @State private var scrollTarget: String?
    private var orderPageCount: Int { presentation.pageCount(total: viewModel.orders.count) }
    private var orderKeys: [String] { OrdersPresentationState.entryKeys(ids: viewModel.orders.map(\.id)) }
    private var pageBinding: Binding<Int> {
        Binding(get: { presentation.currentPage(total: viewModel.orders.count) },
            set: { presentation.move(to: $0, total: viewModel.orders.count); scrollTarget = "orders.overview" })
    }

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
                    if !viewModel.orders.isEmpty || (!viewModel.isLoading && viewModel.errorMessage == nil) {
                        OrdersHeroCard(
                            colorScheme: colorScheme,
                            orderCount: viewModel.orders.count,
                            completedCount: viewModel.orders.filter { $0.isCompleted }.count
                        )
                        .id("orders.overview")
                    }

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
                            message: AppLocalized.text("orders.scene.loading_hint", fallback: "Loading does not confirm payment."),
                            colorScheme: colorScheme, isLoading: true
                        )
                        .transition(orderStripTransition)
                    }
                    if let loadError = viewModel.errorMessage, !viewModel.isLoading {
                        SkydownStatePanel(
                            title: AppLocalized.text("orders.error.title", fallback: "Orders unavailable right now"),
                            message: loadError + "\n" + AppLocalized.text("orders.error.support_hint", fallback: "You will find support in Settings."),
                            colorScheme: colorScheme, systemImage: "exclamationmark.triangle",
                            actionTitle: AppLocalized.text("orders.retry", fallback: "Try again"),
                            action: { viewModel.fetchOrders() }, tone: .error
                        )
                        .transition(orderStripTransition)
                    }
                    if !viewModel.isLoading && viewModel.errorMessage == nil && viewModel.orders.isEmpty {
                        // Leer ohne Box und Icon-Kachel (Premium-Audit 04.12., wie Warenkorb).
                        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingPill) {
                            Text(AppLocalized.text("orders.empty.title", fallback: "No orders yet"))
                                .font(.inter(.title3).weight(.semibold)).foregroundStyle(AppColors.text(for: colorScheme))
                                .accessibilityAddTraits(.isHeader)
                            Text(AppLocalized.text("orders.empty.body", fallback: "New orders appear here automatically with the latest status.") + " " + AppLocalized.text("orders.empty.support_hint", fallback: "You can always find support in Settings."))
                                .font(.inter(.body)).foregroundStyle(AppColors.secondaryText(for: colorScheme))
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .transition(orderStripTransition)
                    }
                    if !viewModel.orders.isEmpty {
                        ForEach(Array(presentation.visibleRange(total: viewModel.orders.count)), id: \.self) { index in
                            let order = viewModel.orders[index]
                            let key = orderKeys[index]
                            OrdersOrderCard(
                                order: order,
                                colorScheme: colorScheme,
                                canManageOrders: canManageOrders,
                                isExpanded: Binding(get: { presentation.expanded.contains(key) }, set: { value in
                                    if value != presentation.expanded.contains(key) { presentation.toggle(key: key) }
                                })
                            )
                            .id(authManager.currentSessionIdentity)
                            .id(key)
                            .transition(orderCardTransition)
                            .animation(orderRowInsertionAnimation(index: index % OrdersPresentationState.pageSize), value: viewModel.orders.count)
                        }
                        if orderPageCount > 1 {
                            SkydownPageControls(page: pageBinding, pageCount: orderPageCount)
                        }
                    }
                }
                .scrollTargetLayout()
            }
            .scrollPosition(id: $scrollTarget, anchor: .top)
            .padding(.horizontal, SkydownLayout.screenHorizontalPadding)
            .padding(.top, SkydownLayout.screenTopPadding)
            .padding(.bottom, SkydownLayout.screenBottomPadding)
            .scrollIndicators(.hidden)
            .onAppear { viewModel.bind(to: authManager) }
            .onChange(of: viewModel.orders.map(\.id), initial: true) { _, _ in
                reconcilePresentation()
            }
            .onChange(of: viewModel.isLoading) { _, _ in reconcilePresentation() }
            .onChange(of: initialOrderID) { _, _ in reconcilePresentation() }
            .onChange(of: authManager.currentSessionIdentity) { _, _ in
                presentation = OrdersPresentationState(); scrollTarget = nil; postCheckoutHighlight = ""
            }
            .refreshable {
                viewModel.fetchOrders()
            }
            .background(SkydownScreenBackground(colorScheme: colorScheme, world: .shop))
            .navigationTitle(AppLocalized.text("orders.nav_title", fallback: "Orders"))
            .navigationBarTitleDisplayMode(.inline)
            // Ein Titel: Der Serifentitel trägt „Bestellungen“; die Leiste behält ihn nur für VoiceOver (wie Warenkorb).
            .toolbar(removing: .title)
            .skydownNavigationChrome(colorScheme: colorScheme)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    SkydownToolbarAction(
                        title: AppLocalized.text("common.close", fallback: "Close"),
                        systemImage: "xmark", prefersIconOnly: true,
                        action: { dismiss() }
                    )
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

    private func reconcilePresentation() {
        guard !viewModel.isLoading, viewModel.errorMessage == nil else { return }
        let ids = viewModel.orders.map(\.id)
        presentation.reconcile(ids: ids)
        if let index = presentation.focus(id: initialOrderID, ids: ids) {
            scrollTarget = OrdersPresentationState.entryKeys(ids: ids)[index]
        }
    }

}

#Preview {
    OrderView()
}
