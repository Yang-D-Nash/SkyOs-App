# Artist → song → public YouTube media

## Implemented

- Existing release playlist IDs provide stable song identity (`catalogSongID`, falling back to
  `sourceReleasePlaylistID`). Identical titles alone never merge releases.
- Canonical public artist-page IDs resolve known credited names; unknown guests remain credits.
  No artist documents, account assignments or editing permissions are changed.
- Artist pages display explicitly credited catalog entries in expandable groups, six groups at
  a time, with the existing native YouTube embed presentation. Spotify tracks stay separate.
- Loading, empty, retry, cancellation and stale-listener generation handling are included.
- Video catalog adds an exact song selector alongside existing search/channel/artist filters.
- `scripts/link_public_music_catalog.mjs` defaults to dry run. Its reviewed source-ID allowlist
  groups BADMEN, Forrest Gump, Project X and Baddest clips with their verified releases.
  Reviewed full-video seeds additionally cover Neckbreaker, Chill’n Bars, Sandmann and Schokolade;
  Neckbreaker has five associated clips. Full-video seeds use `youtube:VIDEO_ID` identities.
  Atomic updates use document update-time preconditions and field masks. Nonempty conflicting
  metadata aborts the operation. All unrelated catalog documents are verified unchanged.
- Live content operations completed: 36 existing documents linked (eight seeds plus
  28 associated clips), both atomic batches readback verified. No media binary uploads or duplicates.

## Source Rules correction — NOT deployed

The video payload validator previously rejected the imported public metadata fields and the
intentionally empty public uploader emails. The source validator now accepts the bounded known
fields and permits blank emails for YouTube references only. Existing owner/admin write gates
remain unchanged. This correction needs scoped Rules review/deployment before native editing
of imported documents can be called operational. Do not deploy unrelated invoice drafts.

## Verification / next release

- Final signed iOS Debug compile succeeded with the song selector and owner catalog picker:
  `/tmp/skyos-artist-catalog-release-prep-build-20261016.log` (`BUILD SUCCEEDED`).
- Screen/shop/launch static boundaries, JS syntax, DE/EN strings and diff whitespace checks passed.
- No functional test suites, device installation, Rules deployment or App Store upload performed.
- Submitted 1.0.5 (10053) is untouched; these native changes require a subsequent build.
- Existing public video observation loads the public collection; six-at-a-time UI is NOT backend
  pagination. A bounded shared/paginated catalog repository remains scaling work.
- Only reviewed associations are linked. Unclear clips and guests are not guessed into songs.
- Owner metadata forms can select an existing song and inherit its stable ID/title/credits.
  Artist discovery currently resolves credited names to stable existing IDs; persisted artist IDs,
  canonical new-release CRUD and revision-checked native edits remain future work.
- Android parity for this artist/song presentation remains open.
- Filesystem currently reports executable-bit drift on ~1,253 existing tracked files, with no
  textual changes in those files. Do not commit that volume-wide mode churn as feature work.
