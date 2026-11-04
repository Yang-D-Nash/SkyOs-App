import SwiftUI

struct ProductionContactHint: View {
    let readiness: ProductionContactReadiness
    let colorScheme: ColorScheme
    private var key: String {
        switch readiness {
        case .name: return "production.contact.need_name"
        case .email: return "production.contact.need_email"
        case .consent: return "production.contact.need_consent"
        case .ready: return "production.contact.ready"
        }
    }
    var body: some View {
        Label(AppLocalized.text(key, fallback: "Complete name, email and contact permission. This does not book or pay for a production."),
              systemImage: readiness == .ready ? "checkmark.circle" : "info.circle")
            .font(AppTypography.bodyCaption)
            .foregroundStyle(AppColors.secondaryText(for: colorScheme))
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityIdentifier("production.contact.guidance")
    }
}
