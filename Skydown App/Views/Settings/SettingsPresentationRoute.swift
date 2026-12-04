import Foundation

enum OwnerConsoleArea: String, CaseIterable, Identifiable {
    case ops
    case aiRuntime
    case governance

    var id: String { rawValue }
}

// Feature-owned presentation identity; no navigation state or side effects.
enum SettingsEditableImageTarget: String, Identifiable, Equatable {
    case homeHeader
    case musicHubHeader
    case shopHeader
    case videoHeader

    var id: String { rawValue }
}

enum SettingsPresentedSheet: Identifiable, Equatable {
    case login(AuthEntryContext)
    case registration
    case orders
    case profileEditor
    case appGuide
    case termsAndConditions
    case privacyPolicy
    case termsOfService
    case subscriptionTerms
    case aiUsageNotice
    case imprintInfo
    case openSourceLicenses
    case supportRequest
    case adminWorkspace(SettingsAdminWorkspaceSection)
    case editableImage(SettingsEditableImageTarget)

    var id: String {
        switch self {
        case .login(let context):
            return "login-\(context.rawValue)"
        case .registration:
            return "registration"
        case .orders:
            return "orders"
        case .profileEditor:
            return "profileEditor"
        case .appGuide:
            return "appGuide"
        case .termsAndConditions:
            return "termsAndConditions"
        case .privacyPolicy:
            return "privacyPolicy"
        case .termsOfService:
            return "termsOfService"
        case .subscriptionTerms:
            return "subscriptionTerms"
        case .aiUsageNotice:
            return "aiUsageNotice"
        case .imprintInfo:
            return "imprintInfo"
        case .openSourceLicenses:
            return "openSourceLicenses"
        case .supportRequest:
            return "supportRequest"
        case .adminWorkspace(let section):
            return "adminWorkspace-\(section.rawValue)"
        case .editableImage(let target):
            return "editableImage-\(target.rawValue)"
        }
    }
}
