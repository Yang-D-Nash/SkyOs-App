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

## Videos noch offen

Authentifizierte, rein lesende Abfrage des bestehenden Videokatalogs: 86 Einträge; keine expliziten Adnan-/J3rry-/J3r-ry-Treffer in Titel oder Artist-Credits. Frische öffentliche Inventur der bereits freigegebenen Kanäle: Skydown 12, ZweiZwei 31 Einträge; ebenfalls keine eindeutigen Namens-Treffer. Kein Video importiert und keine Credits geraten. Direkte YouTube-Links beim Owner angefragt.

## Verifikation

- Gerätefreie statische Prüfungen erfolgreich.
- Android `compileReleaseKotlin` erfolgreich, inklusive geänderter Shared-Quellen.
- Swift-Frontend-Syntaxprüfung der geänderten Swift-Dateien erfolgreich; kein vollständiger iOS-Build in diesem Paket.
- Keine funktionalen Tests und keine Geräteinstallation (Betreiberentscheidung).
