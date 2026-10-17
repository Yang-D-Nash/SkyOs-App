# Quality pass: settings and device notifications

## Implemented scope

- Replaced the misleading notification toggle with system permission status and explicit actions.
  Not requested, denied, authorized, quiet/limited, temporary, unknown and initial loading have
  distinct presentations. Permission is not represented as guaranteed push delivery.
- Request failures stay visible; denying permission no longer automatically opens iOS Settings.
  Repeated authorization requests are guarded. Latest refresh wins over older asynchronous reads.
- Refresh on scene activation reflects changes after returning from iOS Settings.
- Extracted `NotificationPermissionStore` from `AppServices.swift`. System APIs remain in the
  adapter; SDK-free state and value/callback-only UI live in separate focused modules.
- Removed the redundant binary push badge from the settings hero. The precise state has one
  dedicated location rather than contradictory summaries.
- Added a reusable info row that falls back to stacked text for constrained widths/accessibility
  text sizes. Applied it to system language. No fixed text heights or scale-down are introduced.
- Localized appearance choice names and hero account/owner labels in DE/EN while retaining
  existing persisted appearance values. Other locale translations remain follow-up work.
- Extended static settings boundaries to cover new UI/state/adapter and prevent toggle regression.

## Verification and release boundary

- Settings/screen/shop static guards, localization plist syntax and whitespace checks passed.
- Final signed iOS Debug build passed after all layout/appearance changes:
  `/tmp/skyos-settings-quality-verified-build-20261017.log` (`BUILD SUCCEEDED`).
  No automated functional tests or visual/device acceptance performed.
- No Firebase data/Rules change, push notification sent, app installation or store operation.
- Permission being allowed does not verify APNs/FCM token sync or actual notification delivery.

## Next app-wide passes (not completed by this settings slice)

1. Home/discovery: every navigation destination, empty/loading/error state and action label.
2. Music/artist/video: playback interruption, embed failure, linked catalog and paging behavior.
3. Shop: customer color/size/quantity, availability, closed shop, cart and checkout recovery.
4. Community chat: access boundaries, reporting/blocking, empty states and keyboard behavior.
5. Settings: membership/restore, privacy/account deletion, support and owner/customer separation.
6. Cross-screen acceptance: large text, light/dark, reduced motion, VoiceOver and small displays.

These are acceptance scopes, not claims of new findings or a completed whole-app audit. The large
legacy Settings root and other feature roots still require incremental decomposition.
