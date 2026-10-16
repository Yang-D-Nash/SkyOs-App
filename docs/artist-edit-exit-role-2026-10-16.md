# Artist-Bearbeitung: verständliche Rollen und geschützter Rückweg

## Umsetzung

- Zurück/Schließen fragt während aktiver Bearbeitung nach Verwerfen oder Weiterbearbeiten. Abbrechen der Bearbeitung nutzt dieselbe ausdrückliche Bestätigung. Besucher ohne Bearbeitung verlassen die Seite direkt.
- Interaktives Sheet-Schließen während Bearbeitung gesperrt; Zurück während Speichern/Bild-/Videoupload gesperrt. Kein zusätzlicher Speicherauftrag während bereits laufender Editoraktion.
- NICMA-Bereichswechsel bleibt wie im vorherigen Paket während Bearbeitung gesperrt. Zusammen schützen diese Änderungen die üblichen sichtbaren Rückwege; sie garantieren keinen Entwurfserhalt bei Appabbruch oder globalem Tabwechsel.
- Zugeordnete Artists sehen kein Feld zur Änderung von Artistname/Seitenadresse. Owner behält dieses Feld. Zusätzliche lokale Save-Vorbedingung lehnt Identitätsänderung durch Nicht-Owner ab. Maßgebliche Firestore-Regeln bleiben unverändert, keine Berechtigungen erweitert.
- Bearbeitungsüberschrift kennzeichnet Owner als Verwaltung und zugeordnete Artists als eigene Artist-Seite statt pauschal ADMIN.

## Grenzen

Bestätigung gilt konservativ für jede aktive Bearbeitung, nicht nur semantisch geänderte Felder. Bestehendes Asset-Cleanup wird unverändert aufgerufen; dessen Backendberechtigungen und Kontowechsel-/Racebedingungen nicht vollständig geprüft. UI-Sperren ersetzen keine atomaren Serveroperationen oder Konfliktprüfung. Alte rename/save/delete- und NICMA-Mirroringwege bleiben gesonderte Architekturarbeit. Keine Löschung oder Cloudmutation ausgeführt. Neue Texte derzeit deutsch; weitere Übersetzungen offen. Kein Nutzerchat und keine übrigen Screenmodernisierungen als erledigt zählen.

Keine Testsuiten laut Betreiberentscheidung, keine Geräteinstallation oder funktionale Abnahme. Statische Screen-Komponentengrenzen und `git diff --check` erfolgreich. Finaler signierter iOS-Debug-Build erfolgreich: `/tmp/skyos-artist-role-exit-final-20261016.log`, `BUILD SUCCEEDED`. Arbeit auf main, keine Commits/Pushes.
