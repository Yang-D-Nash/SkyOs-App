# Musik → Film: sichtbare Auswahl

Die vorhandene Kataloglogik verknüpft Titel und Artists bereits. In diesem Durchgang
wird sie nicht durch unsichere Namensheuristiken ersetzt; die Präsentation wird verbessert.

## Umgesetzt

- `MusicRelatedVideoPicker` als kleines Präsentationsmodul je Plattform.
- Mehrere zugehörige Clips statt in einem Dropdown nun als aufklappbare Auswahl mit
  Thumbnail, vollständigem Titel und expliziter Play-Aktion.
- Anfangs höchstens drei sichtbare Zeilen, danach bewusste Erweiterung in Dreierschritten.
  Einklappen setzt das Limit zurück; geänderte Clip-IDs setzen den lokalen Zustand zurück.
- Einzelnes Video direkt auswählbar. Im iOS-Hub bleibt für einen einzelnen Treffer die
  vorhandene kompakte Aktion; auf Artist-Seiten und Android erscheint die Bildzeile.
  Diese Detaildifferenz ist keine behauptete vollständige 1:1-Parität.
- Wiederverwendet auf Songzeilen/Katalogflächen; Android-Dropdown-Wrapper entfernt.
- Große Schrift darf Titel umbrechen; dekorative Thumbnails/Icons ohne doppelte
  Screenreader-Beschriftung. Auf-/zu-Zustand als Accessibility-Wert beschrieben.
- Vorhandene Reduce-Motion-Helfer, keine erzwungene Wartezeit vor der Aktion.
- Bestehende Callbacks stoppen/pause Audio vor Video weiterhin im Feature, nicht
  im neuen Präsentationsmodul. Keine neue Playerinstanz oder Firestore-Abfrage.

## Grenzen

YouTube-Thumbnails sind zusätzliche bedarfsabhängige Bildabrufe, nicht Firebase-Storage-
Uploads. Bei mehreren Clips erst beim Aufklappen, anfangs höchstens drei je Auswahl.
Ein fehlendes Bild behält den lokalen Platzhalter; die Titelaktion bleibt verfügbar.
Das bestätigt weder Videoverfügbarkeit noch Nutzungsrechte oder vollständige Credits.
Keine Videos neu zugeordnet oder live veröffentlicht. Keine Installation.

Geräteabnahme offen: lange Titel, VoiceOver/TalkBack, mehrfaches Auf-/Zuklappen,
Artistwechsel, Rückkehr aus dem Player, Audiounterbrechung und schlechte Verbindung.
Keine Funktionstests aufgrund der vereinbarten Operator-Abnahme ausgeführt.

## Nachweis

Gerätefreier Gesamtcheck einschließlich Komponentenbudget bestanden
(`/tmp/skyos-related-final-quality.log`). iOS Debug unsigniert `BUILD SUCCEEDED`
(`/tmp/skyos-related-final-ios.log`), Android Release-Kotlin `BUILD SUCCESSFUL`
(`/tmp/skyos-related-final-android.log`). Keine visuelle oder funktionale Abnahme daraus ableiten.
