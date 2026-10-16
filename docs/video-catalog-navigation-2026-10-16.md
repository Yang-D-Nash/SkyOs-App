# Video catalog navigation — first native iOS increment

## Implemented in source

- Always-visible search above the player: title, project, notes, song label and artist labels;
  case/diacritic-insensitive AND matching for multiple search words.
- Combined channel, format and artist menus. Existing imported `projectName` Skydown/ZweiZwei and
  `sourceContentKind` videos/shorts are understood without a live migration. Other legacy project
  labels are not presented as verified channel names.
- Optional editorial category: Music, Live/Performance, Behind the Scenes, Film/Projects.
  Category filters appear after these are actually assigned; unknown items are not auto-classified.
- Filtered lists use six-item explicit pages in customer selection and admin library; page resets
  on query changes and clamps on catalog changes. No appended infinite-scroll results.
- Empty-result/reset state, visible result count, Dynamic Type single-column filter controls,
  DE/EN copy and existing themed text-field/menu components. No remote search call per keystroke.
- Filtering does not replace the current player selection or start playback. Selection opens when
  filters change. The separate fullscreen reel viewer still uses its existing full-catalog context;
  filters currently scope catalog selection/admin lists, not that separate viewer feed.
- Catalog details in add/edit forms: channel, format, editorial category, comma-separated artist
  display names and optional song title. Existing visibility/delete/feature controls are retained.
  Metadata uses existing authorized video-adapter writes; no new permissions or public write access.
- Filter/editor UI is dismissed/reset on account change or management-role loss. New catalog-create
  metadata resets on account change. This does not certify all preexisting async editor behavior.

## Metadata contract and modules

`Models/VideoCatalog.swift`: normalized metadata, filter/category values and matching helpers.
No Firebase/SwiftUI imports; it still references the existing legacy video record and localization
helper, not a fully independent cross-platform domain package.

`Services/Music/VideoCatalogFirestore.swift`: dictionary mapping for `catalogChannel`,
`sourceContentKind`, `catalogCategory`, `catalogArtistNames`, `catalogSongTitle`.
New fields are additive; imported records remain untouched by this source change. Optional metadata
defaults preserve older call sites. Updates use existing last-write-wins semantics; optimistic
revision/conflict protection has not been added here.

`Views/Music/VideoCatalogControls.swift` and `VideoCatalogEditor.swift`: reusable value/binding-based
presentation, wired into the existing Video Hub. Targeted component guard includes both new views.
Metadata normalizes text length, category/format allowlists, and bounded unique artist names.

When explicit artist labels are absent, a small literal-credit recognizer offers known names actually
spelled in existing titles (MAVE040, JANNO, DANGU, Tangajoe007, NICMA MUSIC, ThaDude, Yang D. Nash).
It does not treat ambiguous “Mave” as MAVE040 and never assigns canonical artist IDs, accounts,
ownership or Artist Pages. Explicit labels take precedence. This is discovery assistance, not
verified artist/song relationships. Those require canonical records and owner assignment next.

## Verification and release boundary

- Signed generic-device Debug compilation succeeded; final log
  `/tmp/skyos-video-catalog-final-build-20261016.log` reports BUILD SUCCEEDED.
- Screen component, shop, launch/briefing guards; DE/EN strings syntax and diff whitespace passed.
- Removed the explicit-return warning in the existing @ViewBuilder video row. Non-blocking App
  Intents metadata-extraction warning remains.
- No test suites, visual/device interaction acceptance, phone install or Android compilation here.
- No live Firestore/Rules/Functions changes, no external subscription/search service and no new media.
- **Not included in submitted build 1.0.5 (10053).** No review withdrawal, replacement build,
  App Store metadata edit or upload performed. Needs a separately authorized later native release.

## Remaining product/scaling work

1. Canonical artist IDs and song records, owner-reviewed links to videos and Artist Page grouping.
   A song label is not yet a complete song library or automatic audio extraction.
2. Android equivalent filtering/editor metadata; no parity claim from the iOS implementation.
3. Configurable category CRUD if the initial four editorial categories become insufficient.
4. Fullscreen viewer filter-context integration and operator UX acceptance.
5. Current Firestore listener still loads the visible collection. Six-item UI pages are **not**
   backend pagination and do not cap initial Firestore reads. Before substantial growth, introduce
   cursor-backed catalog browsing, stable sort/indexes and an authorized search index with measured
   read costs. Do not claim internet-scale search from local filtering of 42 current public records.
