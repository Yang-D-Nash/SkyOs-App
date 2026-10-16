# Owner YouTube channel import — 2026-10-16

Owner supplied both channel links and explicitly requested all public content:

- https://www.youtube.com/@Skydown-1337 — UC_xjbhg6i1BGUf8KT81n0hw
- https://www.youtube.com/@ZweiZwei-j5g — UCZvmwF2LfoymceARTsyXSUw

## Applied content change

Created 37 public `videographyHub` records, after dry-run discovery and duplicate comparison:

| Channel | Videos | Shorts | Total |
| --- | ---: | ---: | ---: |
| Skydown | 1 | 8 | 9 |
| ZweiZwei | 1 | 27 | 28 |

Neither channel exposed a streams tab; requests redirected back to Videos. Header sorting commands
were not mistaken for pagination. All discovered videos passed public oEmbed author/channel checks
and public player metadata reported OK/playableInEmbed. These checks are not proof of playback on
every device, region, account, age setting or future date, nor a content/age-rating assessment.

Original titles, verified publication timestamps, standard watch/embed URLs, channel identity and
video/Short kind are retained. `projectName` supplies the channel grouping understood by the current
clients; notes identify Shorts. This does not add a new native channel-filter UI or artist assignment.
`createdAt` is the actual YouTube publication timestamp for chronological sorting; `importedAt` records
server import time. No guessed production dates or invented thumbnails/counters.

All five preexisting documents retained their updateTime. No records were overwritten/deleted,
hidden items republished, or Home-feature selection changed. New IDs are deterministic
`youtube-VIDEO_ID`; writes used a single create-only atomic commit. Readback verified 37 new records.
Public unauthenticated catalog readback separately verifies the new entries are customer-readable,
with correct links, timestamps, channel totals, no duplicate imported IDs and no media storage path.

## Operator tooling

`scripts/lib/public-youtube-channel-inventory.mjs` reads only public YouTube metadata; it is a
manual public-page parser, not a supported automatic YouTube API sync. Fail-closed pagination,
identity and playback validation prevents importing a silently partial/foreign channel inventory.
Parser changes may be needed if YouTube changes its public page format.

`scripts/import_public_youtube_channels.mjs` defaults to dry run and uses the normal signed-in
Firebase CLI transport; no credential extraction, embedded secrets or new paid integration.
Pass the installed firebase-tools package directory as the first argument; only an explicit
`--apply` writes. `--inventory` prints public discovery without Firebase authentication.
Re-running skips all YouTube IDs already present, including hidden/manual entries. It never
updates existing metadata, deletes missing videos or reassigns the Home feature.

## Scope and verification

- Actual live content write authorized by the owner and completed; this is not a Functions/Rules deploy.
- No video/audio/thumbnail files were downloaded into Firebase Storage. Normal Firestore reads/writes
  and YouTube network traffic still exist; no claim of universally zero infrastructure costs.
- One-time import, **no recurring sync or future-upload automation** configured.
- No app source/build change or Apple review/submission/release action. Review queue untouched.
- No shop/payment/order/AI configuration changed.
- JavaScript syntax and diff-whitespace checks passed. No test suites or functional device playback
  checks were run. User can refresh/reopen the existing Video area to review the populated catalog.
