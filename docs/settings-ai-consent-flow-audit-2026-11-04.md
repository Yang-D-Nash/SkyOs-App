# Active Android AI-consent flow — 4 November 2026

Local follow-up to the whole-app flow audit. No real consent/account write, model request,
installation, push, store change or deployment was performed.

## Finding and correction

The active Settings AI-consent save action previously set its busy flag inside a launched
coroutine, had no operation/session identity around its UI updates, and did not clear the busy
flag on canonical session replacement. A late success or failure could therefore update feedback
for another account (including a new A session after A → B → A). The Firebase repository already
scoped its transport result; this did not protect the view model's unguarded failure handling.

`SettingsViewModel.saveAiAccessConsent` now:

1. Synchronizes its observed canonical session epoch, captures `AppSessionStore.SessionLease`,
   and reserves a focused `SettingsAccountSaveGate` attempt synchronously before launching.
2. Rejects double taps and any save while profile saving, logout or deletion is active.
3. Checks operation identity, canonical lease and displayed account before the write and after
   both asynchronous result and profile refresh. Stale success, failure and completion do not
   change the replacement account's UI or release its active save.
4. Uses the refreshed canonical account flag instead of overwriting it with an older returned
   user snapshot. A contradictory refreshed state is shown as a warning, not a false success.
5. Clears old save busy/error/feedback on canonical epoch changes, even when the final UID is
   again A. A request already submitted to the server is not claimed to be rolled back.

The Settings screen now synchronizes the consent draft independently, keyed by the existing
canonical epoch, current user ID and actual consent flag. Unrelated name/bio/profile metadata
refreshes no longer overwrite an unsaved toggle. Failed saves do not overwrite that local draft;
a genuinely changed account/server consent state intentionally replaces it. No automatic retry.

## Scope and evidence

- Focused production helper: `ui/model/SettingsAccountSaveGate.kt` (SDK-free operation latch).
- `SettingsAccountSaveGateTest` has four targeted tests: duplicate admission, busy/stale-context
  rejection, delayed A → B → A result unable to publish/release a new operation, and an already
  finished attempt unable to release another attempt. It uses the production canonical in-memory
  `AppSessionStore`; no Firebase SDK or actual account is initialized.
- The coordinating parent audit records the exact Android test command/result and native build.
  These helper tests do not instantiate the production Settings view model or verify Firebase
  transport/UI lifecycle on a device.
- Profile/owner session source guard now inspects synchronous reservation, canonical lease,
  stale-result/finally protection and independent consent draft keys. Settings size/boundary and
  diff whitespace checks pass; no file-size budget was raised.

The unused legacy Settings `saveProfile` method was intentionally not refactored in this small
active-flow correction. Sign-out and deletion authorities were not changed. Other unrelated
owner/workflow/settings async paths still require their own audit; this is not a claim that the
entire legacy Settings root or account system is now fully accepted.
