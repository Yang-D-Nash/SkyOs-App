# Skydown-Welt: native Räume und gemeinsame Einstiege

Stand: 31.10.2026. Lokaler Arbeitsstand auf Yotta, nicht veröffentlicht oder installiert.
Richtung: „Urban Cinema, Clear Control“. Die Marke darf inszenieren; Nachrichten,
Preise, Formulare und Handlungsfolgen müssen verständlich bleiben.

## Was dieser Durchgang tatsächlich verändert

Die bestehende Lichtarchitektur wird erweitert, nicht durch ein neues Framework
ersetzt. Farben, Lichtpositionen, Horizonte und Feldstärken sind auf beiden
Plattformen explizit definiert. Eine schmale seitliche Rahmengeometrie mit
auseinanderlaufenden Bodenlinien ergänzt den Tiefeneindruck. Die Lesemitte bleibt
frei von zusätzlichen Linien. Es gibt keine neue schwebende Bedienleiste.

| Bereich | Raum | Visuelle Aufgabe |
| --- | --- | --- |
| Home / Ankunft | `home` | Nachtblau, warmer Horizont: die gemeinsame Welt betreten |
| Musik | `music` | Violett, seitliche Bühne: Artists und Werke entdecken |
| Film / Video | `video` | Kupfer, diagonales Projektionslicht: reale Produktionen zeigen |
| Merch | `shop` | Gold, vertikale Präsentation: Auswahl und Preise ruhig lesen |
| KI / Agent | `intelligence` | Cyan, Lichtöffnung: Eingabe und Ergebnis fokussieren |
| Einstellungen / Owner | `administration` | Gedämpftes Schieferblau: Kontrolle statt Inszenierung |
| Nutzerchat / eigener Support | `connection` | Jade, seitliche Öffnung: persönliche Gespräche |
| Eigenes Profil | `identity` | Burgunder/Rosé, facettierte Bühne: persönliche Identität |

Chat und Profil bekommen erstmals eigene Räume statt der wiederverwendeten
Home-Fläche. Auf iOS erhalten Inbox und Gespräch denselben Hintergrund; auf Android
liegt der Hintergrund einmal um den Chatinhalt statt zusätzlich in der Inboxliste.
Nutzer-Support einschließlich Anfrageformular bleibt im Gesprächsraum. Zugewiesene
Anfragen und Supportqueue bleiben im Verwaltungsraum. Diese Unterscheidung ist
rein visuell und erteilt keine Berechtigung.

## Gemeinsame Hero-Komponenten

`BrandHeroSurface` und `BrandHeroCard` nehmen einen optionalen Raum entgegen.
Dessen Farben steuern ausschließlich dekoratives Bühnenlicht; Texte und Aktionen
behalten die vorhandenen semantischen Farben. Nicht umgestellte Aufrufstellen
behalten mit dem optionalen Standardwert ihr bisheriges Verhalten.

- Home, Musik, Film, Shop und Chat verwenden explizite Raumzuordnungen ihrer
  Einstiege; iOS-Ownerhub und beide Supportheader ebenfalls.
- Auf schmalen Displays bleibt das erste vorhandene Markenlogo sichtbar: 32 × 32
  Punkte/dp, vollständig eingepasst, ohne zusätzliche Kachel und ohne Cropping.
  Es bleibt dekorativ und ist kein neuer Button. Breite Layouts behalten ihre
  bestehende Markenpräsentation. Die Mercheinstiegsbühne zeigt das kombinierte Logo,
  der Filmeinstieg auf beiden Plattformen die Skydown-Marke.
- Android kürzt Titel, Beschreibung und Detailzeile des gemeinsamen Heros nicht
  mehr auf ein oder zwei Zeilen. Damit gehen auf schmalen Displays keine Hinweise
  stillschweigend verloren. Die Textlänge bleibt redaktionell zu pflegen.
- Androids Herotitel ist als native Accessibility-Überschrift markiert, wie bisher
  auf iOS. Vorhandene Buttons, Rückwege, Formulare und Accountgrenzen bleiben erhalten.

## Technische Grenzen und Betrieb

Die Raumblätter bleiben kleine native SwiftUI-/Compose-Komponenten. Die
Rahmengeometrie wird in Canvas beziehungsweise `drawWithCache` gezeichnet. Es gibt
keine neuen Foto-/Videoassets, Modellaufrufe, Firestorelistener, Abos, Timer oder
endlosen dekorativen Animationen. Vorhandene Bildabrufe und Appfunktionen können
weiterhin ihre bisherigen Betriebskosten verursachen; dies ist kein Eurodeckel.

Die vorhandene endliche Raumüberblendung bleibt erhalten. Reduce Motion wird
berücksichtigt. iOS deaktiviert dekoratives Licht weiterhin bei erhöhter
Kontrastanforderung beziehungsweise reduzierter Transparenz. Eine gleichwertige
Android-Kontrast-/Transparenzeinstellungsintegration ist damit nicht nachgewiesen.
Touchziele werden von den Hintergründen nicht abgefangen.

## Prüfung und verbleibende Abnahme

Der erweiterte statische Vertrag `scripts/check_spatial_color_contract.mjs` prüft
acht identische Hell-/Dunkelpaletten, ihre Geometrie und 13 Lichttokens. Er prüft
zusätzlich ausgewählte Raumzuordnungen, kompakte Logos, ungekürzte Hero-Texte und
die Überschriftensemantik. Die 30 Kontrastberechnungen betreffen ausschließlich
bestehende deckende Basistexte/-akzente gegen deckende Basisflächen, nicht Fotos
oder fertig zusammengesetzte Screens.

Prüfprotokolle liegen außerhalb des Repositories auf Yotta unter
`/Volumes/SkyOS-Workspace/IDE/CI-2026-10-31/` (`world-experience-*`). Der abschließende
Prüfstand wird in der Modernisierungs-Ausführungsliste festgehalten.

Offen bleiben insbesondere der gerenderte Vergleich aller Screens in Hell/Dunkel,
Großschrift, Tastatur- und Querformatzustände, Kontrast über Fotos sowie Messungen
von Framerate und Energieverbrauch. Einzelne spezialisierte Editor-/Adminflächen
sind durch die gemeinsamen Komponenten nicht automatisch vollständig neu gestaltet.
Es wurden in diesem Durchgang keine Funktionstests ausgeführt und keine vollständige
Funktions- oder Pixelparität behauptet. Installation, Commit/Push, Server- und
Storeänderungen bleiben ausdrücklich außen vor.
