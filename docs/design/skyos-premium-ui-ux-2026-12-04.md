# SkyOS: appweiter UI-/UX-Qualitätsplan

Stand: 04.12.2026. Grundlage: Owner-Auftrag „Premium Master … UI und UX“, die neuere
Übergabe zu `main @ 4172ae58` und die bestehende SKYDOWN-Marke. Dieser Plan ergänzt den
[Experience-Masterplan](skydown-experience-masterplan-2026-11-05.md); er ist keine
Behauptung, dass alle Screens bereits gestaltet oder nativ abgenommen sind.

## Verifizierter Ausgangspunkt

- `main` und der lokale Remote-Tracking-Ref `origin/main`: `4172ae58`. Bei Übernahme
  keine Änderungen an versionierten Dateien. Der Remote-Server wurde nicht neu abgefragt.
- Die Commits `43096c25`, `0fa7ed88`, `4172ae58` enthalten bereits erhebliche
  Vereinfachungen der Flächen, KI-Verlauf und Interaktionsfeedback. Darauf aufbauen.
- Neue Baseline-Aufnahmen der bereits laufenden Apps: iOS-Direktchat und Android-KI
  als Gast, unter `tmp/premium-ui-20261204/`. Sie belegen diese Ansichten der vorhandenen
  Installation; ihre Build-Identität ist nicht bis zu einem Commit nachgewiesen.
- Kein Android-Gerät vorhanden. Owner-Entscheidung 04.12.2026: Die Android-Abnahme erfolgt im
  Emulator, Prüfungen auf echter Hardware entfallen. Simulator-/Emulatorbilder und frühere
  Instruments-Messungen ersetzen keine Abnahme des neuen Builds auf echter Hardware.

## Aktuelle Recherche und ihre Grenzen

Primärquellen am 04.12.2026 geöffnet. Auszeichnungen helfen bei der Referenzauswahl;
sie beweisen weder jede Einzelentscheidung einer App noch eine allgemeingültige Rangfolge.
Kein angemeldeter Durchlauf der genannten Drittanbieter-Apps wurde hier ausgeführt.

| Quelle / belegter Stand | Relevanz für SkyOS | Konkrete Ableitung für unsere Gestaltung |
| --- | --- | --- |
| [Apple: Finalisten, 18.11.2026](https://www.apple.com/newsroom/2026/11/meet-the-2026-app-store-award-finalists/) und [Gewinner, 03.12.2026](https://www.apple.com/uk/newsroom/2026/12/apple-reveals-the-winners-of-the-2026-app-store-awards/) | (Not Boring) Camera, Things 3 und Letterboxd als unterschiedliche Referenzen für Markencharakter, Arbeitsfluss und Medien | Eigenständige Identität im Einstieg; Präzision und Ruhe bei häufigen Aufgaben; Werke erhalten Vorrang vor dekorativen Bedienelementen. Das ist unsere Ableitung, kein kopiertes Layout. |
| [Google Play Best of 2026, 17.11.2026](https://blog.google/products-and-platforms/platforms/google-play/best-of-play-awards-2026/) | Notability: Produktivität; Qobuz: Medien; BandLab: große Bildschirme | Eingabe, Entwurf und Ergebnis als zusammenhängenden Ablauf behandeln; Medienkontext erhalten; Tablet-Breite bewusst nutzen. Die Auswahl ist bereichsbezogen. |
| [Linear: Design-Überarbeitung, 12.03.2026](https://linear.app/now/behind-the-latest-design-refresh) | Ältere ergänzende Primärquelle: konsistente Aktionspositionen, weniger visuelles Gewicht in Navigation und Rahmen | Kopfzeilen vereinheitlichen; pro Aufgabe eine klare Hauptaktion; ruhige flache Listen mit nachvollziehbarer Gruppierung. Nicht als November-Neuveröffentlichung ausgeben. |
| [Apple HIG: Materialien](https://developer.apple.com/design/human-interface-guidelines/materials) | Aktuell abgerufene Leitlinie; Liquid Glass gehört hauptsächlich zur funktionalen Navigations-/Steuerungsebene | Glas gezielt über Inhalt; Leseflächen bleiben ruhig; über Fotos verlässliche Lesbarkeit. Bestehende iOS-18.5-Fallbacks erhalten. |
| [Compose Material 3: 1.5.0, 18.11.2026](https://developer.android.com/jetpack/androidx/releases/compose-material3#1.5.0) | Stabile Version ist verfügbar; die bisherige Angabe „nur RC“ ist veraltet | Bestehende Expressive-Integration auf 1.5.0 anheben. Experimentelle 1.6-APIs gehören nicht automatisch in den Produktstand. |
| [Apple HIG: Barrierefreiheit](https://developer.apple.com/design/human-interface-guidelines/accessibility) und [Compose: zugängliche Standard-APIs](https://developer.android.com/develop/ui/compose/accessibility/api-defaults) | Große Schrift, verständliche Semantik, ausreichende Kontraste und Android-Tippziele ab 48 dp | Jede Szene mit skalierter Schrift, Screenreader und nativen Bedienwegen abnehmen; sichtbarer Symbolumfang und erreichbare Tippfläche getrennt behandeln. |

## Markenrichtung: SKYDOWN als filmisches Creator-System

Die vorhandene Richtung „Urban Cinema, Clear Control“ bleibt die Grundlage. Originale
Arbeiten, Porträts und Produktfotos tragen die Identität. Bodoni, die bestehenden
Markenschriften und Wortmarken bleiben erhalten; ein Schriftwechsel oder neues Logo
ist nicht aus dem Auftrag abzuleiten. Das gemeldete Bodoni-Kerning bleibt eine gezielt
zu untersuchende Qualitätslücke.

Drei zusammengehörige Darstellungsebenen:

1. **Entdecken:** Ankunft, Home, Musik, Video und Kollektion bekommen eine klare
   Bildführung, expressive Titel und genau einen vorrangigen Einstieg je Szene.
2. **Arbeiten:** Chat, KI, Formulare, Produktivität und Verwaltung priorisieren
   Lesefluss, feste Aktionspositionen und geringe visuelle Ablenkung. Die Marke zeigt
   sich in Typografie, Farbe, Abständen und Rückmeldung.
3. **Navigieren:** Zurückweg, Konto, kontextbezogene Optionen und Mediensteuerung
   bilden eine wiedererkennbare Bedienebene. iOS nutzt passende native Materialien,
   Android das vorhandene Expressive-System. Inhalte und Ergebnisse bleiben gleich.

Bewegung reagiert auf Berührung, Auswahl, Navigation oder tatsächliche Arbeit. Ein
wichtiger Text oder Button wartet nicht auf eine Inszenierung. Häufige Aktionen dürfen
keine zusätzliche Mindestwartezeit bekommen. Reduzierte Bewegung behält Information
und Bedienung bei. Das entfernte Intro und der Kreis-Reveal kommen nicht zurück.

## Fachliche Anforderungen in jedem Bereich

Jede Zeile umfasst die Hauptansicht sowie ihre Sheets, Dialoge, Detailansichten und
Fehlerzustände. „Offen“ bedeutet fehlende Umsetzung oder noch fehlenden Nachweis;
eine ähnliche Quelldatei ist kein Beleg für identische UX.

| Bereich / Nutzerziel | UI-Ziel | UX- und Inhaltsprüfung | Nächster konkreter Nachweis |
| --- | --- | --- | --- |
| Ankunft / erster Einstieg | Marke, Motiv und sofort erreichbarer Eintritt; sekundäre Direktziele klar gewichtet | Keine künstliche Wartephase; Abbruch und Wiederkehr; Gast/Konto; kein Intro | Tonblende und dunkle Phase auf Android messen; neuer Release-Build auf iPhone; echte Android-Sichtung offen |
| Home / orientieren und fortsetzen | Bild, Titel und Hauptaktion als ein Auftakt; gleichmäßige Zeilen und Abschnittsabstände | Relevante Werke statt beliebiger Platzhalter; richtige Ziele; Inhalt bleibt beim Zurückkehren erhalten | Beide Erscheinungsbilder, lange Titel, große Schrift, erstes Laden und Rückkehr vergleichen |
| Musik / Künstler / Hörprobe | Cover und Person haben Priorität; stabile Steuerung; eindeutige Auswahl | Laden, Bereit, Pause, Wiedergabe, Fehler und externer Anbieter klar unterscheiden; Credits sachlich richtig | Artist-Wechsel, Suche ohne Treffer, fehlende Hörprobe und Rückweg je Plattform |
| Video / Werk vertiefen | Filmfläche und Kontext, gut erreichbare Steuerung, ein Titel | Quelle, Verfügbarkeit, Ladefehler, Wiederholung, Position und Rückweg erhalten | Vollbild, Drehung, Hintergrund, ungültiges Video und Wiederöffnung |
| Shop / Kollektion entdecken | Produktfoto zuerst; lesbare Titel und Preise; ruhige kuratierte Auswahl | Kategorie- und Produkttexte stammen aus gültigen Katalogdaten; echte Auswahl statt generischer Statusplaketten | Android-Detail und Shop-Start sichten; lange Farbnamen; Bodoni-Kerning untersuchen |
| Piece / Variante wählen | Foto, Preis und Auswahl zusammenhängend; stabile Beschriftung | Verfügbare Variante, Login-Grund, Liefer-/Kaufhinweise am richtigen Ort; keine erfundene Verfügbarkeit | Alle Größen/Farben, nicht verfügbare Variante, große Schrift, Hinzufügen-Rückmeldung |
| Warenkorb / Bestellung | Verständliche Summe und nächste Aktion; leere und gefüllte Zustände unterscheiden | Auswahl während Übergabe geschützt; bestätigt/offen/fehlgeschlagen aus autoritativem Zustand; kein Scheinerfolg | Native Wiederkehr-/Fehleransichten prüfen; echte Zahlungsabnahme bleibt separater Auftrag |
| KI-Chat / Idee bearbeiten | Ein Verlauf, ein Eingabefokus, verständliche Werkzeuge und Startvorschläge | Entwurf erhalten, Streaming/Stopp/Retry korrekt, einzelne/alle Chats nachvollziehbar löschen, Kontingent wahrheitsgemäß | Angemeldetes Android, Tastatur/Sprachen, Löschfehler; neue Toolbar in Telefon-/Tabletbreite |
| Agent / Co-Writer / Automationen | Gleiche grundlegende Chatbedienung; Modi und Material verständlich; keine abgeschnittenen Knöpfe | Agent-Verlauf kann noch nicht wie der Bot einzeln/gesamt gelöscht werden; Co-Writer-Texte und Hinweise vollständig lokalisieren | Getrenntes Arbeitspaket für Agent-Verlauf einschließlich ausstehender Jobs und Kontowechsel; kein pauschales Löschen unter Designauftrag |
| Direktchat / kommunizieren | Lesen und Schreiben im Vordergrund; verlässlicher Eingabefokus | Gesendet/serverbestätigt nicht als gelesen ausgeben; Entwurf, Suche und Kopieren stabil; Fehlertext erklärt den richtigen Zustand | Angemeldetes Android; Blasenfarbe wartet auf Owner; Inbox-Vorschau braucht gesonderte Serverentscheidung |
| Aufgaben / Notizen / Erinnerungen | Flache Listen; verständlicher Fokus und Rückmeldung an der bearbeiteten Zeile | Erstellen, Speichern, Fehler, Wiederholen, Löschen, Zeitzone und Berechtigung fachlich unterscheiden | Speichern unter Latenz, Fehler und Kontowechsel; große Schrift/Tastatur; keine automatischen Testschreibzugriffe |
| Studio / Projektanfrage / Kalkulation | Eigene Arbeiten als Beleg; Leistungen und Auswahl klar; Felder gut lesbar | Leistungsumfang und Preisannahmen benennen; Kostenschätzung nicht als Buchung oder bestätigten Auftrag darstellen | Segmentwechsel, Angebot, Kontaktdaten, fehlende Pflichtfelder, Abbruch und erhaltener Entwurf |
| Profil / Konto / Zugang | Identität vor Kennzahlen; flache Aktionen; eindeutige Formularbeschriftung | Gast/Konto/Rolle unterscheiden, Datenfreigabe auffindbar, Speichern/Upload/Fehler nachvollziehbar | Android-Profil und Einstellungen sichten; Feldplatzhalter präzisieren; Consent-Platzierung separat entscheiden |
| Einstellungen / Hilfe / Support / Rechtliches | Klare Begriffe, ein Titel je Ansicht, wiedererkennbare Zeilen | Einstellungswirkung erklären; Hilfe ohne Konto nutzbar; Erfolg der Anfrage von nachfolgendem Lesefehler trennen; fachliche Texte aus gültigen Quellen | Support-Gast/Konto, Suche, Kontakt, Rückweg und Sprachkonsistenz; Rechtstexte nicht ohne Fachgrundlage neu erfinden |
| Owner / Katalogpflege / Bestellungen / Finanzen | Arbeitsansichten mit lesbarer Dichte, Einheiten, Status und klarer Hauptaktion | Rollen, Entwurf/veröffentlicht, Revision, Währung und unbekannte Kosten ausdrücklich unterscheiden; private Daten bleiben privat | Editor-, Konflikt-, Sperr- und Speicherzustände sichten; Kosten-/Backend-Umbauten bleiben zurückgestellt |

## Gemeinsame Definition für die Abnahme

- **Hierarchie:** Titel benennt die Aufgabe; Hauptaktion ist binnen zwei Sekunden
  erkennbar. Keine zweite gleichlautende Überschrift oder konkurrierenden Primärknöpfe.
- **Typografie:** Interface-Text nutzt lesbare native Rollen. Markenschrift bleibt
  auf geeignete Titel begrenzt. Keine Labels mitten im Wort trennen; bei Platzmangel
  zunächst umordnen, danach verständliche Symbolalternative mit zugänglichem Namen.
- **Layout:** Kleine Breite, Tablet, Tastatur und große Schrift bis mindestens 200 %
  berücksichtigen. Wesentliche Inhalte dürfen weder abgeschnitten noch durch Sheets,
  Navigation oder feststehende Kaufleisten verdeckt sein.
- **Farbe und Material:** Light/Dark, erhöhter Kontrast und reduzierte Transparenz
  prüfen. Normaler Text soll mindestens 4,5:1 erreichen; Farbinformation wird durch
  Text, Symbol oder Form ergänzt. Fotos benötigen eine belastbare Lesefläche.
- **Bedienung:** Native Zurückwege; klarer Fokus; 44-pt-iOS-/48-dp-Android-Tippziele
  als Projektziel. Ausgewählte, gesperrte und beschäftigte Zustände sind verständlich.
- **Zustand:** initial, leer, lädt, teilweise vorhanden, offline, Fehler, Retry,
  bestätigt, gesperrt und kontofremd prüfen, soweit fachlich anwendbar. Fortschritt
  und Erfolg werden nur aus realem Zustand abgeleitet.
- **Sprache:** Alle zehn vorhandenen Sprachen; kurze Handlungsverben, richtige
  Fachbegriffe, Datum/Währung/Einheiten nach Locale. Keine unübersetzten Fehlermeldungen
  oder technischen Implementierungsbegriffe im Kundenfluss.
- **Leistung:** Eintritt, Scrollen, Medienauswahl und Tastaturöffnung getrennt
  messen. Die bekannten iPhone-Werte (93–108 ms Home-Aufbau, rund 14 ms Track-Auswahl)
  sind eine historische Basis, keine Messung dieses Änderungspakets.

## Ausführungsfolge und aktueller Fortschritt

1. **Gemeinsame Bedienebene:** Toolbar-Parität, zugängliche Beschriftung, Sprache,
   passende Mindesttippflächen und aktuelle stabile Material-Basis. Lokaler Code
   umgesetzt; getrennte Belege in der Ausführungscheckliste.
2. **Durchgehende Referenzreise:** Einstieg → Home → Musik/Künstler → Video → zurück.
   Hier Art Direction und Interaktion gemeinsam beurteilen, einschließlich kurzer
   Aufnahme und Zustandswechseln. Keine pauschale Wiederholung bereits erledigter
   Flächenbereinigung.
3. **Handeln und Erstellen:** Shop/Kaufvorbereitung, KI/Agent/Co-Writer, Direktchat
   und Produktivität mit echten, aber ausdrücklich freigegebenen Abnahmefällen.
4. **Verwalten und Wiederherstellen:** Studio, Konto, Einstellungen, Support und
   Owner. Gleiche Qualitätsanforderungen, fachlich angepasste Informationsdichte.
5. **Abnahme:** Vergleichbare native Aufnahmen, Sprachen und Barrierefreiheit;
   danach Leistungs-/Gerätebelege. Kein Prozentwert und keine „Premium fertig“-Markierung
   allein aufgrund grüner Quellchecks oder Builds.

Die Owner-Entscheidungen zu Direktchat-Blasen, serverseitiger Inbox-Vorschau und
Consent-Platzierung bleiben offen. Diktat im Composer-Sheet und Kosten-Audit werden
nicht durch diesen UI-/UX-Auftrag reaktiviert. Keine neuen Provider, bezahlten Dienste,
Cloud-Schreibzugriffe, Installationen oder Deploys sind Bestandteil dieses lokalen Pakets.

## Prüfprotokoll

Statische Checks, Kompilierung, Sichtprüfung bestehender Installationen und Geräteabnahme
werden separat in [der Ausführungscheckliste](../modernization-execution-checklist.md)
fortgeschrieben. Testsuiten bleiben ohne erneute Freigabe aus. Änderungen bleiben auf
`main`, ohne Commit oder Push. Ungetrackte Release-, PDF-, tmp- und Env-Dateien werden
nicht in den versionierten Änderungssatz aufgenommen.
