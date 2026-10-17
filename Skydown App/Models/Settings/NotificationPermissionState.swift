/// System permission, not a promise of push delivery or a saved marketing preference.
enum NotificationPermissionState {
    case checking, notRequested, denied, authorized, quiet, temporary, unknown
}
