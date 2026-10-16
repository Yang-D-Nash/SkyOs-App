# Tangajoe007 public YouTube catalog — 2026-10-16

Owner supplied https://www.youtube.com/@Tangajoe007 as continuation of the all-public-channel
import/catalog request. Verified main channel: `UC7CFoMiZa5fOg5tdlNvHGcQ`.

## Applied and verified

- 2 uploaded videos, 17 Shorts, 26 release tracks discovered.
- Project X occurs in Shorts and Releases with the same video ID: one record, not two.
- **44 unique new public records** created atomically in `videographyHub`.
- All **42 existing records** preserved, including updateTime and Home-feature state.
- Public unauthenticated readback: 44 Tangajoe catalog records, 17 Shorts, 26 release associations,
  86 total public video records, zero invalid/missing expected metadata in the scoped audit.
- Public oEmbed author and player metadata checked; player status OK and embedding allowed at
  import time. No functional iPhone playback or global region/age/rights/moderation certification.

## Music releases and collaborations

The channel's own public Releases tab links 26 single-track `OLAK5uy_` playlists. Each complete
playlist preview was checked against videoCount; partial albums cause a stop rather than being
mistaken for complete discography. Unrecognized pagination also fails before any write.

Release credit names and linked artist-channel IDs come from the public release byline. The
requested artist must be explicitly credited. Publisher validation permits the verified Tangajoe
Topic channel `UC13xhWmY5hskIRB6Yt694Pw` and credited channels actually linked by that release,
then verifies the public video's real publisher through oEmbed and player channel IDs. This avoids
misclassifying collaborations as ownership failures or pretending every release was uploaded by
the main artist channel. Ordinary uploads retain the strict main-channel ownership check.

Example: Baddest has credits MAVE040, Yang D. Nash, Tangajoe007, ThaDude, and is published through
Yang D. Nash's Topic channel, explicitly linked in its release credits. The original guard stopped
on this case before any write; scoped public-credit validation was added before the successful import.

For these releases, stored metadata includes `catalogCategory: music`, a verified song title,
`catalogArtistNames`, and `sourceReleasePlaylistID`. `catalogChannel` groups content as Tangajoe007;
`sourceChannelID` retains the actual YouTube publisher while `sourceCatalogChannelID` identifies
the requested artist-channel association. Names/links do not grant artist-account permissions or
create canonical artist/song database records. Artist Page integration remains separate work.

## Tooling and release boundary

The allowlist now contains Skydown, ZweiZwei and Tangajoe007. New `--channel=Tangajoe007` scopes
discovery/import to the requested channel; unknown handles fail. Default remains dry run and only
explicit `--apply` writes. Deterministic create-only IDs and existing-ID comparison prevent replay
duplicates. No existing records are relabeled, republished, removed or artist-reassigned.

JavaScript syntax and diff whitespace checks passed. No test suites, media/audio downloads,
Firebase Storage uploads, Functions/Rules deploy, shop change, iPhone build/install, App Store
review change or recurring sync. Current clients can fetch the new video references immediately;
the new catalog filtering/editor UI still requires its own later native release.
