import SwiftUI

struct HomeProductivityMutationFeedback: ViewModifier {
    @ObservedObject var store: HomeProductivityMutationStore
    var showsSavingInset = true
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        content
            .disabled(store.isSaving)
            .interactiveDismissDisabled(store.isSaving)
            .safeAreaInset(edge: .bottom) {
                if store.isSaving && showsSavingInset {
                    HStack {
                        if reduceMotion { Image(systemName: "hourglass").accessibilityHidden(true) }
                        else { ProgressView().accessibilityHidden(true) }
                        Text(AppLocalized.text("home.mutation.saving", fallback: "Saving changes…"))
                    }
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(.regularMaterial)
                }
            }
            .animation(reduceMotion ? nil : SkydownMotion.statusTransition, value: store.isSaving)
            .alert(
                AppLocalized.text("home.mutation.error", fallback: "Changes could not be saved"),
                isPresented: Binding(
                    get: { store.errorMessage != nil },
                    set: { if !$0 { store.errorMessage = nil } }
                )
            ) {
                Button(AppLocalized.text("common.done", fallback: "Done"), role: .cancel) {
                    store.errorMessage = nil
                }
            } message: {
                Text(store.errorMessage ?? "")
            }
    }
}
