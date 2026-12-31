# Godai · Nur auf diesem Gerät

[Chi: Ka und Kū als Lehrer, LoRA und NF4](academy/godai-chi-teachers.md) · Messung an zwei Ausgaben, keine Modellumstellung.

[Chi: Adaptierung und Destillation](academy/godai-chi-adaptation.md) · Hostexperiment ohne Änderung der App-Modelle.

[Optionaler Gegencheck](academy/godai-reflection.md) · Zwei getrennte lokale Antworten auf eine Ja/Nein-Frage vergleichen.

[Argumente, Ursachen und Entscheidungen](academy/godai-argument.md) · Grenzen des lokalen Prüfpfads und Modellvergleich.

[Selbstkontrolle im Gespräch](academy/godai-phase04-transfer.md): Beziehungsketten, Rückfragen in zehn Sprachen und Grenzen der lokalen Modellantworten.

**Lokaler Entwicklungsstand, nicht veröffentlicht.** Diese Entscheidung ersetzt die geplante
Free/Pro-Cloud-Routingstrategie für den neuen Godai-Einstieg. Sie ändert keine ältere
Installation, keine Serverfreigabe, keine historischen Daten und kein laufendes Abo.

Der lokale Einstieg in SKYDOWN und die [eigenständigen Godai-Apps](../godai/README.md)
verwenden dieselben Basisquellen je Plattform. Die Einzel-Apps benötigen kein SKYDOWN-Konto.

## SKYDOWN · lokaler SDK-Pilot (30.12.2026)

Nur im Entwicklungsstand der Haupt-App, zusätzlich zum unveränderten Guide:

- `#fact Wie heißt der rote Planet?` fordert einen lokalen Beleg an. Erwartet:
  Mars, `sdk/solar-system` und Revision. Nur Ergebnisse mit Referenz, Text,
  Quelle und Revision anzeigen. Kein Treffer bedeutet nicht „falsch“.
- `#rule Was ist 21 mal 4? Nur die Zahl.` verwendet Vergleich, Kategorien,
  Mengenrechnung oder direkte Anweisungen. Erwartet: 84. Keine Feldextraktion,
  Unternehmensdaten oder Filmabnahme. Fehlende Angaben und Widersprüche sind
  abschließende Hinweise, keine Einladung zur Modellantwort.
- Befehl als erstes Wort, danach Leerzeichen und Frage. 2.048 UTF-8-Bytes
  einschließlich Befehl. Zehn UI-Sprachen; Erkennung auf ausgewählte deutsche
  und englische Muster begrenzt. Die [Quellen](../godai/sdk/KNOWLEDGE.md) sind
  lokale Tabellen, kein aktueller oder unabhängig geprüfter Weltwissensbestand.

Bei expliziten Anfragen übergeben die Hostadapter `GodaiSDKAdapter.swift` und
`GodaiSDKAdapter.kt` nur den Fragetext ohne Befehl. Auch bei Fehlschlag kein Übergang zu einem Modell.
SDK-Aufrufe sind synchron abseits des UI-Threads; Stop verwirft die Antwort,
unterbricht aber nicht garantiert die laufende native Berechnung. Die Sitzung
bleibt flüchtig. Auf iOS prüft GodaiLocalView die Frage-ID, auf Android verwirft
GodaiHostResponder ungültige Turns. Normale Eingaben laufen weiter über den
gemeinsamen Guide und ggf. Apple-Systemmodell bzw. Android-ONNX.

### V21 im SKYDOWN-Chat

Auf iOS und Android ist [V21](../godai/sdk/research/routing/v21-checks/README.md)
als lokale Kontextauswahl für freie Folgefragen aktiv, nicht als neues Sprachmodell.
Die beiden Hosts übergeben dafür GodaiV21Context an den gemeinsamen Antwortpfad.
Die Einzel-Apps verwenden weiterhin den Standard ohne diesen Adapter.

Nach der bisherigen Gedächtnis- und E5-Auswahl muss der letzte Verlauf (höchstens
fünf Paare) unverändert am Ende des gefilterten Kontexts stehen. Sonst bleibt
die Auswahl unangetastet. Für kurze Fragen mit Fragezeichen (bis 384 UTF-8-Bytes,
kein Befehl oder Doppelpunkt) rekonstruiert der Adapter eine Bezugskette aus
Nutzerfragen und Platzhaltern statt Antworttexten. Bei bestätigtem Bezug bleiben
bis zu vier passende Paare. Bei LIMIT oder MISMATCH für die aktuelle Frage geht
kein Verlauf ans Gerätemodell. Ohne Zuordnung bleibt der bisherige Kontext.
Kein dauerhafter Index, keine Übermittlung. Rückbau: optionale Übergabe in
GodaiLocalView und GodaiLocalScreen entfernen.

Der Forschungswert 44/128 gegenüber 38/128 vollständigen Dialogen stammt aus
dem bekannten Host-Benchmark, nicht aus diesem App-Pfad. Zwei Fehlverknüpfungen
blieben dort bestehen. Mobile Qualität, Laufzeit und Speicher sind offen.

### Phase 04 · lokale Anfragezuordnung

Die Haupt-App bindet die [Router-Quellen](../godai/sdk/research/routing/README.md)
direkt ein, ohne das RC.1-Archiv zu ersetzen. Nur die automatische Befehlszuordnung
ist standardmäßig aus, unabhängig von V21. Zur Aktivierung für lokale
Debug-Builds: iOS zusätzlich `GODAI_ROUTER` in den Swift Compilation Conditions,
Android `-PgodaiRouter=true`. Zum Rückbau der Automatik die Option weglassen.
Die Einzel-Apps, der Guide und explizite Befehle bleiben unverändert.

Mit Option: belegte Fakten mit Quelle und Revision sowie eindeutige Regeln
beenden die Anfrage ohne generative Antwort. Enthaltung beendet sie ebenfalls.
Nur Standard geht mit dem Originaltext in den bisherigen lokalen Pfad.
Unbekannte Satzmuster können dort landen; für strikte Belege weiterhin `#fact`.
Kein Versprechen kürzerer Modellstarts oder allgemeiner Gesprächserinnerung.

Der Host hält im flüchtigen Dialog entweder eine SDK-Referenzantwort mit
Quelle und Revision oder die letzten zwei berechneten Ganzzahlen (je 1–9
Ziffern). „Quelle?“ zeigt den belegten Treffer erneut. Kurze Länder- und
Elementfragen nutzen nur das Thema, nicht den alten Wert. Multiplikation
und Division können das letzte oder explizit vorletzte Ergebnis verwenden.
Dieser Router-Kontext geht nicht in freie Modellfragen ein. Stop, Dialogbereinigung,
Guide, Befehle und Wechsel zum freien Pfad lösen die Referenz. Bei erkannter,
aber unbelegter Erweiterung keine Modellantwort. Außerhalb dieser engen
Muster bleibt die Zuordnung mehrdeutig.

**30.12.2026 · lokaler Messlauf, macOS ARM64.** Je 200 Durchgänge à zwölf
Eingaben nach elf Vorläufen, neuer Dialog pro Durchgang. Monotone Zeit nur
um `GodaiDialogContext.route`, nach Abschluss der Builds. Swift optimiert
mit RC.1-Quellpaket; Kotlin/JVM mit AAR-Klassen und lokaler macOS-JNI-Brücke.
Router SHA-256-Präfixe Swift 8248b11f7fcb, Kotlin dc7f03584cc8.

| Pfad | erster Aufruf im Prozess | Median warm | p95 warm |
|---|---:|---:|---:|
| Swift | 0,248 ms | 6,67 µs | 18,29 µs |
| Kotlin/JVM | 9,481 ms | 6,79 µs | 31,29 µs |

Messfolge: Frankreich → Spanien → Quelle → Italien → Ravenvale
(Paris, Madrid, erneuter Madrid-Beleg, Rom, Enthaltung); iron → oxygen
(Fe, O); 6 mal 7 → mal 2 → vorletztes Ergebnis mal 3 → divided by 2
(42, 84, 126, 63); „Schreib eine Geschichte.“ → Standard. Keine Inferenz,
kein UI- oder Prozessstart, keine Gerätewerte, kein Vorher-Nachher-Vergleich.

Offene Geräteabnahme je Plattform, mit und ohne Option:

- „Was ist 6 mal 7?“ → „Und mal 2?“: mit Option 42 → 84, ohne Modellantwort.
- „Was ist die Hauptstadt von Frankreich?“ → „Und von Spanien?“: beide
  Antworten mit Beleg. Danach „Und von Ravenvale?“: keine Erfindung.
- „What is 6 times 7?“ → „And divided by 2?“; nach Stop oder Sitzungswechsel
  keine Übernahme des Ergebnisses. Freie Frage nur einmal an den Standardpfad.
- Fehlende Revision, Widerspruch, gesperrtes Werkzeug und verspätete Antwort;
  jeweils kein Modell-Retry. Kalt-/Warmzeiten getrennt messen.

**Einbindung und Rückweg:** [RC.1](../godai/sdk/RELEASE.md) als lokales Swift-Paket
`godai/sdk` (GodaiSDK) und ausschließlich als AAR auf Android. Das Archiv unter
`godai/sdk/dist/1.0.0-RC.1/GodaiSDK-1.0.0-RC.1.aar` ist Git-ignoriert.
Vor einem frischen Build intern bereitstellen und gegen SHA256SUMS prüfen.
Gradle prüft zusätzlich den fest hinterlegten Hash. Kein Download. Bei Versionswechsel
Paketstand, Archiv und Hash zusammen prüfen. Zum Rückbau die SDK-Verzweigung
und Hinweise entfernen, den Android-Standardresponder wieder direkt verwenden,
dann Adapter, SDK-Ressourcen, Paketverweise und zugehörige Prüfungen zurücknehmen.
Keine Änderung am gemeinsamen Kern, keine Datenmigration.

Lokal: Android-Release-Kotlin einschließlich Archivprüfung, iOS-Simulator-Typprüfung
von Adapter und View, separater SDK-Link für Gerät und Simulator, statische Guards.
Kein Ausführen der Linkproben. [Frühere SDK-Messungen](../godai/sdk/research/results-rc1/README.md)
sind keine App-Abnahme. Offen: vollständiger App-Link, reale Geräte, Android nach R8,
Stop/Kontowechsel während einer Anfrage und [Weitergaberechte](../godai/sdk/NOTICES.md).

### Phase 04 · Gesprächsgedächtnis · 30.12.2026

[Lokaler Zustandsabgleich](academy/godai-phase04-memory.md): zehn begrenzte
Felder für bis zu 32 abgeschlossene Runden pro Sitzung, acht vollständige
Paare, kurze Anschlussfragen und Rückfragen bei Widersprüchen. Ergänzend
frei benennbare Beziehungen über bis zu drei Schritte, maximal zwei
relevante Angaben für den lokalen Modellkontext. Begrenzte Satzmuster.
Lokale Wort-Kontext-Vektoren ergänzen die direkte Attributsuche bei
Umformulierungen; [Verfahren und offene Nachprobe](academy/godai-phase04-memory.md).
Nachtrag: [E5 und native Optimierung](academy/godai-phase04-e5.md).
Separat: [E5-Quantisierung und Ressourcenvergleich](academy/godai-phase04-e5-mobile.md), nur Labor.
Der [native E5-Kern](academy/godai-phase04-e5-native.md) ist für [optionale lokale Kontextsortierung](academy/godai-phase04-e5-memory.md) angebunden. Ohne lokales Modellpaket bleibt die bisherige Auswahl aktiv. Die Messwerte stammen vom Mac.
Die [lokale Belegprüfung](academy/godai-phase04-self-check.md) läuft bei unterstützten Fragen unabhängig von E5 und der gewählten Leistungsstufe.
Die frühere Nachprobe erreicht jetzt 12/12, neue Transferprobe 15/18.

### Phase 04 · Qwen3.5-Optimierung · 30.12.2026

[Sampling und Gesprächsverlauf](academy/godai-phase04-chi-tuning.md):
kompaktere Eingaben, weiterhin unzuverlässige Korrekturen. Nur Hostversuch.

### Phase 04 · Hybridmodelle · 30.12.2026

[Qwen3.5 und LFM2 gegen Chi](academy/godai-phase04-hybrids.md):
90 neue lokale Hostantworten. Qwen3.5 ist Prüfkandidat, nicht Teil der App.

### Phase 04 · Modellvergleich · 30.12.2026

[Fünf lokale Routen im Vergleich](academy/godai-phase04-models.md):
Chi bleibt vorerst unverändert. Qwen3.5 und LFM2 nur statisch geprüft.

### Phase 04 · Chi-Inferenz · 30.12.2026

[Originaler Android-Graph auf macOS](academy/godai-phase04-inference.md):
108 synthetische Antworten inklusive GGUF-Vergleich. Verlauf ohne erneute
Gesamtkodierung in beiden Android-Apps. JNI-Geräteprüfung bleibt offen.

### Phase 04 · Freie Generierung · 30.12.2026

[Hostvergleich und Rohantworten](academy/godai-phase04-generation.md):
gemeinsame kompakte Vorgabe für Apple und Android ONNX. Android-Laufzeit noch offen.

### Phase 04 · Satzbau und Tonfall · 30.12.2026

[Mengenangaben, höfliches Überarbeiten und deutsche Produktionssätze](academy/godai-phase04-satzbau.md): Modellmessung und ergänzende lokale Sprachregeln getrennt ausgewertet.

### Phase 04 · Antwortprüfung · 30.12.2026

[Plausibilitätsprüfung und Rückfragen](academy/godai-phase04-review.md): maximal eine lokale Wiederholung expliziter DE/EN-Übersetzungen, keine Speicherung verworfener Kandidaten im Gespräch.

### Phase 04 · Themenwechsel und Kontrollrechnungen · 30.12.2026

[Verfahren und lokale Ergebnisse](academy/godai-phase04-themenwechsel.md). Seltene Begriffe und kurze Projektcodes im Acht-Paare-Fenster, isolierte eigenständige Übersetzung und begrenzte Gleichungsprüfung. Keine allgemeine Verifikation freier Antworten.

### Phase 04 · Sprachverständnis · 30.12.2026

[Verdeckter Vergleich und Regression](academy/godai-phase04-blindvergleich.md): Auswahl früherer Nutzeraussagen bei langen Eingaben, 47 Fachpaare DE/EN. Keine Erweiterung des Acht-Paare-Fensters und keine Persistenz.

[DE/EN-Glossar, mehrstufige Listen und lokale Antwortmessungen](academy/godai-phase04-sprache.md). Direkte Regeltreffer und Modellantworten getrennt bewerten.

### Phase 04 · Schlussfolgerungen und Quellen · 30.12.2026

[Messbericht mit Originalantworten und Grenzen](academy/godai-phase04-antwortqualitaet.md).
Beide Hosts bearbeiten eng definierte Wort-, Zahlen- und Bestandsaufgaben direkt.
Erkannte Korrekturen verdrängen ältere Angaben mit demselben Satzgegenstand.
Bei ausgewählten persönlichen Rückfragen zählen nur explizite Angaben aus
Nutzereingaben der aktiven Sitzung, niemals die frühere Modellantwort als Beleg.

Im SKYDOWN-Host steht der Vergleich über `#rule` auch ohne Router-Automatik
zur Verfügung. Ohne Befehl nur mit der Debug-Option. Beispiel:

> #rule Mia ist älter als Ben. Lea ist jünger als Ben. Ist Mia älter als Lea?

Erwartung: Ja. Es handelt sich um eine Folgerung **aus den eingegebenen
Annahmen**, nicht um verifiziertes Wissen über die genannten Personen.
Die Adapter übersetzen vollständige Aussagesätze und eine Schlussfrage
in eine strikte Ordnung mit temporären Kennungen. Nur das lokale
SDK-Vergleichswerkzeug entscheidet. Bis zu 16 Aussagen und 32 verschiedene
Kennungen (ASCII-Buchstabe, dann Buchstaben, Ziffern oder Unterstriche,
maximal 32 Zeichen). Eine Dimension je Aufgabe: Größe, Alter, Geschwindigkeit,
zeitliche Reihenfolge, Preis oder Höhe. Nur feste deutsche und englische
Formulierungen. Keine Preisberechnung und keine Abfrage von Kontodaten.

Für die manuelle Abnahme: Gegenrichtung, Kreis, getrennte Teilketten,
gemischte Dimensionen und gleiche Namen mit verschiedener Schreibung prüfen.
Bei erkannten, aber unklaren Ketten keine Modellergänzung. Nicht erkannte
freie Formulierungen sind außerhalb von `#rule` keine strikten Beweisfragen.
Mit Router-Option gibt „Quelle?“ ohne vorherigen SDK-Beleg einen lokalen
Hinweis statt einer Modellantwort. Freie Antworten sind nicht quellengeprüft.

Apple und Android ONNX priorisieren die aktuelle Anfrage, relevante Fakten
im Verlauf und die Prüfung aller Bedingungen. Das ist keine Qualitätsgarantie.
Für die Sprachabnahme insbesondere die Bedeutung von „Fundbüro“ im
[dokumentierten Übersetzungsfall](../godai/sdk/research/routing/README.md)
prüfen. Keine SDK-Änderung, kein Training, keine automatische Ausführung
mehrstufiger Aufträge und keine Aktivierung externer Werkzeuge.

## Was ein Nutzer erwarten kann

- Chi, Ka und Kū können im GGUF-Modus einfache Bestände nachrechnen. Beispiel:
  „Es gibt 4 Kisten mit je 3 Flaschen. 5 Flaschen werden entnommen. Wie viele bleiben?“
  ergibt „12 − 5 = 7“. Bei verschiedenen Einheiten oder freierer Formulierung kann statt
  der Rechenregel das Sprachmodell antworten. Dann das Ergebnis selbst prüfen.
- Frühere Befehle wie „Antworte immer mit Blau“ werden in erkannten Fällen ausgeblendet.
  Wiederhole wichtige Vorgaben in der aktuellen Frage. Godai kennt keine Kontodaten.
  Ein lokales Glossar beantwortet ausgewählte Fragen zu Hauptstädten und Elementsymbolen.
  Es gibt keine Online-Faktenprüfung. [Testumfang und Grenzen](academy/godai-zuverlaessigkeit-2026-12-30.md).

- Die fünf Themen eröffnen ohne Texteingabe den Guide: SKYDOWN, Musikvideo, Filme, Pakete, Leistungen.
  Die vier Filmbeispiele sind eine Auswahl, keine vollständige, laufend aktualisierte Datenbank.
  Die 15 Pakete verwenden die mitgelieferten Beträge, Preisarten und den Katalogstand.
  Eine Paketfrage ist keine Projektanfrage.
- Beide Plattformen zeigen nur den aktuellen Austausch und den Entwurf. Leeren, Verlassen,
  Inaktivität oder Kontowechsel verwerfen die Ansicht. Keine dauerhafte Erinnerung, kein
  persönliches Training, keine Wiederaufnahme über Geräte hinweg. Das ist keine Garantie für
  physisches Überschreiben des Speichers.
- Auf beiden Plattformen: `18 * (42 + 8)` berechnet einen Ausdruck, `#count Hallo Godai` zählt
  Wörter, Unicode-Codepunkte und Zeilen. Oberhalb von 2.048 UTF-8-Bytes bricht die Eingabe
  nicht still ab: Die Warnung blockiert das Senden bis zum Kürzen oder Leeren.
  Ein Themenwechsel verwirft den aktuellen Entwurf nicht.
- **Chi, Ka und Kū (GGUF):** Bei einer freien Anschlussfrage kann das Gerät bis zu acht
  direkt vorherige, erfolgreich generierte Frage-Antwort-Runden derselben Ansicht nutzen.
  Keine Übernahme aus Guide, Rechner, Entwürfen oder abgebrochenen Antworten.
  Je Teil maximal 2.048 UTF-8-Bytes, zusammen höchstens 384 Tokens inklusive Rollen.
  Aktuelle Anfrage und Systemtext haben Vorrang im Eingabebudget von 768 Tokens.
  Passt eine Runde nicht, entfällt sie zusammen mit allen älteren Runden.
  Für einen unabhängigen Themenwechsel zuerst leeren. Keine dauerhafte Speicherung.
  [Prüfprotokoll](academy/godai-dialog-47-2026-12-30.md).
- **Schlussfolgerungen:** „Alle Eulen sind Vögel. Alle Vögel sind Tiere. Sind alle Eulen Tiere?“
  ergibt „ja“. Aus denselben Angaben folgt nicht, dass alle Tiere Eulen sind. Für diese
  Umkehrung meldet die Regel „unbekannt“. Sie behandelt einfache deutsche und englische
  Sätze mit einzelnen Begriffen, keine beliebigen Texte. Ein Gegenbeispiel („Nicht alle …“)
  ist etwas anderes als ein fehlender Beleg.
- **Strikte Vergleiche (GGUF):** `A > B, B > C. A > C?` ergibt `yes`. Zulässig sind
  Namen wie `A`, `team_1`, die Zeichen `<` und `>`, Komma oder Semikolon zwischen
  Vorgaben, Punkt vor der Frage und ein abschließendes Fragezeichen. Weitere
  Ausgaben: `no` (widerlegt), `unknown` (nicht ableitbar), `contradiction`
  (widersprüchliche Vorgaben). Kein Beweisverfahren für frei formulierte Fragen.
- **Freie Gespräche · 30.12.2026:** Auch ohne GGUF halten beide Hosts maximal acht
  vollständig beantwortete Runden im Arbeitsspeicher der aktiven Ansicht. Pro Seite
  maximal 2.048 UTF-8-Bytes. Bei fehlendem Platz werden die ältesten Paare zuerst
  weggelassen; passt selbst das letzte nicht, steht die aktuelle Frage allein.
  Keine Übernahme von Teilantworten. Bei einem Generierungsfehler bleiben nur die
  vorher abgeschlossenen Runden für einen neuen Versuch. Stop, Leeren, Guide,
  Werkzeugantwort und Sitzungswechsel beenden die Kette. Kein Langzeitgedächtnis.
- iOS ohne GGUF: Zuerst lokale Werkzeuge und Guide. Bei anderen Fragen nur bei Verfügbarkeit des
  [lokalen SystemLanguageModel](https://developer.apple.com/documentation/foundationmodels/systemlanguagemodel)
  ab iOS 26 eine neue Ausführung mit getrennten Prompt-/Antwortrollen, ohne Tools.
  Höchstens 1.536 Bytes Kontext einschließlich rechnerisch 32 Bytes Reserve je Paar;
  mit aktueller Frage höchstens 2.816 Bytes, ohne Systemtext. Kein exaktes Tokenmaß.
  SKYDOWN kann bei Eingabe nur den festen Systemtext vorwärmen, nie den Entwurf.
  Bei Fehler oder fehlendem Modell eine lokale Meldung, kein anderer Anbieter.
- Android ohne GGUF: Beide lokalen Release-Ziele und vorbereitete Debug-Varianten enthalten
  [Qwen3-0.6B CPU INT4](../godai/android/MODEL.md). Der Guide und die Textwerkzeuge haben Vorrang.
  Das Modell kommt mit der App, nicht auf Abruf. Beim ersten Einsatz wird es im privaten
  App-Speicher geprüft und entpackt. Auf nicht unterstützten Geräten bleibt der lokale Guide.
  Fehlen die Quelldateien, kann kein Release gebaut werden. Keine Änderung an Store-Versionen.
  Qwen: 384 Kontexttokens innerhalb von 768 Eingabetokens. Rollentrenner werden
  in beiden Textseiten entschärft. Die CPU-Laufzeit kann ohne Gesprächsdaten
  vorab starten; Dateiprüfung und Modellinitialisierung bleiben pro Anfrage.
  Zwischenstände ersetzen einander, damit langsames Zeichnen den Decoder nicht blockiert.
- Abnahme offen: Zeit vom Senden bis zum ersten sichtbaren Wort und bis zur
  vollständigen Antwort kalt/warm messen. Vorherigen Text korrigieren lassen,
  nach Fehler wiederholen, nach Stop und Kontowechsel auf Kontextverlust prüfen.
  Die obigen Router-Zeiten sind **keine** Messung dieser Modellpfade.
- Freie Antworten erscheinen schrittweise und können gestoppt werden. Bei Abbruch oder
  Modellfehler kehrt eine selbst eingegebene Frage ins freie Eingabefeld zurück.
  Verlassen und Leeren verwerfen auch diesen Entwurf. Keine Nachsendung.
- Die zehn Sprachen betreffen Bedienelemente, Status und vorhandene Pakettexte. Redaktionelle
  Filmcredits, Markenwissen und der FAQ-Grundkatalog sind derzeit deutsch.
- Keine Cloud-Verläufe, Bilderstellung, Mikrofonübertragung, externe Tastatur-App, Dokumentanhänge,
  Agentenaktionen oder bezahlte Modellaufrufe im neuen Einstieg. Abos lassen sich separat in
  Einstellungen verwalten. Es wird kein neues Abo benötigt oder automatisch beendet.

## Grenze zwischen Godai und SKYDOWN

| Schicht | Aufgabe |
| --- | --- |
| `GodaiLocalEngine.swift` und `GodaiLocalEngine.kt` | Entwurfsgrenze, lokale Rechen- und Textwerkzeuge, Weitergabe an Guide und ggf. iOS-Gerätemodell. Keine Kontodaten. |
| `Skydown App/GodaiCore/GodaiGuideIndex.swift`, `shared/src/commonMain/kotlin/godai/core/GuideIndex.kt` | Reine lokale Zuordnung von Suchbegriffen und Themen zu freigegebenen Antworten. |
| `shared/contracts/godai-public-works.json` | Geprüfte öffentliche Titel, Credits, Kurztexte, Synonyme. Die identischen App-Kopien liegen in iOS `Resources` bzw. Android `assets`. Keine Konten, Cloud-Dokumente, Kontakte, privaten Kundendaten oder Auftragskalkulationen als Quelle verwenden. |
| `GodaiPublicGuide.swift` und `GodaiPublicGuide.kt` | Hostadapter für die lokalen Ressourcen und die vorhandenen Paketmodelle. Bei Versionskonflikt keine falschen Preispaare anzeigen. |
| `GodaiDeviceModel.swift` und `godai/core/android/qwen` | Ausschließlich das lokale Modell, ohne Web-, Server- oder Werkzeugzugriff. Android trennt die Modellablage ohne Backup von der flüchtigen Eingabe. |
| `GodaiLocalView` / `GodaiLocalScreen` | Native, flüchtige Oberfläche. Sitzungsidentität dient der Trennung, nicht der Anfrage. Keine Datenübernahme aus dem allgemeinen Chat. |

Die ebenfalls herausgelösten Workspace-Modelle und Transportformate sind Kompatibilitätscode.
Der frühere Chat, Cloud-Speicher, die Agent-Warteschlange und die
[LiteLLM-Konfiguration](godai-production.md) sind **kein Ersatzweg**. Der Cloud-Code bleibt
im Repository und ist keine Grundlage für ein Datenschutzversprechen der neuen Einzel-App.
Keine alten Nutzerinhalte in Guide, Forschung, Akademie oder Training übernehmen.

## Abnahme vor einer Veröffentlichung

`node scripts/check_godai_local.mjs` prüft Quellgrenzen, Einstieg, Kopien und Sprachschlüssel.
`node scripts/check_godai_standalone.mjs` kontrolliert die Trennung der beiden neuen Apps.
Die [Artefaktprüfung](../godai/README.md#lokal-bauen-und-prüfen) inspiziert die tatsächlichen
Debug-Builds. Für beide Release-Bundles zusätzlich [Modellpaket prüfen](../godai/android/MODEL.md).
Diese Prüfungen und `./scripts/ci_local_gate.sh --static-only` ersetzen keine
Laufzeitprüfung. Mit ausschließlich synthetischen Testtexten kontrollieren:

1. Frischer Start, Gast und Konto; App-Tour, Tab, Rückkehr und A → B → A. Kein alter Text sichtbar.
2. Flugmodus und normales Netz: Film, Musikvideo, konkretes Paket, Preis auf Anfrage,
   freie Frage, Modell aus/gesperrt. Gleicher lokaler Pfad, kein Wechsel zum Server.
3. Eindeutigen Testmarker in Frage, Antwort und Entwurf auf Netzwerkverkehr, Telemetrie,
   Protokolle, lokalen Speicher und Backups prüfen. Im Hintergrund abbrechen, neu starten,
   Netz wieder einschalten. Keine Nachsendung. Aufnahme, App-Umschalter, unterstützende
   Bedienung und Hardwaretastatur getrennt prüfen.
4. Upgrade mit **bereits vor dem Update** laufenden Aufträgen prüfen. Firestore kann alte
   ausstehende Schreibvorgänge nachholen, auch wenn der neue Guide keinen Chatclient startet.
   Nicht pauschal den Datenbankcache leeren: ungesendete Daten anderer Funktionen wären betroffen.
5. Bestehende Abos, Wiederherstellung und Support separat prüfen. Kommunikation für Bestandskunden,
   Behandlung alter Cloud-Daten und Anbieterwege vor einem Rollout einzeln freigeben.
6. Kern in allen vier Einstiegen: `18 * (42 + 8)` → 900, `1/0` → lokale Fehlermeldung,
   `#count Hallo Godai` → 2 Wörter, 11 Zeichen, 1 Zeile. Grenze mit Mehrbytezeichen
   überschreiten, Thema öffnen, Sendeaktion und Eingabetaste prüfen, kürzen und erneut senden.
7. Mit der lokalen Tastatur Großbuchstaben, polnische und türkische Sonderzeichen sowie bei
   japanischer Gerätesprache Hiragana und Zeilenwechsel eingeben. Keine Systemtastatur oder
   Zwischenablage öffnen. Themen müssen auch nach einer Antwort erreichbar bleiben.
8. Ohne Netz eine neutrale Frage stellen, z. B. „Schreibe eine kurze Einladung zum Filmabend“.
   Modellstart, ersten Text, letzte Ausgabe und Speicherverbrauch messen. Während des Ladens
   sowie während der Ausgabe stoppen, danach neue Frage stellen. Bei Modellfehler, wenig
   Speicher oder fehlender Unterstützung bleibt der Guide erreichbar. Keine Live-Konten verwenden.

SKYDOWN verwendet außerhalb von Godai weiterhin Netzwerkdienste, unter anderem für Anmeldung,
Nutzerchat, Support, Zahlungsabgleich und Bestellungen. Kein pauschales „Die App sendet nichts“.
