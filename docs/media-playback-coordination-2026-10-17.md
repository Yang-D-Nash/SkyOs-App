# Shared media playback coordination

## Purpose

The app can present music previews, native video and partner embeds from multiple sections. A local player must never be allowed to continue audibly behind another media surface.

## Contract

- `SkydownMediaPlaybackCoordinator` is the one small, shared playback boundary.
- A native player owns a `SkydownMediaPlaybackRegistration`, activates it immediately before playback and deactivates it on user stop, completion or teardown.
- Activation pauses every other registered in-app player. The callback must only pause/reset local UI state; it must not reactivate itself.
- Embedded WebKit surfaces register a pause callback using `WKWebView.pauseAllMediaPlayback`. Because third-party web players do not expose a reliable native play event, their navigation is treated as activation; a later native player still pauses them.
- App inactive/background lifecycle states call `stopAll()`.

## Current coverage

- Track previews (`AudioPlayerManager`)
- Home native video preview
- Video hub native player
- Full-screen Home native video
- YouTube-style and Spotify WebKit embeds

## Deliberate boundary

This is coordination for playback inside the app. It cannot pause media already handed off to external apps or browsers. The static check validates source-level participation only; real-device media, interruption and network validation remain release checks.
