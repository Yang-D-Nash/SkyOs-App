# Öffentliche Videolinks – 24.10.2026

Rein lesender authentifizierter Firebase-Abgleich: 88 öffentliche Katalogdokumente, davon 84 mit YouTube als Anbieter. Die frühere anonyme Auflistung mit HTTP 403 ist kein aktueller Zugriffsblock für diesen geprüften CLI-Lesepfad. Keine Berechtigungen geändert; keine privaten Videos, Konten oder Bestellungen gelesen.

84 IDs über YouTubes öffentliche oEmbed-Metadaten geprüft, ohne Login/Cookies oder Mediendownload, maximal drei parallele Anfragen und keine Wiederholungsschleife. 81 Antworten HTTP 200; drei HTTP 404. Anschließender öffentlicher Watch-Seitenabruf meldet für dieselben drei IDs jeweils `playabilityStatus.status = ERROR`, Grund `Video nicht verfügbar`.

| Gespeicherter Titel | Video-ID | Ergebnis |
| --- | --- | --- |
| BADMEN — FULL SONG | 3ZJETr5N7f0 | Aktuell nicht verfügbar; Owner bestätigt entfernten Upload und geplanten Reupload |
| BADDEST — PART 01 | QbBIOtCIDUU | Aktuell nicht verfügbar; genaue Ursache nicht bestätigt |
| LIFESTYLE — HOOK | k8gF5rFX5dA | Aktuell nicht verfügbar; genaue Ursache nicht bestätigt |

Andere BADMEN-Ausschnitte sowie der separate Song-/Release-Eintrag `gj_g-ulp9OY` liefern Metadaten. Diese sind nicht mit dem entfernten Full-Video gleichzusetzen. Für einen Reupload weder einen Link raten noch alle BADMEN-Werke löschen oder dieselbe ID voraussetzen.

HTTP 200/oEmbed ist kein Beweis für Wiedergabe im App-Embed, in allen Regionen oder für alle Altersgruppen. `Video nicht verfügbar` unterscheidet nicht zuverlässig zwischen gelöscht, privat und anderen Einschränkungen. Vier nicht als YouTube gekennzeichnete öffentliche Dokumente sind nicht Bestandteil dieser YouTube-Prüfung; Social-/Shoplinks ebenfalls nicht.

Vollständiger öffentlicher Snapshot: [public-video-link-audit-20261024.json](assets/public-video-link-audit-20261024.json). Wiederholbar mit `scripts/audit_public_video_links.mjs <firebase-tools-Verzeichnis> --metadata-check`. Das Skript besitzt keinen Schreib-/Archivierungsmodus.

Keine Live-Dokumente verborgen, geändert oder gelöscht; kein App-Code geändert, keine Installation, kein Commit/Push durch diesen Linkcheck. Nächste Inhaltsentscheidung: betroffene Einträge reversibel ausblenden und nach bestätigtem Reupload gezielt neu verknüpfen; andere Clips und Song-IDs erhalten.
