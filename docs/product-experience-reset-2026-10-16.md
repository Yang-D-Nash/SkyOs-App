# Produkt-/UX-Neuausrichtung: funktionierende Wege statt Fertig-Prozente

## Ausgangslage und ehrlicher Status

Der Betreiber meldet unzureichende Kundenführung trotz umfangreicher Quelltext- und Katalogarbeit. Vollständige Daten, Modulprüfungen und erfolgreiche Builds sind keine funktionale oder visuelle Abnahme. Frühere pauschale Fortschrittsaussagen sind nicht als Produktreife zu interpretieren. Keine seriöse Gesamtprozentzahl ohne Rollen-/Screen-/Flowprüfung.

Direkt im Quelltext bestätigt: ShopView ersetzte bei geschlossenem Shop für Nicht-Admins den gesamten Katalog durch ShopClosedScreen. Kunden konnten deshalb keine Produktdetails, Farben oder Größen erreichen. Admin-Produktdetails verwendeten dagegen `isStoreOpen || isAdmin`, also einen abweichenden Kaufbereitschaftsstatus. Beide Unterschiede im aktuellen Arbeitsschritt entfernt: veröffentlichter Katalog bleibt durchsuchbar, Pausenhinweis oben, Kaufbereitschaft nutzt den tatsächlichen Shopstatus. Keine Serverfreigabe geändert. Ob weitere Auswahlprobleme auf dem Gerät bestehen, bleibt zu prüfen.

## Verbindliche Produktentscheidungen

- Kunden bedienen eine verständliche Marken-App, keine technische Verwaltung. Begriffe wie SKU, Provider, Runtime, Kostenbasis oder Launchscope gehören nicht in Kundenaktionen.
- Globale Inhalte/Katalogpflege nur durch Owner bzw. ausdrücklich autorisierten Admin. Künstlerzuordnung ist keine globale Administrationsberechtigung.
- Owner ordnet registrierte Accounts bestimmten Artist-Seiten zu. Ein zugeordnetes Konto erhält nur vereinbarte Rechte dieser Seite, keine Rollen-/Zuordnungsverwaltung. Bestehendes `editorUids` ist Ausgangspunkt, kein Beweis vollständig abgesicherter Regeln.
- Musik = entdecken, Künstler, Songs/Wiedergabe. Studio = NICMA MUSIC als Künstleridentität plus klar abgegrenztes Leistungsangebot. Keine konkurrierenden oder doppelt gepflegten Einstiegspunkte ohne nachvollziehbare Beziehung.
- Shop = Kollektion → Piece → Farbe/Größe → Warenkorb → transparente Zusammenfassung → Zahlung → Bestätigung/Bestellstatus. Geschlossen bedeutet Bestellungen pausiert, nicht zwangsläufig unsichtbare Kollektion.
- Nutzerchat ist ein eigener noch offener Produktbereich; KI-Chat ist kein Ersatz. Datenschutz, Blockieren/Melden, Moderation und Kosten müssen vor Umsetzung geklärt werden.

## Phasen und Abnahmekriterien

### 1. Bestandsaufnahme und blockierte Kernwege

Alle erreichbaren Screens und Einstiege aus MainTabView erfassen, für Gast/Kunde/zugeordneten Artist/Admin/Owner gegenüberstellen. Pro Screen Zweck, Hauptaktion, Nebenaktionen, Lade-/Leer-/Fehler-/Offlinezustand, Rückweg und zuständiges Modul dokumentieren. Kunden-Shop zuerst: sichtbare Farb-/Größenauswahl, korrekter Bild-/Preiswechsel, nicht lieferbare Auswahl verständlich, Kaufen nur bei Freigabe. Danach Warenkorb/Checkout/Bestellstatus. Nicht durch Schönheitsarbeit an Nebenflächen verdecken.

### 2. Rollen und Inhaltsbesitz

ArtistPagesService, Bearbeitungsoberflächen, Zuordnungsverwaltung und Firestore-/Storage-Regeln gemeinsam prüfen. Erlaubnismatrix erstellen: wer darf lesen, erstellen, Inhalt ändern, Account zuordnen, löschen? Identitätsänderung/Umbenennung und NICMA-Mirroring separat prüfen: derzeit save + delete und zweite Spiegelmutation, daher kein belegter atomarer Gesamtvorgang. Erst dann fokussierte Adapter/Use-Cases und ownerseitige Zuordnung verbessern. Keine bestehende Berechtigung still erweitern.

### 3. Informationsarchitektur und Sprache

Home als Orientierung mit wenigen klaren Wegen. Musik/Studio/Video/Shop mit eindeutiger Aufgabe und konsistentem Rückweg. NICMA-Künstlerseite und Studioangebot gemeinsam verständlich präsentieren, Inhalte nur einmal verwalten. Einstellungen für Kunden auf Konto, Datenschutz, Benachrichtigungen, Hilfe und Bestellungen reduzieren; Verwaltung klar getrennt. Deutsche Texte durchgängig verständlich, keine unnötigen technischen Labels oder dekorativen Statuszahlen.

### 4. Wiederverwendbare Interaktion

Bestehende Tokens nutzen und Featurekomponenten für Auswahl, Detailkopf, Mediengalerie, Zustandsanzeige, Hauptaktion und Bestätigung konsolidieren. View → Zustand/Use-Case → Repository; keine neuen Firebase-Aufrufe in Views. Große Dateien schrittweise entlang Verantwortlichkeiten zerlegen, keine kosmetischen Frameworkwechsel. Auswahlzustand, Lade-/Fehlerfeedback und eindeutige deaktivierte Aktionen vor Animationen fertigstellen.

### 5. Zusammenhängendes Erlebnis

Kleine Übergänge für Auswahl, Medienwechsel, Bereichswechsel und Warenkorbübernahme; klare sichtbare Reaktion plus zurückhaltende Haptik. Keine künstlichen Wartezeiten, keine animierten Kosten-/Sicherheitsversprechen. Reduce Motion, VoiceOver, große Schrift, Hell/Dunkel, kleine Displays berücksichtigen. Motion-Tokens bündeln statt pro Screen willkürlicher Werte. Kein Autoscroll, der Nutzerposition überschreibt.

### 6. Abschluss pro Weg, nicht pro Datei

Pro Paket getrennt ausweisen: Quelltext umgesetzt, statisch geprüft, gebaut, installiert, vom Betreiber funktional/visuell abgenommen, Server veröffentlicht. Keine Testsuiten ohne erneute Freigabe; derzeitige Betreiberentscheidung bleibt bestehen. Eine ausgelassene Prüfung bleibt offen und wird nicht durch Build-Erfolg ersetzt. Keine Gesamtfertigmeldung, bis die Kernwege und Rollen nachvollziehbar abgenommen sind.

## Nächstes Arbeitspaket

Nach dem sofortigen Shop-Einstiegsfix: Screen-/Rolleninventar erstellen, Kunden-Produktdetail und Warenkorb auf eindeutige Hauptaktion sowie vollständig nachvollziehbare Variante prüfen. Danach Artist-Zuordnung und NICMA-Musik/Studio-Verknüpfung. Übrige Bereiche anhand derselben Matrix überarbeiten. Kein App-Store-/Cloud-Rollout aus diesem Plan ableiten.
