# Profil und Einstellungen: Platz und Orientierung

## Änderungen

Die Bereichsauswahl der Einstellungen ist als `SettingsRootNavigation` ausgelagert. Der Baustein erhält Auswahl und Sichtbarkeitswerte, liest aber keine Konten und führt keine Verwaltungsaktionen aus. Die bestehenden Gäste-/Login-/Owner-Sichtbarkeiten bleiben unverändert. Kurze Beschreibungen erklären persönliches Konto, freigegebene Werkzeuge und globale Verwaltung; Menüpunkte erhalten passende Symbole. Bestehende Root-State-/Kontowechselbehandlung bleibt in SettingsView. Keine Rechte aus der Auswahl ableiten.

Profilbilder erhalten vor dem runden Zuschnitt eine explizite Bildgröße; auch die äußere Avatarfläche wird begrenzt. Lange Benutzernamen und Kurzzeilen dürfen ihre natürliche mehrzeilige Höhe nutzen. Socialaktionen verwenden Text mit Symbol, wenn Platz vorhanden ist, sonst nur Symbol mit zugänglichem Aktionsnamen und Hilfe. Touchhöhe und bestehende Tactile-Rückmeldung erhalten. Kein Löschen/Kürzen von Profildaten, kein automatisches Öffnen externer Links.

Der neue Settingsbaustein wird vom bestehenden statischen Screen-Guard auf Größe und verbotene Infrastruktur geprüft. Keine unnötige neue Architektur-/UI-Bibliothek eingeführt.

## Grenzen

Kein vollständiger Konto-/Recovery-/Lösch-/Galerieaudit. Andere Hero-Metadaten und feste Farben bleiben separat zu beurteilen. ViewThatFits-Fallback und lange Namen benötigen visuelle Geräteabnahme mit großer Schrift und kleinem Display. Neue Orientierungstexte derzeit deutsch; weitere Übersetzungen offen. Sichtbarkeitswerte sind keine Serverberechtigungsprüfung. Keine Testsuiten, Installation, Cloudmutation, Commits oder Pushes. Arbeit auf main.

## Prüfungen

Screen-, Shop- und Settings-Komponentengrenzen sowie `git diff --check` erfolgreich. Signierter iOS-Debug-Build erfolgreich (`/tmp/skyos-profile-settings-layout-20261016.log`, `BUILD SUCCEEDED`). Keine funktionale oder visuelle Abnahme.
