# App Review Reply - Version 1.0 Build 10046

Review context:

- Submission ID: `3b976f23-7763-4857-89a5-2b0e799086df`
- Review date: `2026-06-15`
- Review device: `iPad Air 11-inch (M3)`
- Version rejected by Apple: `1.0 (10045)`
- New build uploaded: `1.0.0 (10046)`
- Current blocker: Guideline `2.1(a)` for launch unresponsive

## 2026-06-15 Launch Hardening

Implemented for build `10046`:

- Default production launch now opens the interactive landing screen immediately.
- The intro video / AVPlayer launch path is no longer used on normal app launch.
- The intro video is only reachable through an explicit internal launch argument, so App Review and users cannot be blocked by video playback or a missing playback-completion callback.
- The landing screen has a stable accessibility identifier (`launch.landing.root`) for launch smoke verification.
- iOS build number was bumped from `10045` to `10046`.

Verification performed:

- Release simulator build passed for iPad Air 11-inch (M4), iPadOS 26.5 simulator.
- Fresh install and launch passed on iPad Air 11-inch (M4), iPadOS 26.5 simulator.
- Screenshot captured after 4 seconds shows the app at the interactive landing screen: `/private/tmp/skydown-launch-10046-final.png`.
- App process remained running after launch without crash or hang.
- App Store Connect upload succeeded for build `10046` at 2026-06-15 14:42 CEST.

## Reply Text

```text
Hello App Review,

Thank you for the review details. We have uploaded a new build, 1.0.0 (10046), to address the Guideline 2.1(a) launch issue.

In build 10046, the default production launch path now opens directly to the interactive landing screen. The app no longer waits for the intro video / AVPlayer completion path before becoming usable, which could leave the app appearing unresponsive if video playback did not complete or the playback callback was not delivered.

The intro video path is no longer used for normal user or App Review launches. It is only available through an explicit internal launch argument. This means a clean install should immediately show the usable landing screen with Home, Music, Merch, and the other main navigation options.

We verified the fix with a Release build on an iPad Air 11-inch simulator running iPadOS 26.5 by uninstalling the app, installing build 10046 fresh, launching it, and confirming that the interactive landing screen appeared after launch and the process remained running.

Please review the new build 1.0.0 (10046).

Thank you.
```

## App Store Connect Notes

Add this to **App Review Information** as well as the reply thread:

```text
For launch verification: Please use build 1.0.0 (10046). On a clean install, the app now opens directly to the interactive landing screen and does not wait for intro video playback before becoming usable.

The prior AI data-sharing consent changes from build 10045 are retained in this build.
```
