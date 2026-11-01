# Lichtwelten, Farbe und Orientierung

Stand: 30.10.2026. Umsetzung im lokalen main-Arbeitsstand auf Yotta.
Nach gesondertem Installationsauftrag auf Nash installiert; Paketsignaturprüfung
und devicectl-Installation erfolgreich. Keine Deinstallation, kein bewusster
Datenreset oder automatischer Appstart. Kein Commit/Push, Cloud-Rollout oder
Storeupload. Android nicht installiert; visuelle Betreiberabnahme bleibt offen.

Nachfolgende Composer-, Farb- und Editorial-Änderungen wurden nur lokal
weiterentwickelt und sind durch die obige frühere Installation nicht auf Nash.
Der jeweilige jüngste Stand steht in der Ausführungsliste.

## Erweiterung: Musikbühne und reale Produktgalerie — lokal

- Die ausgewählte Artist-Bühne erhält auf beiden Plattformen eine größere
  gemeinsame Markenschrift, mindestens 240 Punkte hohen Bildraum, eine ruhig
  hinterlegte Fokuskennzeichnung und den vorhandenen statischen Cinema-Rahmen.
  Foto, Fallback und Schutzverlauf bleiben; keine automatische Wiedergabe und
  keine Behauptung „gerade läuft“. Navigation und Spotify-Ziel bleiben unverändert.
- Featured-Pieces und kleine Shop-Empfehlungen verwenden vollständige, eingepasste
  Produktbilder. Der Hauptprint wird nicht mehr für eine vollflächige Fotowirkung
  abgeschnitten. Echte Produktbilder beziehungsweise neutrale Platzhalter bleiben
  klar von neuen/fiktiven Designs getrennt.
- Androids bisher rein textliche Empfehlungen erhalten wie iOS Bilder. Die
  Galerie bleibt auf fünf Einträge begrenzt, in LazyRow/LazyHStack werden nur
  benötigte Ansichten aufgebaut. Vorhandene öffentliche Bild-Overrides werden
  berücksichtigt. Es gibt keine zusätzliche Katalogabfrage; beim Anzeigen können
  aber normale Bildabruf-/Storage-/Transferkosten entstehen. Kein Nullkostennachweis.
- Deckende Produktflächen halten Namen und Preise lesbar. „Piece ansehen“ führt
  nur zur vorhandenen Detailseite und kauft nichts. Preis-/Steuer-/Verfügbarkeits-
  und Ownerfreigaben wurden nicht verändert. Die Android-Galerie ist als eigene
  SDK-freie Präsentationskomponente aus dem Legacy-Screen gelöst; das fokussierte
  Bild-UI nutzt lediglich den vorhandenen Bildlader.
- Der neue Editorial-Quellvertrag prüft diese gezielten Grenzen. Er bestätigt
  weder gerenderte Bilder, echte Lieferbarkeit, Checkout noch Framerate. Reale
  Bildabrufe, Großschrift, Kontrast über Fotos, Layoutvergleich und Geräteabnahme
  bleiben offen. Keine Installation, kein Push oder Cloud-Rollout dieses Passes.

## Für Nutzer: mehr Tiefe, klarere Einstiege

Die gewählte Richtung bleibt „Urban Cinema, Clear Control“. Fotos und Arbeiten
bleiben die Marke; die Bedienung ist kein Filmset. Statt derselben graublauen
Lichtwäsche bekommt jeder Hauptbereich eine eigene, zusammengehörige Raumwirkung.

| Bereich | Lichtwelt | Räumlicher Aufbau |
| --- | --- | --- |
| Home | Kobalt mit warmem Horizont | Geschwungene Ferne, kühles Hauptlicht und warmer Gegenpol |
| Musik | Indigo und Violett | Diagonale Bühne mit anders positionierter Lichtquelle |
| Video | Kupfer und dunkles Karmin | Projektorartige Dreiecksfläche |
| Shop | Messing und warmer Bernstein | Nach hinten zulaufende Galeriefläche |
| KI / Agent | Petrol und Blaugrün | Linsenartige Lichtfläche |
| Einstellungen / Owner | Zurückhaltendes Stahlblau | Ruhigere Ebene für Kontrolle und längeres Lesen |

Hell und Dunkel haben eigene Werte: Lichtfarben werden nicht bloß invertiert.
Ein deckender ferner Grund, Haupt-/Gegenlicht, geometrische Lichtfläche und
ruhiger Vordergrund erzeugen Bildtiefe. Das ist optische Schichtung, keine
echte 3D-Szene oder behauptete räumliche Geräteerfassung.

Heroes wirken stärker angehoben; Text-, Formular- und Statusflächen behalten
einen deckenden lesbaren Untergrund. Foto-Scrims bleiben bestehen. Fehlende
Hero-Fotos bekommen einen dunklen Rückfalluntergrund unter weißem Text.
Markenabbildungen werden nicht mehr pauschal auf halbe Sichtbarkeit reduziert.

Auf Home erklären die vier Leistungsbereiche bereits geschlossen ihren Umfang.
Nummerierte Symbolflächen, erkennbare Plus/Minus-Zustände und klarere nächste
Schritte ersetzen keine bestehenden Aktionen. Es bleibt jeweils nur ein
Leistungsbereich geöffnet. Recording und Mixing/Mastering sind ausdrücklich
Yang D. Nash beziehungsweise Nicma zugeordnet. Ein Projektentwurf wird weiterhin
nicht ohne weitere Handlung versandt oder gebucht.

## Für Owner: unveränderte fachliche Autorität

Dieser Schritt ändert keine Rollen, Varianten, Preise, Steuern, Bestellungen,
Zahlungszustände, Shop-Freigaben oder Chat-/KI-Quoten. Die Lichtwelt eines Bereichs
ist kein Zahlungs-, Speicher- oder Erfolgsnachweis. Erfolg und Fehler bleiben
an beschriftete fachliche Zustände gebunden, nicht an die dekorative Raumfarbe.

Es werden keine neuen Fotos/Videos geladen, keine Medien bei Firebase angelegt,
keine Dienste hinzugebucht und keine Analyse-/Modellaufrufe ergänzt.
Bestehende Dienste der App bleiben unabhängig davon konfiguriert.

## Für Entwickler: zentrale Verträge statt Screen-Sonderfarben

- Gemeinsame Basisrollen liegen weiterhin in `Appcolors.swift` und `Color.kt`.
  Akzente sind Kobalt/Indigo/Messing; Vordergrundfarben berücksichtigen die
  tatsächliche helle oder dunkle Füllfläche. Androids Messing-Button verwendet
  hellen Inhalt; selektierte iOS-Iconflächen nutzen im Dunkelmodus dunkle Tinte.
- `SkydownAtmospherePalette.swift/.kt` trennen sechs Raumidentitäten von den
  Renderern. Top/Mitte/Boden, Haupt-/Gegenlicht, Geometrie und Lichtstärken
  besitzen übereinstimmende Werte auf beiden Plattformen.
- SwiftUI rendert lokale Canvas-/Gradientenflächen. Compose hält Pfadgeometrie
  in `drawWithCache`; laufende Farbübergänge werden beim Zeichnen gelesen,
  nicht über Layout-Neuberechnung getrieben. Renderer und Palette bleiben
  fokussierte UI-Dateien ohne Firebase-/Providerzugriff.
- Nur endliche Bereichswechsel animieren. Bestehende Press-/Arrival-Reaktionen
  bleiben. Keine Dauer-Timer, Ambient-Renderloops, eigenen Runtime-Shader, Blur-Effekte
  oder Frameworks. Reduzierte Bewegung deaktiviert beziehungsweise verkürzt
  diese Übergänge; iOS reduzierte Transparenz/erhöhter Kontrast erhält einen
  deckenden neutralen Rückfallzustand. Keine weitergehende Android-
  Kontrast-/Transparenzeinstellung wird als neu implementiert behauptet.
- Die bisherigen Farbtönungsargumente der allgemeinen Hintergrundfunktionen
  bleiben für Aufrufer quellkompatibel, bestimmen aber nicht mehr die Raumfarbe.
  Deckende Grundflächen ersetzen abwechselnde transparente Farbstreifen.
  Die gezielte Android-UnusedParameter-Ausnahme betrifft nur diese Fassade.

## Kontrast, Quellen und offene Abnahme

Grundlage sind die Anforderungen an verständlichen Farbeinsatz und klare
Inhaltsebenen in [Apples Farbrichtlinien](https://developer.apple.com/design/human-interface-guidelines/color)
und die getrennten Farb-/Inhaltsrollen von
[Material 3 in Compose](https://developer.android.com/develop/ui/compose/designsystems/material3).
Der statische Mindestvergleich von 4,5:1 für normale Textpaare folgt
[WCAG 2.2, Kontrast Minimum](https://www.w3.org/WAI/WCAG22/Understanding/contrast-minimum.html).
Die konkrete Palette und die räumliche Interpretation sind eine
Produkt-/Designentscheidung, kein behauptetes Forschungsergebnis dieser Quellen.

`check_spatial_color_contract.mjs` vergleicht sechs Hell-/Dunkelpaletten,
Geometrie/Horizonte, elf Lichtstärken und 30 deckende Basis-Text-/Akzentpaare.
Es prüft außerdem gezielt UI-Dateigrenzen, fehlende Daueranimation/IO und
vorhandene Accessibility-Rückfallpfade. Das misst keine gerenderten Screens.

Bei der Quellprüfung wurden zu dunkle helle Bodenflächen und zu schwache
Begleittexte über Lichtfeldern erkannt: hellere Bodenfarben, dunklerer
Hellmodus-Begleittext, hellerer Dunkelmodus-Begleittext und begrenzte Lichtstärken
beheben die offensichtlichen Tokenkombinationen. Statische sRGB-
Kompositionsstichproben sind lediglich zusätzliche Anhaltspunkte. Kleine
Kapitelnummern verwenden normale Textfarbe statt Messing auf Messing.

Offen bleiben die visuelle Geräteabnahme, Großschrift/VoiceOver/TalkBack,
Langtexte/Übersetzungen, Scroll-/Querformatansichten, reale Foto-/Textüberlagerungen
sowie Leistungs-/GPU-/Akkumessung. Kompilation und Quellprüfungen beweisen weder
vollständige 1:1-Darstellung noch WCAG-Konformität oder unveränderte Framerate.
Neue deutsche Home-Texte besitzen teilweise nur Fallback-Lokalisierung;
eine vollständige Übersetzung aller Sprachen ist nicht Bestandteil dieses Passes.

Die jeweils abschließenden Build- und Prüfbelege stehen in der
[Ausführungsliste](modernization-execution-checklist.md).
