# Katalogfreigabe und Farbauswahl

## Bestätigter Datenstand

Der autorisierte Operatorlauf von `scripts/publish_prepared_merch.mjs --apply` hat 15 vorbereitete Start-Pieces, drei Kategorien und 127 Varianten freigegeben und anschließend zurückgelesen. Updates waren durch Firestore-updateTime-Vorbedingungen gegen zwischenzeitliche Änderungen geschützt. Private Kosten wurden nicht in öffentliche Dokumente kopiert.

Der globale Shop bleibt geschlossen; `launchCostsReviewed` bleibt false. Full-Zip und Tank bleiben außerhalb des 15-Piece-Startumfangs. Keine Zahlung oder Produktionsbestellung wurde ausgelöst. Variantenfreigabe ist kein Nachweis aktueller Lieferantenbestände.

## Lokale UI-Änderungen

- Farben als adaptives Raster statt seitlich versteckter Auswahl.
- Keine erfundenen XS–XL-Ersatzgrößen bei fehlenden verkäuflichen Varianten.
- Detail-Kaufbereitschaft verlangt einen positiven Preis.

## Offen

Statische Shop-Grenzen, JavaScript-Syntax und `git diff --check` erfolgreich. Signierter iOS-Debug-Build erfolgreich (`/tmp/skyos-color-selection-20261016.log`). Dies ist keine funktionale Abnahme.

Die Front-/Rückbilder sind produktbezogen, nicht farbbezogen. Echte Mockups je Colorway und deren eindeutige Zuordnung fehlen noch; die bestehende Galerie darf nicht als farbsynchrone Vorschau ausgegeben werden. HORIZON bleibt absichtlich schwarze Kleidung mit blauem Motiv. Gesamte App, Checkout und visuelle Geräteabnahme sind nicht abschließend verifiziert. Keine Test-Suite ausgeführt; diese Änderung ist noch nicht erneut auf dem Gerät installiert.
