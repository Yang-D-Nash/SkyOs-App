import SwiftUI

/// Visual semantics only. Feature state, never this enum, establishes success.
enum SkydownFeedbackTone {
    case neutral, success, warning, error

    func accent(for scheme: ColorScheme) -> Color {
        switch self {
        case .neutral: return AppColors.accent(for: scheme)
        case .success: return AppColors.success(for: scheme)
        case .warning: return AppColors.accentHighlight(for: scheme)
        case .error: return AppColors.error(for: scheme)
        }
    }
    var symbol: String {
        switch self {
        case .neutral: return "info.circle"
        case .success: return "checkmark.circle"
        case .warning: return "exclamationmark.triangle"
        case .error: return "exclamationmark.circle"
        }
    }
    var description: String {
        switch self {
        case .neutral: return AppLocalized.text("feedback.state.neutral", fallback: "Information")
        case .success: return AppLocalized.text("feedback.state.success", fallback: "Success")
        case .warning: return AppLocalized.text("feedback.state.warning", fallback: "Please note")
        case .error: return AppLocalized.text("feedback.state.error", fallback: "Error")
        }
    }
}
