import SwiftUI

@MainActor struct OwnerNetReviewView: View {
    @EnvironmentObject private var authManager: AuthManager
    @Environment(\.colorScheme) private var scheme
    @State private var epoch = OwnerSessionContext.revision
    @State private var observer: NSObjectProtocol?
    @State private var store: OwnerNetReviewStore?
    @State private var state = OwnerNetReviewState()
    @State private var confirms = false
    private var context: OwnerNetReviewContext? {
        guard let user = authManager.userSession, user.isPlatformOwner, let uid = user.id, !uid.isEmpty else { return nil }
        return .init(uid: uid, epoch: epoch)
    }
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: SkydownLayout.sectionSpacing) {
                SkydownWorkspaceHeader(section: "Owner / Apple", title: netCopy("title", "Apple net revenue"),
                    message: netCopy("intro", "Review reported proceeds before approving a financing pool. This does not credit a customer."), colorScheme: scheme)
                if context != nil {
                    status
                    if state.phase != .unavailable {
                        SkydownBrandActionButton(title: netCopy("reload", "Reload reports"), systemImage: "arrow.clockwise",
                            accent: AppColors.accent(for: scheme), colorScheme: scheme, role: .muted,
                            isEnabled: !state.busy, isLoading: state.phase == .loading) { Task { await store?.load() } }
                        if let review = state.review {
                            OwnerNetReviewDetails(review: review)
                            if state.phase == .review && review.status == "ready" {
                                Toggle(netCopy("pooled", "I approve shared financing for verified purchases, not individual proceeds attribution."), isOn: pooled)
                                Toggle(netCopy("not_payout", "I understand that reported net is not confirmed bank payout."), isOn: notPayout)
                                SkydownBrandActionButton(title: netCopy("approve", "Approve financing pool"), systemImage: "lock.shield",
                                    accent: AppColors.accent(for: scheme), colorScheme: scheme, isEnabled: store?.canApprove == true) { confirms = true }
                            }
                        }
                        if !state.reports.isEmpty {
                            Text(netCopy("scope", "Up to 10 recent reports. Updates only when you reload.")).font(AppTypography.bodyCaption)
                            ForEach(state.reports) { report in
                                Button { confirms = false; Task { await store?.inspect(report.reportKey) } } label: {
                                    HStack {
                                        Label(report.reportMonth, systemImage: "doc.text.magnifyingglass")
                                        Spacer(); Image(systemName: "chevron.right")
                                    }.frame(minHeight: SkydownActionTokens.minimumTarget)
                                }.disabled(state.busy)
                            }
                        } else if state.phase == .list {
                            Text(netCopy("empty", "No imported reports in this query."))
                        }
                    }
                } else { Text(netCopy("owner_only", "Only the owner can access these records.")) }
            }
            .padding(SkydownLayout.screenHorizontalPadding)
        }
        .background(SkydownScreenBackground(colorScheme: scheme, world: .administration))
        .navigationTitle(netCopy("title", "Apple net revenue")).navigationBarTitleDisplayMode(.inline)
        .skydownNavigationChrome(colorScheme: scheme)
        .confirmationDialog(netCopy("confirm", "Approve this financing pool?"), isPresented: $confirms, titleVisibility: .visible) {
            Button(netCopy("approve", "Approve financing pool")) { Task { await store?.approve() } }
            Button(AppLocalized.text("common.cancel", fallback: "Cancel"), role: .cancel) {}
        } message: { Text(netCopy("confirm_body", "No customer credit. No budget increase. The server checks this exact report and policy again.")) }
        .task(id: context) {
            store?.invalidate(); confirms = false; state = .init()
            let auth = authManager
            let model = OwnerNetReviewStore(service: OwnerNetReviewGateway(), current: {
                guard let user = auth.userSession, user.isPlatformOwner, let uid = user.id, !uid.isEmpty else { return nil }
                return .init(uid: uid, epoch: OwnerSessionContext.revision)
            })
            model.onChange = { state = $0 }; store = model; model.bind(context); await model.load()
        }
        .onAppear {
            epoch = OwnerSessionContext.revision
            observer = OwnerSessionContext.observe { store?.invalidate(); confirms = false; epoch = OwnerSessionContext.revision }
        }
        .onDisappear { store?.invalidate(); store = nil; if let observer { NotificationCenter.default.removeObserver(observer) }; observer = nil }
    }
    private var pooled: Binding<Bool> { Binding(get: { state.pooled }, set: { store?.acknowledge(pooled: $0, notPayout: state.notPayout) }) }
    private var notPayout: Binding<Bool> { Binding(get: { state.notPayout }, set: { store?.acknowledge(pooled: state.pooled, notPayout: $0) }) }
    @ViewBuilder private var status: some View {
        switch state.phase {
        case .unavailable:
            SkydownStatePanel(title: netCopy("unavailable", "Not connected yet"),
                message: netCopy("unavailable_body", "Local preparation only. No revenue or payout has been verified. Approval remains disabled."), colorScheme: scheme, tone: .warning)
        case .failed:
            SkydownStatePanel(title: netCopy("failed", "Could not load"), message: netCopy("failed_body", "Check access and connection. This does not mean there are no reports."), colorScheme: scheme, tone: .error)
        case .needsCheck:
            SkydownStatePanel(title: netCopy("needs_check", "Outcome needs checking"),
                message: netCopy("needs_check_body", "Approval may have been saved. Inspect the report again before taking action. No automatic retry."), colorScheme: scheme, tone: .warning)
        case .expired:
            SkydownStatePanel(title: netCopy("expired", "Review expired"),
                message: netCopy("expired_body", "Inspect this report again before approving. Nothing was submitted."), colorScheme: scheme, tone: .warning)
        case .confirmed:
            SkydownStatePanel(title: netCopy("confirmed", "Pool approval confirmed"),
                message: netCopy("confirmed_body", "The server confirmed the pool. No customer credit or budget increase was performed."), colorScheme: scheme, tone: .success)
        case .loading, .submitting:
            SkydownStatePanel(title: netCopy("checking", "Checking server state"), message: netCopy("wait", "Please wait. Do not repeat this action."), colorScheme: scheme, isLoading: true)
        default: EmptyView()
        }
    }
}

func netCopy(_ key: String, _ fallback: String) -> String { AppLocalized.text("owner.net.\(key)", fallback: fallback) }
