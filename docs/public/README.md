# 22kydwn

22kydwn is a native creative operating app for music, media, merch, membership, and AI-assisted work.
It brings the artist, community, shop, and creative command layer into one product experience across
Apple and Android platforms.

## Product Quality

22kydwn is being shaped as a premium native product, not a generic mobile shell. The current app uses a
shared brand system across Apple and Android with controlled typography, spacing, color, elevation,
loading states, empty states, icon actions, toggles, segmented controls, and admin surfaces. The goal
is a calm, precise, trustworthy experience for creative work, commerce, membership, and AI workflows.

## What 22kydwn Brings Together

| Area | Purpose |
| --- | --- |
| AI Studio | Text Bot; Visual and Agent surfaces report when optional server services are unavailable |
| Music | Artist profile, tracks, releases, media context, and owner-managed artist page updates |
| Video | Clips, visuals, collaborations, and featured content |
| Merch | Product discovery, checkout entry points, and order support |
| Membership | Plans, entitlements, restore paths, and usage transparency |
| Trust | Privacy, terms, support, and AI disclosure surfaces inside the app |

## Product Principles

- One clear brand system across product, store, and support surfaces.
- Native-first mobile experience with calm navigation, precise hierarchy, and direct actions.
- Premium UI controls instead of generic defaults where product trust and repeat use matter.
- Transparent membership and restore flows before any paid user commitment.
- AI features that keep user intent, limits, and disclosure visible.
- Legal, privacy, and support access that are reachable from the app.
- Technical transparency for builders: the public documentation explains the architecture, rebuild
  path, account requirements, and secret boundaries without publishing private credentials.

## Platform Direction

22kydwn is built for iOS, iPadOS, Android, and Mac Catalyst with shared product logic where it helps
consistency and native UI where it matters for platform quality.

The public product surface is expected to stay visually aligned across platforms while still honoring
native Apple and Android behavior, accessibility, motion preferences, and platform-specific controls.

## Public Status

22kydwn is publicly available on Apple under the store name **Skydown x 22**. Apple's public lookup
record reports version `1.0.4`, released on 2026-08-08. Public availability, supported regions,
pricing, and official policy URLs remain controlled through the live store listing and support
channels.

## Current Rollout Update

- Current live Apple version: `Skydown x 22 1.0.4` (submitted as build `10052`, public since 2026-08-08).
- Current repository candidate: iOS `22kydwn 1.0.5 (10053)` and Android `22kydwn 1.0.5 (10046)`.
- Version `1.0.5` improves YouTube-link presentation and owner/admin video maintenance; it is not yet claimed as public.
- No public Google Play rollout is claimed.
- The approved iOS build includes the launch hardening, Sign in with Apple repair, pre-auth
  Terms/Privacy consent, and optional AI data-sharing disclosure for Google Gemini through Firebase
  AI Logic or Vertex AI.
- Video content is owner-curated through YouTube links. The app does not upload those video files to
  Firebase Storage; owner/admin can create, edit, publish/hide, feature and delete the link entries.

## Transparency

The technical source of truth for rebuild and review is the repository documentation. It should make
the system understandable without exposing production secrets, private keys, live user data, or store
account access.

For the active release state and exact upload status, use `docs/release/store-upload-runbook.md` as the
canonical source.

## Support

For public support, use the support link provided in the live app listing once 22kydwn is available.
