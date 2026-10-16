# Fokusvideo: freie Bedienelemente und lesbare Details

Titel, Projekt und Beschreibung des ausgewählten Videos stehen in VideoFocusDetails außerhalb der Wiedergabefläche. Der bisher über native Video-/Embedkontrollen gelegte Text samt großem dunklen Verlauf entfällt. Damit deckt die App diese Kontrollen nicht mehr mit einem eigenen Metadatenoverlay ab. Providerplayer selbst sind unverändert.

Beschreibung nur einmal als natives „Über diesen Film“-Disclosure, mehrzeilig und selektierbar. Viewidentität entspricht der Clip-ID; bei Clipwechsel bleibt kein alter aufgeklappter Beschreibungszustand stehen. Fehlende Beschreibung erzeugt keinen leeren Abschnitt. Titel/Projekt werden nicht mehr auf zwei/eine Zeile abgeschnitten.

Ohne gewählten Clip zeigt ein laufender Bibliotheksabruf jetzt ausdrücklich den gemeinsamen Ladezustand statt voreilig den leeren Fokus. Geladene leere Bibliothek erhält einen eigenen Leerzustand. Bei bestehenden Videos bleibt der Fokus sichtbar. Vorhandene Fehler-/Retrypfade und deren Identifier bleiben erhalten. Kein automatisches Nachladen, Retry oder Playback ergänzt.

VideoFocusDetails ist SDK-freie Darstellung im Screen-Komponentenguard. Keine funktionalen Tests, Installation, Cloudänderungen oder Gitübertragung. Provider-/Accessibility-/Hell-Dunkelabnahme bleibt offen; Android unverändert.

Verifikation: generischer iOS-Geräte-Debug-Build erfolgreich (`/tmp/skyos-iphone-20261015.QGZGEM/video-focus-details-ios.log`, BUILD SUCCEEDED). Sechs statische Boundaryguards, DE-/EN-Stringprüfung und Git-Whitespaceprüfung erfolgreich. Änderungen lokal auf main, ohne Commit/Push.
