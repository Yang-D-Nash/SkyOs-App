# Übersicht statt Doomscrolling

Betreiberklärung: „Doomscrolling“ in der gesamten App reduzieren, keine Zoomgesten
sperren. Keine technische Scrollsperre, kein Abschalten von Dynamic Type oder
systemweiten Bedienungshilfen. Ziel: kurze Einstiege, klarer Abschluss, gezielte
Vertiefung und bewusste Navigation statt immer längerer Inhaltsstrecken.

## Erstes lokales Paket

- Piece-Editor zeigt jeweils einen von sechs Bereichen: Piece/Kategorie, Bilder,
  Varianten, Preise/Kosten, Größentabelle, Veröffentlichung. Gepinnter Menü-Picker
  bleibt erreichbar; Bereichwechsel setzt die Form-Scrollposition zurück, nicht
  die Entwurfswerte. Speichern-/Verwerfenpfad weiter zentral, keine Autosaves.
- Variantenliste zeigt kompakte aufklappbare Zeilen statt sämtlicher Eingabefelder.
  Vorhandene Binding-Werte bleiben im Parent; Zuklappen löscht keine Änderung.
- Video-Filmauswahl zeigt sechs Clips je Seite und explizites Vor-/Zurückblättern.
  Keine automatische Nachladung/Endlosverlängerung in dieser Auswahl. Auswahl
  schließt den Bereich und fokussiert den vorhandenen Playerpfad.
- Keine Preis-/Kosten-/Bestell-/Freigabelogik verändert; keine Cloudmutation.

Der getrennte MerchEditorAreaPicker ist wiederverwendbare Präsentation ohne IO,
im statischen Shopguard erfasst. Ursprünglicher Editor-Umbau erfolgreich kompiliert
(/tmp/skyos-merch-editor-navigation-20261016.log). Gesamtes Paket mit Videopaginierung
ebenfalls erfolgreich kompiliert: /tmp/skyos-bounded-editor-video-20261016.log.
Statischer Shopguard und git diff --check bestanden.
Keine Funktionstests, Geräteinstallation oder visuelle Abnahme in dieser Runde.

## Appweiter Fortsetzungsplan

### Fünftes lokales Paket: Owner-Aufgaben

Shopkonfiguration in drei gezielt anwählbare Aufgaben trennen: Kundenversand,
Rechnung/Steuer und Kosten/Margenschutz. Menü im Commerce-Arbeitsbereich gepinnt;
Eingaben weiterhin Parent-State, bestehender gemeinsamer Speicherweg unverändert.
Bereichswechsel ist kein Speichern. Anders als SettingsRoot-Bereichswechsel nicht
die ganze Shopverwaltung verlassen, keine Preis-/Verkaufs-/Livekonfigurationsänderung.

FAQ-/Inspirationseditoren in der KI-Konfiguration als kompakte Disclosure-Einträge.
Zusammenfassung maximal 100 Zeichen, vollständiger Inhalt bleibt in den Eingaben;
Binding-Arrays im Parent behalten ungespeicherte Werte beim Zuklappen. Bestehende
Speichern-/Veröffentlichen-/Löschaktionen unverändert. Nutzerverwaltung mit ihren
lokalen Kartenentwürfen nicht blind aufklappbar umgebaut (Verlustgefahr bei neuem
Subview-State). Rollen-/Konto-/Serverrechte bleiben unverändert.

Shop-/Settingsguards und diff --check bestanden. Buildnachweis
/tmp/skyos-owner-compact-navigation-final-20261016.log und finaler Nachlauf
/tmp/skyos-owner-compact-navigation-verified-20261016.log beide BUILD SUCCEEDED.
Keine Funktionstests, Installation, Cloudmutation oder Gitcommit/Push.

### Viertes lokales Paket: Einstellungen und KI

Einstellungen: der vorhandene Wechsel Persönlich/Studio/Command ist als natives,
gepinntes Menü außerhalb der Scrollstrecke erreichbar; rollengebundene Auswahl
erhalten, kein Duplikat im Seiteninhalt. Die einzelnen langen Owner-Unterbereiche
sind dadurch nicht vollständig neu strukturiert; keine falsche Komplettmeldung.

KI-Chatauswahl: Titel-Suche, acht Sessions pro Seite, Reset bei Suche/Sessionliste,
aktive Session weiterhin separat umbenennbar; leere Suchergebnisse erklärt.
Aktueller KI-Dialog: automatisches Folgen nur in Nähe des unteren Randes (120 pt),
beim Lesen älterer Nachrichten keine erzwungenen Streaming-Sprünge. Sichtbare Aktion
„Neueste Nachricht“ erlaubt bewusstes Zurückkehren, Sessionwechsel setzt Followmodus.
Kein Abschneiden des Chatkontexts und keine Änderung der KI-/Kostenlogik.
Das ist der vorhandene KI-Chat, **keine neu implementierte Nutzer-zu-Nutzer-Kommunikation**.

Verifikation: /tmp/skyos-bounded-ai-settings-20261016.log und abschließender
Gesamtbuild /tmp/skyos-bounded-ui-final-20261016.log beide BUILD SUCCEEDED.
Shop-/Settings-Architekturguards und diff --check bestanden.
Keine Funktionstests, Cloudmutation oder Installation; Scroll-/Streaming-/Tastatur-
und Kontowechselabnahme manuell offen. Android weiterhin nicht auf diese Pakete migriert.

### Drittes lokales Paket: Shop, Profilgalerie, Bestellungen

- Shop-Kundenliste: sechs Pieces je Seite, Reset bei Kollektion/Suche/ID-Liste;
  Produktsuche über Name/Beschreibung/Kategorie/SKU, klare Leermeldung bei keinen
  Treffern. Bestehender Lane-Filter bleibt. Kuratierter Zusatzblock standardmäßig
  zugeklappt und während Suche nicht angezeigt, damit keine unpassenden Picks neben
  gefilterten Treffern stehen. Alle veröffentlichten Pieces weiterhin erreichbar.
- Profilgalerie: acht Bilder je Seite, bei geänderter Medienliste (u. a. Upload,
  Löschung/Filter/Kontokontext) Reset; Viewer-/Lösch-/Uploadpfade unverändert.
- Bestellübersicht: sechs Bestellungen je Seite, Wechsel der ID-Liste setzt Seite
  zurück; Laden/Fehler/Leerzustand/Postcheckout-Hinweis bleiben sichtbar. Keine
  Änderungen an Zahlungen oder Berechtigungen.
- Gemeinsame SkydownPageControls für diese Seiten und Musik/Video wiederverwendet.
  Anzeigegrenzen sind keine serverseitige Datenpaginierung/Firestore-Kostengarantie.

Quellstand nur iOS; keine Cloud-/Katalog-/Verkaufsflagänderung, keine Installation.
Buildnachweis /tmp/skyos-bounded-shop-profile-orders-final-20261016.log;
Shopguard und diff --check bestanden, keine Funktionstests. Hell/Dunkel, große
Schrift, Suche, Filter, Seitenwechsel und Rückkehr aus Details manuell offen.
Shop bleibt geschlossen; diese UI-Arbeit ist keine Freigabe zur Annahme von Käufen.

### Zweites lokales Paket: Home/Musik

Musik begrenzt Suchergebnisse und die horizontale Künstlerauswahl auf sechs Einträge
pro Seite. Explizite Seitenauswahl mit gemeinsamer SkydownPageControls-Komponente
für Musik und Video; keine automatische Verlängerung beim Scrollen. Suche und
Katalogänderungen setzen die Künstlerseite zurück, kleinere Kataloge werden geklemmt.
Diese Anzeige-Paginierung ist keine serverseitige Abfragebegrenzung oder Einsparzusage.
Ausgewählter Künstler/Player bleiben erhalten, auch wenn eine andere Seite angezeigt wird.

HomeServicesOverview startet ohne automatisch geöffnetes Video-Kapitel; bestehendes
gegenseitiges Auf-/Zuklappen und Zielaktionen bleiben erhalten. Keine relevanten
Fehler-/Offline-/Wiederherstellungsaktionen verborgen. Deutsche/englische Labels für
generische Seitensteuerung ergänzt. Alle weiteren Home-Module bleiben wie bisher;
keine komplette Home-Neugestaltung behauptet.

Verifikation: finaler iOS-Debugbuild ohne Signierung erfolgreich
(/tmp/skyos-bounded-home-music-final-20261016.log); statischer Shopguard und
diff --check bestanden. Keine Funktionstests, Installation oder Cloudänderung.

1. Home: priorisierte Kernauswahl, optionale Services/Produktivitätsdetails bewusst
   öffnen; keine doppelte Mediennavigation oder mehrere gleichgewichtige Feeds.
2. Musik: klarer Höreinstieg, kuratierte Auswahl; lange Kataloge über Suche/Filter
   und begrenzte Seiten, ohne zusätzliche horizontale Karussells zu stapeln.
3. Shop: Kollektion -> Piece -> Variante -> Warenkorb; Adminbereiche von Kundenansicht
   trennen, Kostenrechner nicht ständig im Haupteditor zeigen (erstes Paket oben).
4. Video: auch übrige Projekt-/Reel-/Ausrüstungs-/Kooperationsansichten prüfen;
   die begrenzte Clipauswahl ist nicht gleichbedeutend mit kompletter Videomigration.
5. Profil/Einstellungen: Aufgaben gruppieren, keine riesige Einstellungsseite;
   kritische Aktionen und Suche erhalten. Unabhängige Zustände/Fehler/Offline prüfen.
6. KI und Nutzerchat: Verlauf bei Bedarf laden, sichtbaren Abschluss respektieren,
   Composer und Rückkehr zur letzten Position erhalten; keine Scrollsperre.

Für jeden Screen Hell/Dunkel, große Schrift, Tastatur, ungespeicherte Änderungen,
leere/Fehler-/Offlinezustände und Rücknavigation manuell abnehmen. Kein „alle Screens
fertig“ aus den zwei hier geänderten Oberflächen ableiten. Android noch nicht migriert.
