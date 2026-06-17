# Apple App Review 5.2.3 Evidence Pack

Use this packet when App Review asks for documentary evidence for third-party
audio/video/catalog/discovery features.

Submission:

- App: `22kydwn`
- Bundle ID: `com.skydown.ios`
- Current review build: `1.0 (10039)`
- App Store Connect Submission ID: `3b976f23-7763-4857-89a5-2b0e799086df`

## What To Attach In App Review Information

Attach a single PDF or ZIP containing:

1. This summary, completed with final names and dates.
2. Signed authorization letters for each artist, label, channel owner, or other rights holder.
3. Screenshots proving the app/operator has approved developer access:
   - Spotify Developer Dashboard app page
   - any platform permission/app-review approval screens, if available
   - Google Cloud / YouTube API project page only if YouTube is actually used
4. Screenshots or documents proving artist/channel ownership or management rights:
   - Spotify for Artists team/member page
   - YouTube Studio permissions/channel owner page
   - label, distributor, or manager confirmation
   - Apple Developer/App Store Connect group membership, if relevant
5. A technical explanation that the app does not download, save, convert, rehost, or sell access to
   third-party audio/video content.

Developer/API access is useful supporting evidence, but Apple usually needs rights-holder permission
too. If a label, distributor, publisher, manager, or channel owner controls the recording, video,
composition, or account, include that party's authorization.

## Rights Holder Matrix

Fill one row per artist/content owner.

| Artist / Rights holder | Role | Content covered | Proof attached | Signed authorization | Notes |
| --- | --- | --- | --- | --- | --- |
| `[Artist name]` | `[artist / label / manager / channel owner]` | `[tracks, videos, artist profile, catalog links]` | `[screenshot/document filename]` | `[yes/no]` | `[scope]` |
| `[Artist name]` | `[artist / label / manager / channel owner]` | `[tracks, videos, artist profile, catalog links]` | `[screenshot/document filename]` | `[yes/no]` | `[scope]` |

## Technical Use Summary

The app uses official provider integrations only for authorized artist and content surfaces.

- Build `1.0 (10039)` hides the Music, Video, Spotify, YouTube, and social-discovery surfaces from
  the submitted review binary while rights documentation is being reviewed.
- The app does not provide a general Spotify, YouTube, or third-party streaming catalog.
- If YouTube is not used in the submitted build, say that explicitly and do not attach unrelated
  YouTube evidence.
- The app-managed media library is stored/managed through Firebase and is limited to
  owned/authorized curated content.
- The app does not download, save, convert, extract, or redistribute third-party media files.
- The app does not sell access to third-party provider content.
- App subscriptions unlock the app's own AI/productivity membership features, not third-party media.
- Provider names/logos are used only where necessary to identify official external services or
  official embedded/provider flows.
- Where playback or provider access is needed, the app uses official provider flows, embeds, or
  external links according to the provider terms.

## Provider Evidence Checklist

### Spotify

- [ ] Spotify Developer Dashboard screenshot showing the app/client.
- [ ] Spotify for Artists/team screenshot or artist/label authorization.
- [ ] Explanation that the app does not monetize access to Spotify streaming content.
- [ ] Explanation that the app does not cache/rehost Spotify catalog data beyond what is necessary
      to operate the approved app experience.

Reference: https://developer.spotify.com/policy

### YouTube

Complete this section only if YouTube is actually used.

- [ ] Google Cloud Console / YouTube API screenshot showing the API project.
- [ ] YouTube Studio permissions/channel ownership screenshot or channel owner authorization.
- [ ] Explanation that the app does not download, extract, or rehost YouTube videos.
- [ ] Explanation that playback, if any, uses official YouTube-approved player/embed/link behavior.

Reference: https://developers.google.com/youtube/terms/api-services-terms-of-service

## App Review Reply

Paste this into the App Review reply after attaching the evidence packet.

```text
Hello App Review team,

Thank you for the review.

For Guideline 5.2.3, we attached documentation showing that the audio/video/catalog/discovery
surfaces in the app are limited to artists and content for which we have permission. The evidence
packet includes rights-holder authorization, artist/channel ownership or management proof, and
developer/API configuration screenshots.

The app uses official provider integrations only. It does not download, save, convert, rehost, or
redistribute third-party audio/video files, and it does not sell access to third-party provider
content. The in-app subscriptions unlock our own AI/productivity membership features, not access to
Spotify, YouTube, or any other third-party media catalog.

Please let us know if any additional documentation is required.
```
