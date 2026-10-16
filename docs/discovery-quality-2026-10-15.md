# Entdecken: Klarheit und wiederverwendbare Bedienflächen

iOS Home-Karten erhalten kurze Zielbeschreibungen (DE/EN): Künstler/Releases, Filme/Projekte,
Kollektionen/Pieces und Konto/App. Neuer optionaler Subtitle im vorhandenen DestinationCard-
Baustein, kein neuer Parallelbaustein. Titel und Beschreibung dürfen vertikal wachsen.
Screenreader erhält die Beschreibung als Hinweis. Bestehende Navigation unverändert erhalten.

Der kompakte SkydownPortalChip erzwingt jetzt die vorhandene Minimum-Touch-Target-Rolle in beiden
Dimensionen; keine neue globale Schriftverkleinerung oder Abschneidegrenze. Bereits bestehende
Home-Grid-Anpassung an Accessibility-Schriftgröße bleibt erhalten.

Statische Prüfungen und Lokalisierungsprüfung; iOS-Buildprotokoll:
`/tmp/skyos-iphone-20261015.QGZGEM/discovery-quality-build.log`.
Keine Tests, Geräteinstallation, Funktions-/Screenshotabnahme oder Cloudänderung. Android noch
nicht angeglichen. Größere Kartenhöhe und lange Übersetzungen sind visuell noch abzunehmen.
