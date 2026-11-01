# Premium interaction pass · 30.10.2026

Status: local source work on Yotta, not a release or full-app visual acceptance.
No installation, Git push, store upload, cloud deployment, model request or functional test.

## Product direction

Urban Cinema, Clear Control: media and world-specific light carry the brand.
Motion explains an entrance, selection or actual state change. Reading, chatting,
forms and checkout remain stable; decorative motion never confirms a payment,
saved record, delivery or successful AI execution.

This pass builds on existing native SwiftUI/Compose timing, press feedback, scene
transitions and atmospheric worlds. It adds no animation framework, downloaded
media, background polling or permanent decorative frame loop.

## Implemented changes

| Surface | This pass | Limits |
| --- | --- | --- |
| Shared brand headers | One finite traveling edge reflection; Home's immersive stage shows only the upper part, not a closed frame | Once per mounted hero, not guaranteed on every tab visit; scrolling/remounting may create a new instance |
| Home / music / video / shop | Existing shared hero callers inherit the reflection | Does not redesign the entire screen or prove identical layouts |
| Artist / studio | Existing hero callers inherit the reflection; iOS artist playback gets a bounded acknowledgement instead of an infinite loop | Hero usage differs by platform; ordinary iOS artist pages do not all use the studio hero |
| iOS shared segmented controls | Shared micro-interaction timing; respects Reduce Motion instead of an unconditional spring | Not a whole-app audit of every legacy spring |
| iOS track rows | Selection/playback transitions respect Reduce Motion | Playback behavior and provider calls unchanged |
| Android world lighting | Animated values read in drawing rather than composition; static geometry remains cached | No measured FPS, memory or energy result claimed |
| Android motion preference | One settings-observer set per themed root, live scale changes, resume fallback and disposal cleanup | Standalone components retain their own fallback; energy observers remain per mounted hero |
| AI / chat / settings / owner flows | Keep existing native control feedback and state components; common Android motion-policy improvements apply to their consumers | No arrival-light header added to these utility areas; their individual motion/UX review remains open |

## Arrival-light contract

The two `SkydownArrivalLight` components share five numeric tokens:

| Token | Value |
| --- | --- |
| Initial delay | 100 ms |
| Single pass duration | 900 ms |
| Edge width | 1.5 native layout units |
| Peak accent alpha | 0.42 |
| Upper-edge fraction for immersive stages | 0.35 |

The band travels horizontally from outside the leading edge to outside the
trailing edge. Its outline is decorative only: it does not cover the text body,
alter hit testing, reserve layout space or modify the original image.

Conditions: enabled, foreground/resumed, motion permitted, no power-saving mode.
iOS also suppresses this decoration for reduced transparency/increased contrast.
The effect is at most once per mounted instance; interruption can consume that
one pass rather than causing automatic repeated effects. Hidden/offscreen SwiftUI
tab/viewport eligibility is not an explicit per-screen visibility signal here.

On Android the animation value is read inside drawing; on iOS a dedicated
Animatable decoration interpolates without storing animation state in feature
ViewModels. None of these values are sent to Firebase or persisted as user data.

## Screen-by-screen continuation

The following are still work, not implied completion:

1. Home: verify the light hierarchy, first-action clarity and entrance under large
   type. Check that the open-stage top reflection never looks like a new box.
2. Music/video: playback/category/expanded states and transitions must match the
   real selection; do not replace genuine playback feedback with fake activity.
3. Shop: review variant/image changes, cart acknowledgement and real loading/
   empty/error states. No animated prices or speculative payment-success signals.
4. Chat/AI: sending/pending/error/streaming states should be readable without
   moving the composer, stealing focus or animating the entire message history.
5. Settings/admin: calm disclosures, explicit saving/error feedback, no decorative
   loops or fake loading percentages around sensitive controls.
6. Optional onboarding: maintain its separate read/practice modes and accessible
   return paths; do not reintroduce an additional global toolbar.

## Verification and acceptance

`check_premium_motion_boundaries.mjs` checks token agreement, bounded source size,
targeted policy hooks and shared-header integration. It is a source guard, not
animation rendering, runtime correctness, access-control or performance proof.

Local Android compilation/Detekt and generic iOS builds are recorded separately
in the execution checklist. Functional tests remain operator-controlled.

Before release, the operator still needs to inspect actual motion on both
platforms: foreground/background, power-saving, live Reduce Motion changes,
screen switching, scrolling, light/dark mode, large text and assistive technology.
Profile low- and high-refresh devices before claiming smooth 60/120 fps or low
energy use. Static checks and a successful build cannot establish these claims.

## Primary references

- [Apple: Motion](https://developer.apple.com/design/human-interface-guidelines/motion)
- [Apple: Reduced Motion evaluation criteria](https://developer.apple.com/help/app-store-connect/manage-app-accessibility/reduced-motion-evaluation-criteria)
- [Android: Compose animation guide](https://developer.android.com/develop/ui/compose/animation/quick-guide)
- [Android: Composition, layout and drawing phases](https://developer.android.com/develop/ui/compose/performance/phases)

Our short finite edge-reflection design and numeric timings are product choices,
not Apple/Google requirements or certification of a “2027 standard.”
