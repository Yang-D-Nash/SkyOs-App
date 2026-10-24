# Rückmeldung vom Gerät: Artists, Home und KI-Verlauf

## Korrigiert im Quelltext

- Adnan und J3r-ry bleiben im bereits vorhandenen Main-Artist-Roster. Die öffentliche Kollabo-Liste blendet ihre bestätigten Kollabo-IDs bzw. Spotify-Artist-Identitäten aus. Gespeicherte Profile, Links, Werke, Editorrechte und Konfigurationseinträge werden nicht gelöscht. Die Owner-Konfiguration bleibt unverändert sichtbar/pflegbar; eine spätere saubere Inhaltsmigration ist separat.
- Toprack941 öffnet über den hervorgehobenen YouTube-Button den vom Owner bestätigten Clip `TcnT2JK77OQ`. Playlist-/Radio-Tracking aus dem gelieferten Link nicht übernommen. Ein gespeicherter Highlightlink wird nur für diese bestätigte ID lokal übersteuert; kein erfundener neuer Katalogeintrag, keine Cloudmutation.
- Home: ZweiZwei las fälschlich JANNOs Artist Page für den Marken-Instagram-Link. Beide Plattformen verwenden nun das bereits vorhandene Markenziel `https://www.instagram.com/zweizwei_music/` unabhängig von JANNO. Aktuelle externe Profilverfügbarkeit/Inhaberschaft ist nicht aus Suchtreffern bestätigt; das ist die Korrektur der internen Verwechslung, kein neuer Social-Identitätsnachweis.
- KI-Verlauf: Bisher löschten beide Plattformen alle zur Session gefundenen Nachrichten in einem einzelnen Batch. Jetzt serverseitig gelesene 200er-Seiten, Auth-/Abbruchprüfung zwischen Schritten und Löschung der Sessionköpfe erst nach geleerten Nachrichtenseiten. UUID-Groß-/Kleinschreibungsvarianten alter Clients werden berücksichtigt. Kein unbegrenzter Scan anderer Sessions; maximal 50 Seiten pro ID-Form und Versuch, danach Fehler statt falscher Erfolgsmeldung.

## Grenzen der KI-Diagnose

Die konkrete Meldung „ältere Chats können nicht gelöscht werden“ ist im untersuchten iOS-Textbestand nicht wörtlich vorhanden. Ohne Laufzeitfehler/Screenshot bleibt die genaue Ursache offen. Batchgröße und UUID-Schreibweise sind konkrete Quelltextrisiken, nicht der Beweis dieses einzelnen Fehlers. Keine Nutzerchats für die Diagnose gelesen oder gelöscht.

Mehrseitige Löschung ist nicht atomar: Bei Fehlern können bereits bestätigte Nachrichtenseiten gelöscht sein, der Kopf bleibt bis zum Abschluss. Wiederholung setzt mit verbleibenden Nachrichten fort. Parallele Schreibvorgänge anderer Geräte/Clients können ohne serverseitigen Löschmarker weiterhin Daten neu anlegen. Die vorhandene Fehler-/Reloadanzeige bleibt; fehlende Berechtigungen/Offlinezustände werden nicht umgangen. Diese Änderung betrifft Bot-/Agent-KI-Verlauf, nicht den Nutzer-zu-Nutzer-Chat.

Keine Cloudänderung oder Installation dieses neuen Pakets; der zuletzt installierte Gerätebuild enthält diese Korrekturen noch nicht. Keine funktionalen Tests. Android-Release-Kotlin, vollständiger unsignierter iOS-Debug-Build und statische Prüfungen werden getrennt von der noch offenen Geräte-/Löschabnahme geführt.
