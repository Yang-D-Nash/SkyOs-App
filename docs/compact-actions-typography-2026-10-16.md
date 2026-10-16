# Kompakte Aktionen ohne gequetschte Typografie

## Gestaltungsregel

Bekannte Werkzeugaktionen dürfen in engen Toolbars als Icon erscheinen. Pflicht: zugänglicher Aktionsname, mindestens 44pt-Touchfläche, Lade-/Sperrzustand und kein stiller Bedeutungswechsel. Mehrdeutige Inhaltsaktionen, Preise, Größen/Farben und Statusinformationen bleiben lesbarer Text. Keine pauschale Verkleinerung oder Abschaltung großer Schrift.

## Umgesetzt

- Gemeinsamer SDK-freier `SkydownToolbarAction`: wahlweise Icon-only oder ViewThatFits mit Text/Icon-Fallback, 44pt-Minimum, VoiceOver-Label, Ladesemantik, Hilfehinweis, bestehende Haptik/Tactile-Rückmeldung und Mehrfachaktionsschutz während Laden.
- Artisttoolbar: Abbrechen als xmark (mit bestehender Verwerfbestätigung), Speichern als checkmark mit ProgressView, Bearbeiten als pencil. Keine Caption-Textkapseln neben langen Artisttiteln mehr. Bestehende IDs und Busy-Gates erhalten.
- Produkteditor-Speichern und gemeinsamer Katalog-Editor-Rückweg verwenden denselben Baustein; bestehende Validierung/Verwerfbestätigung erhalten.
- Bot-/Agent-Statuschips dürfen umbrechen statt auf 82 Prozent geschrumpft und einzeilig abgeschnitten zu werden. KI-Bildvollansichtstitel darf ebenfalls seine natürliche Höhe nutzen.
- Neue Toolbar-/NICMA-Präsentationsbausteine in statischen Screen-Boundary-Guard aufgenommen: begrenzte Größe und keine neue Infrastruktur in Präsentationskomponenten.

## Grenzen und Abnahme

Kein vollständiger visueller Pass über alle Screens. Kalkulator enthält weitere minimumScaleFactor-Stellen, deren Zahlen-/Layoutkontext separat zu prüfen ist. Keine Icons anstelle von Farb-/Größen- oder Zahlenauswahl. Keine Zusage, dass ViewThatFits jede native Toolbar-Platzverteilung auf jedem Gerät identisch auflöst; integrierte Editorleisten verwenden deshalb explizit Icons. Keine Testsuiten, Installation oder Cloudmutation. VoiceOver, große Schrift, kleine Geräte, Hell/Dunkel und Dialogfolge benötigen Geräteabnahme. Arbeit auf main ohne Commit/Push.

## Prüfungen

Shop-, Settings- und Screen-Boundary-Prüfungen sowie `git diff --check` erfolgreich. Signierter iOS-Debug-Build erfolgreich (`/tmp/skyos-compact-actions-20261016.log`, `BUILD SUCCEEDED`). Dies ist keine funktionale/visuelle Abnahme.
