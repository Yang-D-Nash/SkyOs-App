# App Store 1.0.4 (10052)

## German release notes

Alle sechs ZweiZwei-Artists bleiben zuverlässig sichtbar: JANNO, MAVE040, Tangajoe007, Dangu,
Yang D. Nash und ThaDude. Artist-Aliase und doppelte Firebase-Dokumente werden korrekt
zusammengeführt. Admins verwalten Videos jetzt vollständig über YouTube-Links – inklusive Anlegen,
Korrigieren, Veröffentlichen oder Verbergen, Hervorheben und Löschen. Video-Dateien werden nicht in
Firebase hochgeladen.

## English release notes

All six ZweiZwei artists now remain reliably visible: JANNO, MAVE040, Tangajoe007, Dangu,
Yang D. Nash and ThaDude. Artist aliases and duplicate Firebase documents are merged correctly.
Admins can manage videos entirely through YouTube links, including creating, correcting,
publishing or hiding, featuring and deleting entries. No video files are uploaded to Firebase.

## App Review notes

Version 1.0.4 is a focused Music and Video administration hotfix.

Music review path: open Music, enter the Catalog, and confirm the direct-entry list contains JANNO,
MAVE040, Tangajoe007, Dangu, Yang D. Nash and ThaDude. Dangu61 is treated only as an alias of Dangu.

Video review path: regular users see only published YouTube entries. The platform owner can open the
Video administration surfaces to add a YouTube URL with title and Artist/project, save it as public
or hidden, edit the URL and metadata, feature it on Home, or delete it. The app stores only the link
and metadata; it does not upload or host video files in Firebase Storage.

The tested Firestore rules required by the edit flow were deployed to project `skydown-a6add` on
2026-08-07. Existing legal, support, account deletion, AI consent, restore and subscription surfaces
remain available in Settings.

## Submission evidence

- Clean source commit: `e522fea9997ce8107fb4c1c5990d81ceaac626a7`
- App Store Connect build: `1.0.4 (10052)`
- IPA SHA-256: `f48f3799fa411457b749373a02a0e0e1b6ba1c1bc1c776579a54bb3b99c9b2e3`
- Upload accepted: 2026-08-07 00:30 CEST
- Submitted: 2026-08-07 00:36 CEST
- Submission ID: `ae1023e5-5a07-4be1-9587-8ed695da35f2`
- Status at submission on 2026-08-07: **Waiting for Review**
- Later outcome: **approved and publicly released as version 1.0.4 on 2026-08-08**
- Release mode: automatic after approval, immediately to all users
