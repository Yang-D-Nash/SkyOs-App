# Collabos als zusammenhängender Katalog – 2026-10-24

## Umfang

Alle zwölf bestehenden Collabos gegen vorhandene Spotify-/Instagram-/YouTube-Felder, 88 Firebase-Videokatalogeinträge und bestehende Artist Pages geprüft. Keine pauschale Gleichsetzung von externen Collaborators mit dem eigenen ZweiZwei-Artist-Roster. Keine Kontozuordnungen oder erweiterten Rechte, keine erfundenen Videos/Artist Pages. Nicht jeder Collaborator benötigt einen eigenen YouTube-Kanal.

## Vollständige Collabo-Abdeckung

„Vorhanden“ bezeichnet gespeicherte Ziele, nicht die Zusicherung der aktuellen Verfügbarkeit, Identität oder Kontoinhaberschaft externer Dienste. Videos wurden gezielt anhand öffentlicher Katalogeinträge und YouTube-Titel/Beschreibung geprüft.

| Collabo | Spotify | Instagram | Belegte Video-Arbeit |
| --- | --- | --- | --- |
| Toprack941 | vorhanden | vorhanden | Mama / Annem |
| Directa | vorhanden | vorhanden | Jojee B2B Directa beim Inlitore, zwei Clips |
| Michael Klotz | vorhanden | vorhanden | kein eindeutiger Beleg im vorhandenen Katalog |
| Jojee | vorhanden | vorhanden | Jojee B2B Directa beim Inlitore, zwei Clips |
| Sowjet020 | vorhanden | vorhanden | kein eindeutiger Beleg im vorhandenen Katalog |
| C€MO | vorhanden | vorhanden | kein eindeutiger Beleg im vorhandenen Katalog |
| Daco27 | vorhanden | vorhanden | kein eindeutiger Beleg im vorhandenen Katalog |
| Neo | fehlt | vorhanden | kein eindeutiger Beleg im vorhandenen Katalog |
| Phil | URL als ID korrigiert | vorhanden | kein eindeutiger Beleg im vorhandenen Katalog |
| Chrissy Jey | vorhanden | vorhanden | kein eindeutiger Beleg im vorhandenen Katalog |
| Adnan | vorhanden | noch nicht eingetragen | Done Enough, Hauptvideo + Short |
| J3r-ry | vorhanden | noch nicht eingetragen | Done Enough, Hauptvideo + Short; kein eigener Kanal |

Die Beschreibung von Done Enough nennt Instagram-Namen für Adnan und J3r-ry. Sie wurden in diesem Paket nicht automatisch in bestehende Profile übernommen; bestätigte Profil-URLs können separat ergänzt werden. Für die sieben noch nicht belegten Video-Zuordnungen braucht es konkrete Arbeiten/Links oder andere verlässliche Credits. Die ganze App ist damit nicht „lückenlos fertig“.

## Bereits live korrigierte Inhaltsbeziehungen

- Die bisherigen drei Video-Aktionen bleiben bestehen: Toprack → Mama; Adnan/J3r-ry → Done Enough.
- Directa und Jojee öffnen `https://www.youtube.com/watch?v=4mzWG77LfZU`. Beide Video-Beschreibungen (`4mzWG77LfZU`, `l9X8H_KIIoA`) nennen ausdrücklich „Mit: Jojee B2B Directa“, Filmproduktion Skydown sowie die bereits hinterlegten Instagram-Handles der beiden.
- Die zwei Clips bekommen `catalogArtistNames = [Jojee, Directa]` und bei zuvor leerer Kategorie `backstage`. Kein fiktiver Song und keine erfundene Spotify-Release-ID für einen DJ-/BTS-Clip.
- Phils gespeicherte URL `https://open.spotify.com/intl-de/artist/46tbx34YFWD46t1Uflfbjc` wird in den beiden vorhandenen ID-Aliassen auf `46tbx34YFWD46t1Uflfbjc` normalisiert. Keine Änderung des eigentlichen Ziels.
- Atomarer Commit aus genau den geplanten Konfigurations-/Metadatenänderungen, vollständige Update-Time-Vorbedingungen und Rückleseprüfung erfolgreich. Sonstige Rollen, Namen, Fotos und Ziele bleiben erhalten.

## Native Qualitätsverbesserungen für den nächsten Build

- Kleine SDK-freie Spotify-Zielauflösung auf beiden Plattformen: reine 22-stellige ID, Spotify-Artist-URI oder HTTPS-Artist-URL einschließlich `intl-…`-Pfad werden in dieselbe kanonische URL überführt. Fremde Hosts, Benutzerinformationen, Nicht-Artist-Pfade und ungültige IDs erzeugen keine Aktion.
- Beide Collabo-Oberflächen verwenden diese Auflösung statt eine vollständige URL erneut als ID anzuhängen.
- Android-Aktionen umbrechend, Mindesthöhe 44 dp; Rolle, Name und Beschreibung nicht mehr pauschal auf eine Zeile abgeschnitten. Kein versteckter horizontaler Aktionsscroll.
- Android-Collabo-Videos verwenden nun dieselbe In-App-YouTube-Route wie der Videokatalog; native Wiedergabe wird vorher pausiert. Spotify/Instagram bleiben extern. iOS löst den vorhandenen Katalogeintrag ebenfalls über die Video-ID auf und zeigt damit den Videotitel statt lediglich des Collabo-Namens. Der Rückweg belässt die bestehende Collabo-Auswahl.
- Inhaltsverknüpfungen nutzen bestehende Felder und sind ohne Store-Build ladbar. Die zusätzlichen nativen Sicherheits-/Layoutänderungen sind nicht im bereits eingereichten 1.0.6-Artefakt enthalten.

## Verifikation und Grenzen

Statische Prüfungen, JS-Syntax und Swift-Frontend-Parsing erfolgreich. Neuer Swift-Linkresolver zusätzlich einzeln typegeprüft. Android `compileReleaseKotlin` erfolgreich. Kein vollständiger iOS-Build in diesem Paket. Keine funktionalen Tests, keine Geräteinstallation, kein neuer Store-Upload oder Backend-/Rules-Rollout. Bestehende Wiedergaberouten werden wiederverwendet; reale Player-/Deep-Link-/Rückkehrflüsse müssen noch auf beiden Plattformen abgenommen werden. Ein einzelner Collabo-Videolink ist noch keine vollständige mehrteilige Portfolioauswahl.
