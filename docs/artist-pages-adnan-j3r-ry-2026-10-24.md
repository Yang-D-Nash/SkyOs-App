# Adnan und J3r-ry – 2026-10-24

## Auftrag und Identität

Owner wünscht beide Künstler als Artist Pages, zusätzlich bei den Collabos und gegebenenfalls mit belegten YouTube-Videos. Sichtbare Namen gemäß Spotify und expliziter Korrektur: **Adnan**, **J3r-ry**. J3rry bleibt nur ein interner Alias, kein zweites Profil.

| Artist | Spotify-ID | Firestore-Dokument |
| --- | --- | --- |
| Adnan | `4sFriYUii2u4qQo6KWVnMj` | `artistPages/zweizwei-adnan` |
| J3r-ry | `1i8NrvRczqOFEdQu9il9iO` | `artistPages/zweizwei-j3r-ry` |

## Inhalt gespeichert und geprüft

`scripts/add_adnan_j3r_ry_artist_pages.mjs` lief zuerst im Dry-run, dann auf ausdrücklichen Content-Auftrag mit `--apply` gegen `skydown-a6add`.

- Zwei neue öffentliche Artist Pages mit Brand `zweizwei`, echtem Namen und explizitem Spotify-Link. Keine erfundenen Bilder, Biografien oder Instagram-/YouTube-Kanäle.
- Zwei Collabos an `videographyHubMeta/publicConfig.collaborationItems` angehängt: `produced-with-adnan`, `produced-with-j3r-ry`. Neutrale Rolle `Artist`, keine erfundenen Highlights.
- Die zehn vorhandenen Collabos vollständig erhalten; nun zwölf. Nur das Collaboration-Feld wurde mit Update-Time-Vorbedingung verändert. Seiten nur mit `exists: false` angelegt; Commit atomar. Rücklesen bestätigt beide Namen/Spotify-Links und unveränderten bisherigen Array-Präfix.
- Keine Benutzerzuordnung oder neue Berechtigung: `editorUids` leer. Keine Backend-/Rulesbereitstellung, kein Shop-/Bestellzugriff, kein Store-Upload.

## Clientcode

iOS-/Android-Artistkatalog, Spotify-Auflösung und gemeinsame Trackfilter um beide IDs erweitert; J3rry/J3r-ry werden kanonisch als J3r-ry behandelt. Seiten-IDs und Video-Credits berücksichtigen beide Schreibweisen. Das erteilt keine Editorrechte.

Neue Daten können vorhandene Clients über ihre ArtistPages-/Collabo-Listener laden. Die zusätzlichen kompilierten Fallbacks, Spotify-ID-Trackfilter und Credit-Aliasse benötigen den nächsten App-Build; sie sind nicht Bestandteil des bereits eingereichten 1.0.6-Artefakts. Darstellung auf einem Gerät nicht geprüft.

## Ursprüngliche Videosuche vor Erhalt des Kanallinks

Authentifizierte, rein lesende Abfrage des bestehenden Videokatalogs: 86 Einträge; keine expliziten Adnan-/J3rry-/J3r-ry-Treffer in Titel oder Artist-Credits. Frische öffentliche Inventur der bereits freigegebenen Kanäle: Skydown 12, ZweiZwei 31 Einträge; ebenfalls keine eindeutigen Namens-Treffer. Kein Video importiert und keine Credits geraten. Direkte YouTube-Links beim Owner angefragt.

### Nachtrag: Adnans Kanal erhalten

Owner nennt `https://www.youtube.com/@Adnan39128` und bestätigt: J3r-ry hat keinen eigenen YouTube-Kanal. Öffentliche Kanalmetadaten bestätigen Name Adnan, ID `UCHeJwXBz7aMFiwgzCL_nqGQ`.

- Hauptvideo: `M2eyX8VF1rk`, „Jerry X Adnan (Done Enough)“. Beschreibung nennt Adnan und Jerry als Texter, außerdem `j3r_ry.g`. Originaltitel bleibt erhalten; Katalogcredit nutzt den gewünschten Spotify-Namen J3r-ry.
- Short: `_4jYfRtYIYI`, „Done Enough“, gleicher bestätigter Kanal und Veröffentlichungstag wie das Hauptvideo. Unter derselben Release-ID `youtube:M2eyX8VF1rk` zugeordnet.
- Beide öffentlich, Wiedergabestatus OK, Einbettung laut YouTube-Metadaten erlaubt. Keine Videodateien heruntergeladen oder in Firebase Storage gespeichert.
- Kanal nur bei `artistPages/zweizwei-adnan` und Adnans Collabo. Kein YouTube-Kanal bei J3r-ry eingetragen.
- Operator `scripts/add_adnan_youtube_channel.mjs`: Dry-run zeigt zwei neue Videos und zwei Link-Updates. Create-only-Videos, Update-Time-Vorbedingungen bei vorhandenen Dokumenten, nur YouTube-/Collabo-Felder, atomarer Commit und Rückleseprüfung. `--apply` erfolgreich: beide Videos, gemeinsamer Release-/Artist-Credit und Adnans Kanal-Link nachgelesen; J3r-ry ohne Kanalzuweisung. Bestehende Videos bleiben unangetastet. Gerätesichtprüfung nicht durchgeführt.
- Die aktuelle native Künstler-ID-Zuordnung für beide neuen Namen bleibt Bestandteil des nächsten App-Builds; Firebase-Inhalte allein ersetzen diesen Code nicht.

## Verifikation

### Collabo-Korrektur nach Betreiberhinweis

Collabo-YouTube-Aktionen sollen die konkreten Arbeiten öffnen, nicht nur einen Kanal. `scripts/link_reviewed_collaboration_videos.mjs` hat nach Dry-run genau drei Einträge versionsgeprüft aktualisiert und nachgelesen:

- Toprack941 → `https://www.youtube.com/watch?v=TcnT2JK77OQ` (bereits öffentlicher Katalogeintrag „Toprack941 - Mama / Annem“; YouTube-oEmbed bestätigt Toprack als Autor und Mama/Anne als Titel).
- Adnan → `https://www.youtube.com/watch?v=M2eyX8VF1rk` (Done Enough).
- J3r-ry → dasselbe gemeinsame Done-Enough-Video. Das weist ihm keinen eigenen Kanal zu.

Dieser Nachtrag ersetzt die frühere Kanalverlinkung **innerhalb des Adnan-Collabos**; die Artist Page behält Adnans eigenen Kanal. Alle übrigen neun Collabos, Artist Pages und Videos unverändert. Nur vorhandene YouTube-Linkfelder verwendet, daher kein neuer Client-Build für diese drei Collabo-Aktionen erforderlich. Funktionales Öffnen am Gerät nicht geprüft. Syntax-/Whitespace-Prüfungen erfolgreich.

- Gerätefreie statische Prüfungen erfolgreich.
- Android `compileReleaseKotlin` erfolgreich, inklusive geänderter Shared-Quellen.
- Swift-Frontend-Syntaxprüfung der geänderten Swift-Dateien erfolgreich; kein vollständiger iOS-Build in diesem Paket.
- Keine funktionalen Tests und keine Geräteinstallation (Betreiberentscheidung).
