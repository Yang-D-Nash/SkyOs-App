import SwiftUI

/// One retained footer, fitted to its content and capped independently of the product scroll.
struct MerchDetailPurchaseViewport<Footer: View>: ViewModifier {
    @Environment(\.colorScheme) private var colorScheme
    @State private var viewportHeight: CGFloat = 0
    @State private var footerHeight: CGFloat = 0
    private let footer: Footer

    init(@ViewBuilder footer: () -> Footer) { self.footer = footer() }

    private var maximumHeight: CGFloat {
        viewportHeight > 0 ? viewportHeight * 0.55 : 240
    }

    private var fittedHeight: CGFloat {
        min(footerHeight > 0 ? footerHeight : maximumHeight, maximumHeight)
    }

    func body(content: Content) -> some View {
        content
            .safeAreaInset(edge: .bottom, spacing: SkydownLayout.stackSpacingNone) {
                ScrollView(.vertical) {
                    footer
                        .frame(maxWidth: .infinity)
                        .fixedSize(horizontal: false, vertical: true)
                        .onGeometryChange(for: CGFloat.self) { geometry in geometry.size.height } action: { height in
                            if height.isFinite, height > 0, abs(height - footerHeight) > 0.5 {
                                footerHeight = height
                            }
                        }
                }
                .scrollBounceBehavior(.basedOnSize)
                .frame(height: fittedHeight)
                // SKYDOWN Deep: deckende Fläche bis zur Unterkante, nach oben weicher Übergang statt harter Kante.
                .background {
                    let base = AppColors.primaryBackground(for: colorScheme)
                    VStack(spacing: 0) {
                        LinearGradient(colors: [base.opacity(0), base], startPoint: .top, endPoint: .bottom).frame(height: 44)
                        base
                    }
                    .padding(.top, -44).ignoresSafeArea(edges: .bottom).allowsHitTesting(false)
                }
                .accessibilityIdentifier("shop.detail.purchase_bar")
            }
            // Outside the inset: its own height must not become the next viewport constraint.
            .onGeometryChange(for: CGFloat.self) { geometry in geometry.size.height } action: { height in
                if height.isFinite, height > 0, abs(height - viewportHeight) > 0.5 {
                    viewportHeight = height
                }
            }
    }
}
