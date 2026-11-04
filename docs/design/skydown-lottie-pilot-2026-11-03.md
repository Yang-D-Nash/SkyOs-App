# Skydown motion pilot — 3 November 2026

Current continuation: [Lottie motion/flow pass — 4 November](skydown-lottie-motion-flows-2026-11-04.md)
adds Attention, stable playback slots and tested lifecycle policies. The three-/five-asset counts
and test scope below describe their historical checkpoints, not the latest six-asset state.

## Second local pass — AI, cart and optional tour

The original three-cue pilot below is now extended by two original vectors:
`skydown_confirmation.json` and `skydown_guidance.json`. Both platforms bundle the same five
files, now **17,220 bytes per platform** (artwork only). Runtime versions remain unchanged.

For consumers:

- The existing AI/Agent request-status card uses pending activity only in its existing active
  request phases. Idle, failed, blocked, confirmation-required, reconnect-waiting and completed
  states keep their existing text/meaning; an animation does not verify a saved action or payment.
- A short confirmation replaces the previous cart checkmark only after the local selection was
  successfully added. The message still explicitly says payment happens later in checkout.
  Cart failure/empty/adding states and navigation actions are unchanged; no extra wait is added.
- The optional guided tour gets a small 24-point orientation cue in its existing coach header.
  It plays once per step/session, not on every draft change. The final tour page gets confirmation
  of reaching the tour's end, not confirmation of any real AI request, workflow or order.
  No new floating bar or overlay covers form fields or navigation. Skipping and closing remain available.

For developers/owners:

- Shared state panels accept an optional activity-presentation slot whose default is absent;
  only the existing AI status consumer opts in. All other panels retain native indicators.
- `confirmation` and `guidance` are finite cues (36 authored frames at 30 fps) resting at 35/36.
  Only real activity cues (`signal`, `pending`) may loop. The iOS renderer reapplies tint when the
  cue changes, so reusable views do not silently inherit an untinted new animation.
- Native static fallbacks include the two new glyphs; reduced-motion/energy/viewport gates remain
  owned by the focused player adapters. No data model, quota, payment, draft, account or server
  state changed. No additional dependency, service plan, hosted asset or model request was introduced.
- The source guard now covers five-asset byte parity, a 24-KiB artwork budget, finite-cue behavior,
  existing added/loading state wiring and step/session-keyed tour playback. These source assertions
  do not establish runtime behavior or measured accessibility/performance.

Follow-up build/static evidence: `lottie-extension-{ios,android,static}.log` in the same SSD log
directory below; the final source runner is recorded in `lottie-extension-static-final.log`.
The full unsigned iOS Debug build and Android Debug compilation/resources/asset merge/Detekt
succeeded. All five copied iOS/linked Android JSON resources match source bytes, and license
notices are packaged on both sides. All 58 device-free source checks passed. These are not
functional player tests. Runtime/visual acceptance remains separate; no functional tests, installation,
push or live changes are authorized by this source pass.

## Scope and visual direction

Local source work only: in-app entry, music playback and direct-user chat on SwiftUI/Compose.
This is a focused pilot, not a redesign of every screen or proof of pixel-identical rendering.
No installation, Git push, store/server rollout, real messages, purchases or paid service activation.

The visual language is monochrome, cinematic and state-driven. Existing brand logos, imagery,
light-world surfaces, typography and navigation remain intact. There are no downloaded cartoon
animations, fake progress percentages, fabricated typing indicators or fixed waits before navigation.

| Cue | Actual trigger | Presentation | Boundary |
| --- | --- | --- | --- |
| Horizon | Entry logo is visible | One short light reveal behind the existing logo, no added layout row | In-app entry only; not the operating system's static launch screen |
| Signal | The selected preview is actually playing | Small waveform beside existing playback UI | Paused, failed or buffering media is not presented as playing |
| Pending | Existing send/connection loading state | Three restrained pulses beside the existing controls/status text | Not proof of receipt, delivery, peer presence, typing or completion |

## Reusable native integration

- iOS: `Utilities/Design/SkydownLottieAccent.swift`, with a typed cue, tint, local resource lookup,
  UIViewRepresentable renderer and native fallback. The host retains state and accessibility text.
- Android: `ui/component/SkydownLottieAccent.kt`, typed raw-resource cues and a Compose adapter.
  The existing foreground/energy policy is reused rather than adding background workers.
- Identical `skydown_horizon.json`, `skydown_signal.json` and `skydown_pending.json` are bundled
  under iOS `Resources/Motion` and Android `res/raw`. Three assets total 13,444 bytes per platform.
  This is artwork size only: the native player dependencies also increase build/download size.
- Assets use only simple vector shapes and opacity/scale keyframes, at 30 authored frames/s.
  No raster images, external URLs, fonts, masks, embedded scripts or remote dependencies in artwork.
- Cues use existing theme accents. Both entry overlays share width scale 1.5 and opacity 0.65;
  playback indicators share a 28 × 20 logical-point footprint. Light/dark state stays theme-owned.

## Accessibility, lifecycle and recovery

Reduced motion and energy-saving settings show a stable pose instead of motion. Foreground and
viewport gates pause animation, and disposal stops its player. The horizon does not loop; signal
and pending repeat only while their real presentation state exists. Missing/invalid resources
leave a native static glyph. Artwork is decorative, hidden from accessibility and does not add
touch targets. Existing button labels, status text, retry paths and errors remain authoritative.

These are source policies, not a measured frame-time, battery, contrast or screen-reader guarantee.
Future assets must be visually reviewed on both players before release, especially advanced Lottie
features whose rendering can differ. Do not replace every native spinner/button with Lottie.

## Costs and licensing

Airbnb Lottie iOS **4.6.1** and Android/Compose **6.7.1** are pinned, Apache-2.0 licensed runtimes.
The runtime license text is bundled as `LottieRuntimeNotices.txt` on iOS and
`assets/lottie_runtime_notices.txt` on Android. The three animations are original project vectors,
not LottieFiles marketplace downloads. No LottieFiles account, editor subscription, hosting/CDN,
telemetry service, Firebase Storage request or model request is needed to display them.

This does not remove existing Firebase/media/model operating costs. Runtime downloads during
development and app distribution still involve normal network traffic; no paid plan was activated.

LottieFiles' public-asset license is distinct from the commercial-use terms of its creation/editing
services. If community artwork is added later, record its exact source and license separately.
Do not assume a free editor plan covers commercial service use or upload private brand files publicly.

Primary references checked for this pilot:

- [Lottie iOS 4.6.1](https://github.com/airbnb/lottie-ios/releases/tag/4.6.1)
- [Lottie Android 6.7.1](https://github.com/airbnb/lottie-android/releases/tag/v6.7.1)
- [iOS reduced-motion behavior](https://github.com/airbnb/lottie-ios/blob/4.6.1/Sources/Public/Configuration/ReducedMotionOption.swift)
- [Compose integration](https://airbnb.io/lottie/#/android-compose)
- [LottieFiles plan/service distinction](https://help.lottiefiles.com/choosing-the-right-plan-for-you)
- [Lottie Simple License for public assets](https://lottiefiles.com/page/license)

## Verification and release gates

`node scripts/check_skydown_lottie_assets.mjs` checks byte parity, vector/size budgets, local-only
resource structure and targeted source policies. It is a static guard, not native playback testing.
Existing targeted media/shop, chat, layout and premium-motion source guards are also retained.

Local verification on the SSD:

- Android Debug Kotlin compilation, linked resources and Detekt completed successfully after
  the final edits. Initial invocation lacked the local SDK environment; the successful run used
  the existing SDK, without downloading/installing a replacement. The existing SDK XML v3/v4
  tooling warning remains; it is not a source error or a new Lottie warning.
- The complete device-free source guard runner (58 unique checks, including the new asset
  guard), Apple resource/plist syntax and diff whitespace checks completed successfully.
  The existing send-state source assertion was updated to inspect the new adapter's static
  reduced-motion path while retaining the disabled-send/material invariants. No check was removed
  or file-size budget raised. Swift syntax parsing also passed independently of the app build.
- iOS bundle inspection confirms the three JSON resources are copied under their expected
  filenames and byte-identical to source. The full unsigned iOS Debug build for a generic device
  succeeded with Lottie 4.6.1. The AppIntents metadata-extraction warning reports no framework
  dependency; it is not a build failure. No signed release artifact or installation was produced.
- Android's linked resource archive contains all three raw JSON files; the asset-merge build
  succeeded and contains the runtime notices. The iOS bundle notices are byte-identical to source.
- Logs: `/Volumes/SkyOS-Workspace/IDE/CI-2026-11-03/lottie-android-final.log`,
  `lottie-static-final.log`, `lottie-ios.log`. These are local build/static results, not remote CI.

Compilation evidence and remaining gates are recorded in the current execution checklist.
Functional tests were not authorized for this pilot and were not run. Before any future release:
verify entry without delay, play/pause/retry, chat send/failure/reconnect, Reduce Motion, battery
saver, background/foreground, clipped/off-screen views, local resource packaging, VoiceOver/TalkBack,
large text and native frame pacing. No user-visible performance guarantee follows from a build.

## Next scope (not implemented here)

Shop confirmation, AI work states and onboarding cues remain separate follow-up work. They must
consume confirmed feature/server state and never imply a paid order or finished AI action early.
Keep motion limited to meaningful feedback; cinematic media treatment remains native and separate
from a vector-animation player. Each future cue needs a purpose, lifecycle and fallback.
