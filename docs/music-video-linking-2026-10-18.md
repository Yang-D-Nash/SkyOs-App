# Music/video linkage correction — 2026-10-18

Public Firestore catalogue inspection found missing explicit music metadata for six
Hyperaktiv clips, five Lifestyle clips and five individually titled Tangajoe clips
(NullNullSieben Teneriffa, Kokaina, ZweiZwei Cypher 2025, Jungs auf ner Bank,
Interlude Mic check). Explicit source IDs and literal public credits were added to
the existing operator linker. No fuzzy matching or account permissions are involved.
The operation uses updateTime preconditions, bounded reads, field masks and readback.
Both batches were applied and verified: 11 + 5 = 16 metadata corrections in Firebase.
Existing unrelated records were checked for unchanged updateTime after each batch.

App changes expose every associated clip in a selection menu on music track rows.
Full-length media precedes Shorts; matching uses the artist-scoped catalogue and
exact normalized release title. Existing literal title-credit labels can include
otherwise uncategorized videos in an artist catalogue. Unknown song titles or
credits remain unassigned; film/event clips are not forced into a music release.

Device Debug compilation and installation on Yang D. Nash's iPhone succeeded.
This correction follows the uploaded/submitted
10055 archive. It is included in successor archive **10056**, uploaded and submitted
on 2026-10-18; App Store Connect confirms **Waiting for Review**, with manual release.
No functional tests
were run; owner acceptance remains separate from compilation and installation.
