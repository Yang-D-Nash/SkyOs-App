# Räumliche Orientierung und Gesten

## Produktlinie

Vertikales Lesen ist der Standard. Horizontales Wischen bleibt lokalen, erkennbaren Medienfolgen vorbehalten; niemals eine zusätzliche versteckte Hauptnavigation. Räumliche Tiefe entsteht durch stabile Ebenen, nachvollziehbare Übergänge und Rückkehr zum Ausgangspunkt, nicht durch beliebige Wischrichtungen.

Bildschirmdrehung und Scrollrichtung sind unabhängig. Hochformat kann eine horizontale Galerie besitzen; Querformat muss kein horizontal scrollender Screen werden.

## Vorhandene Konfiguration, 24.10.2026

- iPhone: Info.plist erlaubt nur Portrait. In diesem Paket nicht geändert.
- iPad: Portrait, umgekehrtes Portrait und beide Landscape-Richtungen erlaubt.
- Android: MainActivity ohne screenOrientation-Lock; eine Drehung kann die Activity neu erstellen. Kein configChanges-Workaround hinzugefügt. Bestehende Zustandswiederherstellung nicht pauschal als vollständig bewiesen behandeln.

Keine globale iPhone-Landscape-Freigabe, bevor Auth, Formulare, Tastatur, Kauf, Player und Rückwege dafür abgenommen sind. Auch ohne Drehfreigabe bleiben iPad-Fenstergrößen, Android-Mehrfenster und große Schrift relevant.

## Regel pro Bereich

| Bereich | Grundfluss | Horizontale Interaktion |
| --- | --- | --- |
| Home / Entdecken | vertikale Kapitel und klare Ziele | nur klar erkennbare Werkfolge, falls sie einen echten Nutzen hat |
| Musik | Künstlerauswahl, Songs und verknüpfte Werke | keine versteckte einzelne Künstleraktion; Player-Scrubbing lokal |
| Film | Kategorien, Ergebnisse, Player | Timeline/Galerie lokal; Vollbild getrennt von Screenrotation behandeln |
| Shop | Varianten → Menge → Warenkorb → Checkout | Produktgalerie darf blättern; Auswahl nie ausschließlich per Wischen erreichbar |
| Chat | Nachrichten und Eingabe vertikal | keine dekorativen Seitengesten am Texteingabefeld |
| Einstellungen / Owner | lesbare Gruppen und Formulare | kein horizontales Verstecken wichtiger Aktionen |

## In diesem Paket umgesetzt

- Android MusicCatalogHero: horizontalen Scrollcontainer um eine einzelne Künstleraktion entfernt. Der Aktion bleibt die verfügbare Breite und sie kann Text umbrechen.
- Android BrandPill: keine pauschale Ein-Zeilen-Kürzung, flexible Textbreite und interaktive Mindesthöhe 48 dp.
- iOS BrandHeroPill: mehrzeilige Textdarstellung priorisiert, Mindesthöhe aus vorhandenem Touch-Token. Keine neue Route, Datenabfrage oder Auswahlsemantik.
- Kein neues 3D-/Parallax-System und keine Querformatfreigabe.

## Noch notwendige Absicherungen

1. Zustände bei Drehung/Fensterwechsel erhalten: ausgewählter Künstler, Kategorie, Clip, Farb-/Größen-/Mengenauswahl, Warenkorb, offene Entwürfe und Chattext. Accountwechsel muss private Entwürfe weiterhin isolieren. Player darf durch Recomposition nicht doppelt starten.
2. Asynchrone Kaufaktionen nur einmal auslösen; Rotation ist kein neuer Kauf und keine Zahlungsbestätigung. Bestehende serverseitige Autorität und Request-Identität beibehalten.
3. Keine Konflikte mit Zurück-Geste, vertikalem Scrollen, Texteingabe oder Player-Scrubbing. Wischen abbrechen darf nicht als Kauf/Navigation zählen.
4. Safe Areas, Kameraausschnitt, Tastatur, kurze Höhe, Split View sowie große Schrift separat prüfen. Zweispaltiges Layout nur bei tatsächlich ausreichendem Platz, nicht allein wegen Landscape.
5. Reduce Motion: Tiefe bleibt durch Komposition/Verdeckung erkennbar. Bewegung darf nicht Voraussetzung für Orientierung sein. Eindeutige Ziele und Beschriftungen statt reiner Gesten.
6. Rückweg zur vorherigen Auswahl und Scrollposition, Screenreader-Reihenfolge und versteckte/offene Inhalte prüfen.

Diese Liste ist eine offene Abnahme, kein bereits nachgewiesener Vollständigkeits- oder Sicherheitsstatus. Statische Checks/Kompilation können Zustandsverlust und Gestenkonflikte nicht ausschließen. Funktionale Tests bleiben gemäß Owner-Vorgabe beim Owner. Keine Geräteinstallation oder Liveänderung.
