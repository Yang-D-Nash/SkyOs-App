# Musik: vom Kartenkatalog zur Künstlerwelt

Der sichtbare Einstieg wurde kompositorisch verändert, nicht nur umgefärbt. Bisher lag der Markenhero hinter einem zugeklappten Disclosure; darunter standen gleichartige Künstlerkarten mit je zwei Aktionen. Jetzt stehen ein sichtbarer redaktioneller Einstieg, eine große Bühne für den ausgewählten Künstler und eine horizontale Künstlerauswahl im Mittelpunkt.

## Interaktion und Inhalte

- Die Künstlerleiste wählt den Fokus, startet keine Wiedergabe und öffnet keinen externen Dienst. Auswahl ist visuell und als Accessibility-Selected-Trait markiert.
- Die Bühne zeigt vorhandenen Künstlernamen, Tagline und bevorzugt Hero-/Profilbild. Der konfigurierte Musik-Hub-Hintergrund ist der letzte Bildfallback. Lade-/Fehlerzustände behalten eine lokale, ruhige Plattengrafik statt einer leeren oder erfundenen Coverabbildung.
- „Künstlerwelt öffnen“ navigiert im bestehenden 22-Pfad zur vorhandenen ArtistPage mit deren Releases/Player. „In Spotify“ bleibt ein ausdrücklich externer Weg. Der Skydown-Legacypfad behält seinen Spotify-Einstieg ohne vorgetäuschte Künstlerseitennavigation.
- Die Suche blendet die große Bühne aus und zeigt direkte Ergebnisse mit bestehenden Navigations-/Spotifyaktionen; Leerzustand und Suchleeren bleiben erhalten.
- Admin-konfigurierte Eyebrow, Titel, Untertitel, Detail und Hubbild bleiben berücksichtigt. Keine erfundenen Charts, Empfehlungen, Releases, Hörzahlen oder Wiedergabezustände.

## Darstellung und Struktur

MusicListeningStage und MusicArtistSelector sind SDK-freie Präsentationsbausteine mit expliziten Werten/Callbacks. Die alte lokale Karten-/Gradientenfamilie und parallele Einstiegsliste sind aus MusicView entfernt. Der normale Einstieg enthält keinen wiederholten Zwei-Buttonblock pro Künstler mehr.

Die Bühne ist als bewusst dunkle fotografische Fläche auch im hellen Modus gestaltet; der Rest folgt dem bestehenden Hell-/Dunkelsystem. Ein dunkler Verlauf unterlegt den Text. Titel und Tagline sind mehrzeilig, Aktionen stehen bei Accessibility-Schrift untereinander. Fokuswechsel nutzt die vorhandene Reduce-Motion-fähige Statusanimation. Keine neuen Timer, Frameworks, Backendaufrufe oder automatischen Audio-/Videostarts.

Die ausgewählte Fotografie kann einen zusätzlichen Bildabruf verursachen. Es gibt keinen Nachweis einer Speicher-/Trafficobergrenze oder neu implementierten Thumbnailpipeline. Bestehende gespeicherte Bild-URLs müssen weiterhin angemessen komprimiert sein. Tatsächliche Lesbarkeit, Ausschnitte und Speicherdruck sind auf Gerät abzunehmen.

Funktionale/visuelle Abnahme offen: Künstlerwechsel, lange Namen, Suche, alle Künstlerseiten, Spotifyübergang, Hell/Dunkel und große Schrift. Kein Installations-/Cloud-/App-Store-/Git-Rollout Teil dieses Änderungspakets; das zuvor installierte iPhone enthält diese neue Komposition noch nicht.

Verifikation: finaler generischer iOS-Debug-Build erfolgreich (`/tmp/skyos-iphone-20261015.QGZGEM/music-experience-final-ios.log`, BUILD SUCCEEDED). Alle sechs statischen Boundaryguards, DE-/EN-Stringdateiprüfung und Git-Whitespaceprüfung erfolgreich. MusicView umfasst 399 Zeilen. Keine funktionalen Tests; Android unverändert. Quelltext lokal auf main, ohne Commit/Push.
