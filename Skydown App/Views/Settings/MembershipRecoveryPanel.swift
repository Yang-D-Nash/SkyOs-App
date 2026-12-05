import SwiftUI

struct MembershipRecoveryPanel: View {
    let state: MembershipRecoveryState
    let isBusy: Bool
    let colorScheme: ColorScheme
    let onCheck: () -> Void
    var body: some View {
        VStack(alignment: .leading, spacing: SkydownLayout.stackSpacingPill) {
            if state.phase != .none {
                SkydownStatePanel(title: state.title, message: state.message, colorScheme: colorScheme,
                    isLoading: state.phase == .checking, tone: state.phase == .retry || state.phase == .review ? .warning : .neutral)
            }
            Button(AppLocalized.text("settings.membership_recovery_panel.check_purchase_status", fallback: "Kaufstatus prüfen"), action: onCheck).disabled(isBusy || state.phase == .checking)
        }
    }
}
