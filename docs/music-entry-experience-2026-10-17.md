# Musikeinstieg: direkter Katalog statt zusätzlicher Umweg

## Implementiert (iOS)

- Artist-Auswahl vor die große Fokusdarstellung verschoben. Die Fokusdarstellung bleibt
  filmisch, ist auf dem Einstieg aber kompakter. Große Schrift darf weiterhin vertikal wachsen.
- Der öffentliche, zugeordnete Song-/Videokatalog ist direkt am Musikeinstieg erreichbar.
  Die kanonische öffentliche Artist-Zuordnung gilt auch im Skydown-Musikeinstieg, ohne Rollen,
  Kontozuordnungen oder Artist-Seiten umzuschreiben. Bestehende Review-Sichtbarkeit wird respektiert.
- Ein Eintrag öffnet den YouTube-Player direkt; weitere zugeordnete Clips bleiben aufklappbar.
  Die normale YouTube-Play-Aktion im Embed ist weiterhin nötig, kein Autoplay zugesagt.
- Echte YouTube-Thumbnails über validierte Video-IDs; Fallback bei fehlenden/fehlerhaften Bildern.
  Keine künstlichen Cover oder aus Titeln geratenen Verknüpfungen.
- Song-/Videotitelsuche mit normalisierten Suchwörtern und Formatfilter Alle/Videos/Shorts.
  Bei null Treffern gibt es Zurücksetzen. Jeweils sechs Gruppen, weitere nur auf Nutzeraktion.
  Artist-Suche und Suche innerhalb des gewählten Artist-Katalogs bleiben getrennte Suchbereiche.
- Dieselben Songzeilen/Filter werden auf Artist-Seiten wiederverwendet. Fokus, Bedienziele,
  ruhige Inhaltsflächen und vorhandene Kontrast-/Transparenzanpassungen werden nicht neu erfunden.
- Artistwechsel lässt keinen vorherigen Artist-Katalog unter der neuen Überschrift stehen.
  Filter/Seitengröße werden beim Artistwechsel zurückgesetzt; bei einer Player-Rückkehr bleiben
  sie bestehen, solange SwiftUI die Section-Identität erhält.

## Module und Datenzugriff

- `MusicCatalogSongRow`: Darstellung und expliziter Auswahl-Callback.
- `MusicCatalogControls`: Bindings/Werte, kein Firebase-Zugriff.
- `ArtistVideoCatalog`: reine Gruppierung/Filterung, nur verknüpfbare öffentliche YouTube-Medien.
- `ArtistVideoCatalogViewModel`: behält den laufenden öffentlichen Listener beim Artistwechsel
  und ordnet den zuletzt geladenen öffentlichen Katalog lokal neu zu. Späte Callbacks werden
  weiterhin durch eine Generationskennung verworfen.
- Beim Öffnen der separaten Artist-Seite wird die Beobachtung des darunterliegenden Einstiegs
  pausiert; nach Rückkehr wird sie wieder aufgebaut. Keine Zusage von null erneuten Reads.

## Kosten / Grenzen

Der Einstieg liest jetzt den vorhandenen öffentlichen Videokatalog. Firestore-Lesekosten sind
möglich; die Wiederverwendung eines laufenden Listeners ist keine Kostenobergrenze. UI-Gruppen
sind keine serverseitige Pagination. Der zugrunde liegende Adapter liest weiterhin den gesamten
öffentlichen Katalog. Thumbnails werden von YouTube geladen, Videos nicht in Firebase gespeichert.

Keine Daten-/Rules-Mutation, kein Frameworkwechsel, kein appweiter Playback-Koordinator und keine
Vollsong-Audioextraktion. Unklare Credits bleiben unzugeordnet. Android-Parität steht noch aus.
Keine globale Song-Suche über alle Artists; derzeit Suche im ausgewählten Artist.

## Verifikation

Abschließender signierter iOS-Debugbuild erfolgreich:
`/tmp/skyos-music-entry-final-build-20261017.log` (`BUILD SUCCEEDED`). Screen-/Settings-/Shop-
Guards, DE/EN-Strings und Whitespace statisch geprüft. Keine funktionalen Tests, visuelle Simulator-/Geräteabnahme, Installation
oder Store-Veröffentlichung. Statische Guards ersetzen keine Prüfung des tatsächlichen Erlebnisses.

## Betreiberabnahme

1. Artist wechseln → richtige Titel, Bilder, Leer-/Fehlerzustände ohne vorherigen Katalog.
2. Song wählen → richtiger Embed; weitere Clips öffnen → richtiger Clip.
3. Format wechseln / nach Clip suchen → passende Gruppe; null Treffer → Filter zurücksetzen.
4. Player schließen / Artist-Seite öffnen und schließen → nachvollziehbarer Kontext, keine
   dauerhaft parallel laufenden Kataloglistener durch diesen Einstieg.
5. Große Schrift, VoiceOver, Hell/Dunkel und Reduce Motion/Transparency prüfen.
6. Netzwerkfehler und fehlendes Thumbnail dürfen die Text-/Playeraktion nicht verdecken.
