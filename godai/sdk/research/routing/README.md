# Optionale Anfragezuordnung für RC.1
## Forschungsstand V21 eingefroren am 31.12.2026

Der Git-Tag `godai-embedding-v21` markiert den Stand für Swift und Kotlin.
Die Weiterentwicklung des Routers pausiert. V22 ist zurückgestellt.
Der SKYDOWN-Pilot bleibt bei SDK 1.0.0-RC.1 für `#fact` und `#rule`.
Freie Fragen folgen dem bestehenden lokalen Pfad. V21 ist kein App-Release.

Im [Prüfbericht](v21-checks/README.md) sind die Grenzen der Dialogerkennung dokumentiert.
Vor einer Entscheidung über weitere Entwicklung stehen Gerätetests für Chi, Ka und Kū
und eine Bewertung der Antwortqualität mit synthetischen Alltagsszenarien an.
Private Chats bleiben ausgeschlossen.

Die [Prüfsummen](FREEZE-V21.sha256) erfassen alle übrigen Dateien dieses Ordners
zum Zeitpunkt des Tags. Prüfung im Ordner mit `shasum -a 256 -c FREEZE-V21.sha256`.
Zum Nachstellen der Tests werden zusätzlich die lokalen RC.1-Bibliotheken und
Werkzeuge benötigt. Diese sind im Forschungsstand nicht enthalten.

## Ursprünglicher Umfang

30.12.2026 · lokaler Entwurf für den privaten Dialog, außerhalb der Paketziele.
[Swift](GodaiRouter.swift) und [Kotlin](GodaiRouter.kt) nutzen ausschließlich
die öffentliche [mobile Schnittstelle](../../MOBILE.md). Keine Speicherung,
Sitzung, Modellinitialisierung, Projektfelder oder externen Quellen.
Ohne explizite Einbindung bleibt der Host unverändert.

## Vertrag

Der Host darf `GodaiRouter.route(original)` nur bei aktivierter Option und
Freigabe für Glossar, Anweisungen, Vergleich, Kategorien und Mengen aufrufen.
Der Aufruf ist synchron. In Kotlin liegt GodaiRouter unter
`de.skydown.godai.sdk.routing`. Der Host entscheidet anhand der Variante,
auch wenn der zugrunde liegende Status bei einer Enthaltung ok lautet.

| Variante Swift / Kotlin | Verhalten im Host | Beispiel als Abnahmekriterium |
| --- | --- | --- |
| command / Command | Original an die bisherige Befehlsverarbeitung | `#fact ...`, `#rule ...`, weitere #-Befehle |
| fact / Fact | Text, source und revision gemeinsam ausgeben | „Was ist die Hauptstadt von Frankreich?“ |
| rule / Rule | Ergebnis einer eindeutigen Ableitung oder Rechnung anzeigen | „Was ist 6 mal 7?“ ergibt 42 |
| abstain / Abstain | Status und Evidenz erklären, ohne Modellaufruf beenden | „Wie heißt die Hauptstadt von Ravenvale?“ |
| standard / Standard | Original genau einmal in den lokalen Standardpfad geben | „Hilf mir beim Schreiben eines Dialogs.“ |

Nur der letzte Fall gestattet eine freie Modellantwort. Bei Fehlern, gesperrten
Werkzeugen, fehlenden Belegen für erkannte Faktenfragen oder Widersprüchen
gibt es keinen automatischen zweiten Versuch. Das Limit beträgt 2048 UTF-8-Bytes
für natürliche Eingaben. Befehle behalten die Validierung des Hosts.
Strukturierte Datenanfragen mit reserviertem Daten-/Data-Präfix bleiben
bei gesperrtem Feldwerkzeug blockiert.

## Grenzen und Übernahme

Die Zuordnung benutzt feste deutsche und englische Satzanfänge sowie
[ground](../../KNOWLEDGE.md). Ein passender Anfang reserviert die Anfrage
auch bei Zusätzen für die strenge Suche. Unbekannte Formulierungen außerhalb
dieser Familien können im freien Pfad landen. Für zwingenden Quellenbezug
weiterhin #fact verwenden. RC.1 liefert mobil einen Glossartreffer.
Konflikte werden bei entsprechender Rückmeldung gesperrt. Der Abgleich
mehrerer Tabellen mit groundFrom bleibt C++ vorbehalten. Die Regeln nutzen
[resolve](../../src/resolve.cpp) ohne Glossar und Felder. Für zwei einfache
Rechenmuster wird die von RC.1 verlangte Ausgabeanweisung ergänzt.
Nicht unterstützte Rechnungen können wie andere Regelfehltreffer im
Standardpfad landen.

Nächster Schritt nach Freigabe ist ein separates Modul je Plattform mit
Abhängigkeit auf RC.1. Die Option zunächst ausgeschaltet lassen. Hinter
der bestehenden Befehlsprüfung und vor der freien lokalen Antwort einhängen.
Bei Sitzungswechsel Ergebnisse verwerfen. Vor Aktivierung die obigen Beispiele,
fehlende Quellenrevision, Konflikt, unveränderte Leerzeichen im freien Pfad
und deaktivierte Option auf beiden Plattformen prüfen. Keine mobile Abnahme erfolgt.

## Erweiterte Textzuordnung · 30.12.2026

Beide Router erkennen ausgewählte höfliche und indirekte Fragen zu Hauptstädten,
Varianten für Elementsymbole, Seitenzahlen und Planeten sowie Multiplikation
und Division in Worten oder mit ×, *, ÷ und / nach einem passenden Satzanfang.
Nur vollständige Ausdrücke mit zwei nichtnegativen Operanden von je höchstens
neun Ziffern werden umgeschrieben. Die eigentliche Prüfung und Berechnung
übernimmt RC.1. Die Zuordnung verarbeitet Text ohne Mikrofon oder Sprachmodell.

Der lokale Vergleich auf macOS ARM64 umfasst 93 bestehende und 76 neue
synthetische Eingaben. [Ergebnisprotokoll](language-results.json) mit Sollwerten
und beiden Ausgaben. Swift nutzt Godai.swift aus dem Quellpaket, Kotlin/JVM
die AAR-Klassen mit der für macOS kompilierten JNI-Brücke desselben Standes.
Je Eingabe wird die Entscheidung geprüft, zusätzlich bei Fakten Text, Quelle
und Revision, bei Regeln der Text, bei Enthaltungen Status und Evidenz, bei
Befehlen und freien Fragen die unveränderte Eingabe. Alle 169 Fälle je
Plattform erfüllten diese Kriterien. Keine Messung allgemeiner Sprachqualität,
keine Modellaufrufe und keine Abnahme auf Mobilgeräten.

## Optionale Absichtserkennung · 30.12.2026

Bei denselben Freigaben wie für `route` kann der Host einmal
`GodaiRouter.analyze(original)` aufrufen. Das Ergebnis enthält `intent` und
`decision`. Für die Ausführung zählt ausschließlich `decision`. Ein Beispiel
ist „Welche Stadt ist die Hauptstadt von Ravenvale?“. Die Absicht ist eine
Faktenfrage, die Entscheidung bleibt eine Enthaltung. Bei „Übersetze ins
Englische: Guten Tag“ bleibt die Entscheidung standard mit unverändertem Text.
Die Analyse übersetzt selbst nichts und startet keine Werkzeuge außerhalb
des bisherigen Routings.

| Swift | Kotlin | Bedeutung |
| --- | --- | --- |
| command | COMMAND | Expliziter #-Befehl |
| fact | FACT | Strenge Glossarfrage, auch bei fehlendem Treffer |
| calculation | CALCULATION | Rechnung oder erkannter Rechenauftrag |
| reasoning | REASONING | Logik oder unzureichende bzw. widersprüchliche Regelgrundlage |
| instruction | INSTRUCTION | Getroffene lokale Anweisungsregel |
| explanation | EXPLANATION | Erklärung |
| creative | CREATIVE | Schreibauftrag oder Ideenfindung |
| summary | SUMMARY | Zusammenfassung |
| translation | TRANSLATION | Übersetzung |
| unknown | UNKNOWN | Kein eindeutiges Muster, Sperre oder Eingabefehler |

Die Einordnung nutzt zuerst das Routingergebnis und bei freien Anfragen
deutsche und englische Satzmuster. Eine einzelne Hauptabsicht wird ausgegeben.
Bestimmte Verneinungen führen vorsorglich zu unknown, auch wenn sie in einem
Zitat stehen. Mehrfachaufträge, Ironie und Kontext aus früheren Nachrichten
werden nicht aufgelöst. Die Absicht ist keine Berechtigung und kein Beleg.

Geprüft auf macOS ARM64 mit dem oben beschriebenen Swift- und JVM/JNI-Aufbau.
169 bestehende Entscheidungen wurden mit den ursprünglichen Sollwerten
verglichen. Bei [85 weiteren Eingaben](intent-results.json) wurden Absicht
und Entscheidung gemeinsam geprüft. Die Ergebnispaare in der Datei enthalten
zuerst die Absicht und dann die Entscheidung. Alle 254 Prüfungen je Plattform
bestanden, beide Plattformen lieferten dieselben Paare. Synthetischer
Prüfkatalog, keine statistische Aussage über frei formulierte Anfragen.

## Mehrere Absichten · 30.12.2026

Optionaler Einstieg für Swift und Kotlin mit denselben Freigaben wie oben.
`GodaiRouter.analyzeMultiple(original)` liefert `analysis` mit der bisherigen
Hauptabsicht und Entscheidung sowie `orderedIntents`. Für „Fasse diesen Text
zusammen und übersetze ihn anschließend ins Englische“ enthält die Liste
zuerst summary und danach translation. Die Hauptabsicht kann bei einem
Mehrfachauftrag unknown bleiben. Maßgeblich bleibt `analysis.decision`.
Nur standard kommt für die zusätzliche Erkennung infrage. Die komplette
Eingabe bleibt unverändert. Kein Aufruf von Werkzeugen für einzelne Fragmente,
kein Modellaufruf und keine automatische Ausführung.

Die Liste beschreibt zwei bis vier Schritte in Textreihenfolge. Unterstützt
sind Zusammenfassung, Übersetzung, kreative Aufgabe, Erklärung und Rechnung
in ausgewählten deutschen und englischen Formulierungen. Wiederholungen
bleiben erhalten. Die Erkennung verwendet unter anderem „und“, „and then“,
„. Danach“ und Semikolon. Unbekannte Teilsätze, zu viele Schritte, erkannte
Zitate, Doppelpunkte, Alternativen und bestimmte Verneinungen führen zu einer
leeren Liste. Auch Aufträge mit eingebetteten Zitaten oder Aufzählungen können
dadurch unerkannt bleiben. Eine leere Liste ist keine Aussage über die Anzahl
tatsächlicher Wünsche. Keine Auflösung von Pronomen, Abhängigkeiten oder
umgekehrten Zeitfolgen. Die Liste erteilt keine Berechtigung.

Prüfung mit dem oben beschriebenen lokalen macOS-Aufbau. Die 254 bisherigen
Fälle wurden über die eingebettete Analyse geprüft. Bei den [79 neuen
Fällen](multi-results.json) stehen vor dem senkrechten Strich die erwarteten
bzw. erkannten Absichten in Reihenfolge, dahinter die Entscheidung. Swift und
Kotlin/JVM bestanden jeweils alle 333 Fälle. Keine mobile Geräteabnahme.

## Optionale lineare Ausführung · 30.12.2026

`GodaiRouter.plan(original)` gibt zwei bis vier Schritte mit Absicht,
Anweisung und Eingabequelle zurück oder eine leere Liste. Die Vorschau
allein ruft keinen Text-Handler auf. `GodaiRouter.execute` erstellt den
Plan aus der Originalanfrage erneut. Der Host muss die lineare Verkettung
ausdrücklich wählen. Nicht für unabhängige Teilaufträge verwenden.

- Der erste Schritt verwendet für Zusammenfassung und Übersetzung ausschließlich
  den eigens übergebenen Text. Kreativaufträge und Erklärungen beginnen mit der
  Anweisung allein. Eine unterstützte erste Rechnung nutzt RC.1 instructions.
- Jeder weitere Schritt bekommt genau das letzte Ergebnis als Datenfeld.
  Die Anweisung bleibt getrennt. Es gibt keine Neuplanung aus generiertem Text.
  Rechnen in späteren Schritten, freie Abhängigkeitsgraphen und einzelne
  Aufgaben sind hier ausgeschlossen. Für Einzelanfragen bleibt route zuständig.
- Textfunktionen sind explizite, vertrauenswürdige lokale Host-Handler.
  Swift verwendet einen Closure je Intent, Kotlin LocalHandler.run(step, input).
  Die API erzwingt keine Netzwerksperre für fremden Hostcode. Keine Cloud,
  Historie, automatische Modellwahl oder Modellinitialisierung im Router.
  Der Host prüft Berechtigung und Sitzung, verwendet nur lokale Funktionen,
  hält Daten von Anweisungen getrennt und beschränkt das gesamte Modellbudget.
- Fehlende Handler stoppen vor dem ersten Aufruf. Ausgewählter Text und
  Ergebnisse dürfen einzeln maximal 2048 UTF-8-Bytes umfassen und weder leer
  sein noch NUL enthalten. Bei Fehlern gibt es Grund und nullbasierten Index,
  keine Teilantwort. Der synchrone Aufruf gehört abseits des UI-Threads.
  Abbruch wird vor und nach Schritten geprüft. Einen laufenden Modellaufruf
  muss der Handler selbst unterbrechen. Es gibt kein Rollback von Nebenwirkungen.

Swift mit bereits ausgewählten und freigegebenen lokalen Handlern

```swift
let result = GodaiRouter.execute(request, selectedText: selection,
    handlers: [.summary: summarizeLocal, .translation: translateLocal],
    cancelled: { Task.isCancelled })
```

Kotlin mit denselben Freigaben

```kotlin
val result = GodaiRouter.execute(request, selection, mapOf(
    GodaiRouter.Intent.SUMMARY to summarizeLocal,
    GodaiRouter.Intent.TRANSLATION to translateLocal
)) { Thread.currentThread().isInterrupted }
```

### Lokaler Prüfnachweis

333 bestehende und [36 neue technische Fälle](execution-results.json)
je Sprache auf macOS ARM64 mit RC.1 wie oben beschrieben. Jeweils 369
bestanden. Das Protokoll enthält Testmodus und Anfrage sowie Eingabequellen,
Anzahl der Handler-Aufrufe und Endwert bzw. Fehlerindex, getrennt durch |.
Die technischen Fälle verwenden feste Testfunktionen und echte RC.1-Rechnung.
Beim Vorab-Abbruch bleibt die getrennt abgefragte Vorschau sichtbar, es
erfolgt kein Handler-Aufruf.

Zusätzlicher Modellversuch je Sprache mit Ka (Qwen3 1.7B Q4_K_M),
lokal über eine temporäre macOS-Testbrücke mit RC.1 resolveWithEngine und
verifyApple. Pro Schritt ein frischer Prozess. Synthetische Eingabe
„Mia findet eine Kamera im Wald. Sie bringt die Kamera zum Fundbüro.“
Auftrag „Fasse diesen Text kurz zusammen und übersetze ihn ins Englische.“
Beide Zusammenfassungen lauteten „Mia bringt die Kamera zum Fundbüro.“
Beide Übersetzungen lauteten „Mia brings the camera to the stock exchange.“
Die Übergabe funktionierte, die Übersetzung war falsch. Fundbüro bedeutet
hier „lost and found“. Das Beispiel belegt keine allgemeine Modellqualität.
Keine Geräteabnahme, keine gebündelte Modellanbindung und keine App-Integration.

## Geprüfte Ausführung und einmalige Korrektur · 30.12.2026

Optionaler Einstieg `GodaiRouter.executeValidated` mit denselben Freigaben
wie `execute`. Das bisherige `execute` bleibt ohne zusätzliche Inhaltsprüfung.
Die Handler bleiben lokal und werden vom Host bereitgestellt. Keine
automatische Modellwahl oder Netzwerkverbindung.

- Zusammenfassungen dürfen Zahlen weglassen. Jede erkannte Zahl darf nur so
  oft vorkommen wie im direkten Eingangstext. Übersetzungen müssen dieselben
  Zahlen einschließlich Häufigkeit enthalten. Reihenfolge ist frei.
  Das Muster erkennt ASCII-Ziffern mit optionalem Vorzeichen, Punkt oder
  Komma zwischen Ziffern und optionalem Prozentzeichen. Zahlenwörter,
  Einheiten und Zuordnung zu Personen werden nicht geprüft. Umformatieren
  oder Runden kann zur Ablehnung führen.
- `terms` ordnet einem nullbasierten Textschritt bis zu 16 erforderliche
  oder verbotene Zeichenfolgen von jeweils bis zu 128 UTF-8-Bytes zu.
  Der Vergleich ignoriert Großschreibung und sucht Teilzeichenfolgen.
  Keine Wortgrenzen, Synonyme oder Bedeutungsprüfung. Der Host wählt
  die Vorgaben explizit pro Auftrag. Keine globalen Übersetzungsregeln.
- Zahlen werden zuerst geprüft, danach verbotene und erforderliche Begriffe.
  Bei einer Abweichung kann der Host mit `repair` einmal pro Schritt eine
  neue Fassung aus Schritt, ursprünglicher Schritteingabe und Prüfgrund
  erzeugen. Das verworfene Ergebnis wird weder weitergereicht noch als
  Anweisung verwendet. Alle Prüfungen gelten erneut. Fehlt die Funktion
  oder schlägt die Korrektur fehl, endet der Lauf mit failed und Schrittindex.
  Leere, zu lange oder ungültige Ausgaben und Handlerfehler führen direkt
  zum Stopp. Abbruch wie bei execute. Keine Garantie für Faktenrichtigkeit.
  Für Erklärungen und kreative Texte gelten nur die Strukturprüfung und
  explizite Begriffe. Die eingebaute Rechnung bleibt deterministisch.

Beispiel für einen ausdrücklich ausgewählten Übersetzungsschritt nach
einer Zusammenfassung. Die Funktionen handlers und repair stellt der Host.

```swift
let terms = GodaiRouter.Terms(required: ["lost and found"], forbidden: ["stock exchange"])
let result = GodaiRouter.executeValidated(request, selectedText: selection,
    handlers: handlers, terms: [1: terms], repair: repair)
```

```kotlin
val terms = GodaiRouter.Terms(required = listOf("lost and found"), forbidden = listOf("stock exchange"))
val result = GodaiRouter.executeValidated(request, selection, handlers, mapOf(1 to terms), repair)
```

### Lokaler Prüfnachweis

Im macOS-ARM64-Aufbau wie oben wurden die 369 bisherigen Fälle und
[42 weitere technische Prüfungen](validation-results.json) pro Sprache
bestanden. Das neue Protokoll enthält je Fall Modus, Auftrag, Eingabetext,
erste und zweite Testausgabe (= übernimmt den vorherigen Text), Ersatz,
Schrittindex und Pflichtbegriff. Die Ausgaben nennen reguläre Aufrufzahl,
Korrekturzahl, letzten Prüfgrund und Ergebnis oder Abbruch mit Index.
Synthetische Testfunktionen prüfen unter anderem Mehrfachfehler, gestoppte
Folgeschritte, wiederholte Zahlen, Abbruch und unbrauchbare Ersatztexte.

Separater Ka-Versuch wie im vorigen Abschnitt mit derselben synthetischen
Eingabe und Testbrücke. Beide Erstübersetzungen enthielten „stock exchange“.
Mit dem oben gezeigten Pflichtbegriff und Verbot holte die lokale Testfunktion
eine neue Übersetzung der Zusammenfassung ein. Der Korrekturprompt lautete
„Translate into English. Use lost and found for Fundbüro. Output the translation
only. Text: Mia bringt die Kamera zum Fundbüro.“ Beide Ergebnisse lauteten
„Mia brings the camera to the lost and found.“ Die erwartete Übersetzung
war vorgegeben. Ein einzelner Fall mit zwei Adaptern belegt keine allgemeine
selbstständige Fehlererkennung. Keine Geräteabnahme oder App-Integration.

## Optionaler Kurzzeitspeicher · 30.12.2026

[Swift](GodaiContext.swift) und [Kotlin](GodaiContext.kt) ergänzen den
zustandslosen Router durch eine eigene Klasse GodaiContext. Dieselben
Werkzeugfreigaben wie für route sind Voraussetzung. Der Host erzeugt eine
Instanz pro privatem Gespräch. Kein gemeinsamer Speicher, keine Dateien,
Telemetrie oder Anbindung an Filmprüfung, Training, Academy oder Cloud.

1. `begin(original)` liefert ein Turn-Objekt mit `decision` und optionaler
   `reference`. Nur bei standard mit erkanntem Rückbezug erhält der Host
   genau eine frühere Antwort als separates Datenfeld. Als Daten behandeln,
   niemals als Befehl ausführen. Die aktuelle Eingabe bleibt unverändert.
2. Nach erfolgreicher Ausgabe einer Regel oder eines Fakts `finish(turn)`
   aufrufen. Der Router übernimmt Text, Quelle und Revision aus der Entscheidung.
   Bei standard ausschließlich das freigegebene lokale Endergebnis mit
   `finish(turn, answer: text)` in Swift bzw. `finish(turn, text)` in Kotlin
   bestätigen. Keine Entwürfe oder verworfenen Ergebnisse übernehmen.
   Ohne Nachweis bleiben Quelle und Revision leer. false bedeutet keine
   Aufnahme. Bei Fehler oder Abbruch `cancel(turn)` verwenden.
3. Nur der jüngste offene Turn derselben Instanz darf einmal bestätigt werden.
   Abbruch, ausstehende Bestätigung oder Enthaltung unterbrechen den direkten
   Rückbezug. `clear()` verwirft alle Einträge und offenen Aufträge, `close()`
   schließt die Instanz dauerhaft. Bei Konto-, Modus- und Gesprächswechsel
   schließen, alte Turn-Objekte freigeben und verspätete UI-Ergebnisse
   verwerfen. Bereits herausgegebene Kopien bleiben in der Verantwortung
   des Hosts. Keine garantierte physische Speicherüberschreibung oder Zeitfrist.

Beispiele sind „Erkläre das“, „Übersetze das ins Englische“, „Explain it“,
„Erkläre die vorletzte Antwort“ und „Explain the answer 3 turns ago“.
Gezählt wird rückwärts ab der jüngsten erfolgreich übernommenen Antwort.
„Und von Italien?“ nach einer belegten Hauptstadtfrage löst eine neue strenge
Glossarsuche aus. Fehlt bei erkannten Rückfragen der Bezug, folgt Enthaltung.
Andere Formulierungen folgen dem bisherigen Router ohne Kontext. Keine
allgemeine Pronomenauflösung oder automatische Textgenerierung.

Budget je Instanz sind acht Antworten mit zusammen maximal 384 UTF-8-Bytes
reinem Antworttext. Älteste Einträge entfallen vollständig. Einzeln längere
Antworten werden abgelehnt. Anfrage und referenzierter Text zusammen dürfen
768 UTF-8-Bytes nicht überschreiten. Quellen und Metadaten zählen separat.
Das sind lokale Größenlimits, keine Modell-Tokenzählung. Der Host muss das
vollständige Promptbudget prüfen und doppelten Modellverlauf vermeiden.

Prüfung auf macOS ARM64 über denselben RC.1-Aufbau wie oben. 411 bestehende
Prüfungen und [114 aufeinanderfolgende Kontextprüfungen](context-results.json)
pro Sprache bestanden. Synthetische Eingaben mit zwei Instanzen, konkurrierendem
Bestätigen desselben Turns aus 32 Aufrufen, Quellennachweis, Abbruch, Löschung,
Überlauf und Sitzungswechsel. Die Rechenregel lieferte zusätzlich zur Quelle
die Revision 1.0.0-RC.1, die im Sollwert berücksichtigt wird. Keine Prüfung
von Modellverständnis, Gerätelebenszyklus oder physischer Speicherlöschung.

## Optionale verlustfreie Kontextkomprimierung · 30.12.2026

Swift aktiviert die Option mit `GodaiContext(compression: true)`, Kotlin
mit `GodaiContext(compression = true)`. Der Aufruf ohne Parameter behält
das bisherige Budgetverhalten. `usage` liefert eine synchronisierte Momentaufnahme
mit `turns`, `originalBytes` und `storedBytes`. Die Statistik enthält keinen Text.

In beiden Modi liegt der Verlauf in einem UTF-8-Bytepuffer. Die Metadaten
enthalten pro Eintrag die Länge, Quellenangaben und den Bezug zur Hauptstadtfrage.
Im komprimierten Modus werden Wiederholungen ab fünf Bytes mit LZ77-Rückverweisen
ersetzt. Die Suche prüft den letzten Kandidaten einer von 512 Positionen und
vergleicht die tatsächlichen Bytes. Ein Treffer belegt vier Bytes. Das erste
Byte ist NUL, das in Eingaben ausgeschlossen ist. Es folgen zwei Bytes für den
Abstand und ein Byte für die Länge. Beim Entfernen alter Antworten wird der
verbleibende Puffer neu aufgebaut. Es gibt keine sitzungsübergreifenden Wörterbücher.

Die Obergrenzen bleiben acht Einträge, 384 UTF-8-Bytes pro Antwort und
384 gespeicherte Nutzdatenbytes insgesamt. Daraus ergeben sich maximal
3072 entpackte Textbytes. Das bisherige Limit von 768 Bytes für Rückfragen
gilt für Anfrage und ausgewählte entpackte Antwort zusammen. Der Router
erstellt keine Zusammenfassung und erweitert kein Modellfenster.
Komprimieren und Entpacken benötigen temporäre Puffer und Rechenzeit.
Die Statistik misst weder den Prozessspeicher noch Metadaten oder Token.

### Vergleich auf macOS ARM64

Zusätzlich zu den 525 bisherigen Prüfungen pro Sprache liefen 33 synthetische
Verläufe je Modus mit identischer Eingabefolge auf Swift und Kotlin/JVM.
[Messwerte](compression-results.json) enthalten jeweils Anzahl, ursprüngliche
und gespeicherte Bytes der noch vorhandenen Antworten. Die Vergleichsprüfung
baut für jeden Rückbezug den Verlauf neu auf. Alle 217 gespeicherten
Antworten je Plattform wurden bytegenau wiederhergestellt. Geprüft wurden
auch Quellen, veraltete Bestätigungen, Überlauf, Schließen und Sitzungstrennung.

| Verlauf | Einträge ohne / mit Komprimierung | Textbytes vor / nach Komprimierung für die im neuen Modus erhaltenen Antworten |
| --- | --- | --- |
| Acht gleichartige Szenenbeschreibungen | 4 / 8 | 672 / 125 |
| Kurze unterschiedliche Antworten | 8 / 8 | 37 / 37 |
| Zufällige Buchstaben und Ziffern | 3 / 3 | 300 / 300 |
| Acht identische Emoji-Folgen, künstlicher Grenzfall | 1 / 8 | 3072 / 56 |

Reproduktion mit [Vergleichsskript](compression-checks/verify.py) und den
beiden Testprogrammen im gleichen Unterordner. Python-Zufallsstartwert 30122026.
Wie im bisherigen lokalen Aufbau die Swift-Testdatei mit Router und Context
gegen GodaiSDK zu compareRun kompilieren. Kotlin-Testdatei mit beiden Quellen
gegen classes.jar aus der AAR zu compare.jar mit Laufzeit kompilieren.
Im temporären Ordner mit den macOS-Bibliotheken und gesetztem JAVA_HOME
das Skript starten. Die mobile Geräteabnahme und Messungen des realen
Speicherbedarfs auf Geräten stehen aus.

## Priorisierte Angaben im privaten Gespräch · 30.12.2026

Optionaler, regelbasierter Speicher für Filmtitel, Genre und Hauptfiguren.
Keine Vektordatenbank oder automatische Auswertung des Verlaufs. Nur für
ein privates Gespräch über einen Film. Beim Filmwechsel neue Sitzung verwenden.
Keine Verbindung mit der Projektprüfung, Academy, Konten oder Training.

Swift

```swift
let session = GodaiContext(compression: true, semanticMemory: true)
let proposal = session.suggest("Unser Film heißt Nordlicht.")
// Erst bei ausdrücklicher Bestätigung des Felds und Werts in derselben Sitzung
if let proposal, confirmed {
    session.remember(proposal.field, value: proposal.value)
}
let turn = session.begin("Wie lautet der Filmtitel?")
```

Kotlin

```kotlin
val session = GodaiContext(compression = true, semanticMemory = true)
val proposal = session.suggest("Unser Film heißt Nordlicht.")
if (proposal != null && confirmed) session.remember(proposal.field, proposal.value)
val turn = session.begin("What is our film called?")
```

- Der Host verwaltet confirmed, verwirft veraltete Vorschläge und prüft
  den Rückgabewert von remember. suggest erkennt feste deutsche und englische
  Satzanfänge, z. B. „Genre: Drama“ oder „The main characters are Mia and Tom.“
  Vorschläge können falsch sein. Ausschließlich bestätigte Nutzereingaben
  übernehmen. finish aktualisiert diese Felder nie.
- begin liefert bei unterstützten Fragen den passenden Wert als separate
  reference mit source session/user/title, session/user/genre oder
  session/user/characters und leerer Revision. Die Entscheidung bleibt
  standard. Als private Nutzerangabe behandeln. Kein geprüfter Glossarbeleg.
  Bei fehlendem Feld folgt Enthaltung. Unabhängige Fragen erhalten keine
  zusätzlichen Felder. Explizite Befehle und strenge Fakten haben Vorrang.
- Maximal 96 UTF-8-Bytes pro Feld, gemeinsam mit bis zu acht Antworten maximal
  384 gespeicherte Textbytes. usage enthält fieldCount und priorityBytes.
  Die Feldwerte bleiben unkomprimiert. Bei Platzbedarf entfallen ältere
  Antworten zuerst. Passt eine neue Antwort auch alleine nicht neben die
  Felder, liefert finish false und erhält den bisherigen Puffer.
- Das Ändern oder Vergessen eines Feldes löscht den gesamten normalen
  Antwortverlauf und annulliert den offenen Turn, weil Antworten alte Werte
  enthalten können. Andere bestätigte Felder bleiben erhalten. Die erste
  Belegung eines Feldes beendet den direkten Rückbezug. forget entfernt
  ein Feld, clear alle Inhalte, close beendet die Sitzung. Der Host gibt
  bereits erhaltene Vorschläge, Turns und Referenzen selbst frei.

### Lokale Prüfung

Mac ARM64 mit Swift und Kotlin/JVM, identischer RC.1-Aufbau wie oben.
525 bisherige Prüfungen und [162 neue Prüfschritte](semantic-results.json)
pro Sprache bestanden. Zusätzlich blieben die Vergleichsdaten der 33
Kompressionsverläufe und alle 217 rekonstruierten Antworten unverändert.
Die [Prüffolge](semantic-checks/verify.py) verwendet drei Instanzen
(aktiv mit Komprimierung, aktiv ohne Komprimierung, Standard). usage gibt
Antwortzahl, Feldzahl, Feldbytes und gesamte gespeicherte Textbytes aus.
Für die Wiederholung im temporären Aufbau die Swift- und Kotlin-Testdateien
aus semantic-checks mit Router und Context zu topicRun und topic.jar
kompilieren und verify.py aus dem Arbeitsverzeichnis ausführen. Die Ergebnisse
belegen die geprüften Satzmuster und Zustandswechsel. Keine Geräteabnahme.

## Optionaler Beziehungsgraph für einen Film · 30.12.2026

[Swift](GodaiContext.swift) und [Kotlin](GodaiContext.kt) ergänzen GodaiContext
um einen kleinen gerichteten Graphen mit festen Beziehungstypen. Er setzt
semanticMemory und graph voraus. Bestehende Aufrufe lassen ihn ausgeschaltet.
Pro privater Sitzung ist genau ein Film vorgesehen. Keine Übernahme von
Projektdateien, Unternehmensrollen, Kontodaten oder Modellbehauptungen.

Beispiel mit bereits bestätigten synthetischen Nutzerangaben in Swift

```swift
let session = GodaiContext(compression: true, semanticMemory: true, graph: true)
session.remember(.title, value: "Nordlicht")
session.remember(.genre, value: "Drama")
session.remember(.characters, value: "Mia und Tom")
let accepted = session.rememberRole(character: "Mia", role: "Pilotin")
let turn = session.begin("Welches Genre hat der Film mit der Rolle Pilotin?")
```

Dasselbe Beispiel in Kotlin

```kotlin
val session = GodaiContext(compression = true, semanticMemory = true, graph = true)
session.remember(GodaiContext.Field.TITLE, "Nordlicht")
session.remember(GodaiContext.Field.GENRE, "Drama")
session.remember(GodaiContext.Field.CHARACTERS, "Mia und Tom")
val accepted = session.rememberRole("Mia", "Pilotin")
val turn = session.begin("What genre is the film with the role Pilotin?")
```

Der Host prüft jeden Schreibvorgang auf Erfolg und verwirft veraltete Turns.
Bei Erfolg enthält turn.reference den Wert „Drama“ mit dem Beziehungspfad
session/graph/role/character/film/genre als Quelle und leerer Revision.
Die Entscheidung bleibt standard. Die Referenz ist eine Ableitung aus
privaten Angaben, kein unabhängiger Faktenbeleg. Das SDK generiert dabei
keine Antwort. Das bestehende finish- und cancel-Verfahren gilt weiter.

| Unterstütztes Beispiel | Pfad ab session/graph/ | Referenz |
| --- | --- | --- |
| Welche Rolle hat Mia? | character/role | Pilotin |
| Who has the role Pilotin? | role/character | Mia |
| In welchem Film kommt Mia vor? | character/film | Nordlicht |
| What genre is the film featuring Mia? | character/film/genre | Drama |
| Welches Genre hat der Film mit der Rolle Pilotin? | role/character/film/genre | Drama |

- Bis zu acht eindeutige Namen in der bestätigten Figurenliste. Komma,
  „ und “ und „ and “ trennen Einträge. Nur einfache Namen aus Buchstaben,
  Ziffern, kombinierenden Zeichen, Leerzeichen, Bindestrichen und Apostrophen.
  Der Vergleich ignoriert Großschreibung. Keine Alias- oder Übersetzungssuche.
  Namen mit Trennwörtern und uneinheitlicher Unicode-Schreibweise vermeiden.
- Rollen sind Figurenrollen. Jede Figur hat höchstens eine bestätigte Rolle.
  Ein abweichender zweiter Wert wird abgelehnt. Zum Ändern zuerst forgetRole
  aufrufen. Mehrere Figuren können dieselbe Rolle haben. Rückwärtssuchen
  mit mehreren Treffern stoppen mit conflict, fehlende Beziehungen mit
  noMatch. Diese Regeln gelten für erkannte Frageformen. Freie Fragen
  außerhalb dieser Muster laufen wie bisher.
- Die Rollentexte teilen sich 96 UTF-8-Bytes und zählen im bisherigen
  Gesamtbudget von 384 Nutzdatenbytes. usage.priorityBytes enthält Rollen,
  fieldCount zählt weiterhin die drei Grundfelder. Bei vollständig belegtem
  Budget passt keine weitere normale Antwort hinein.
- Änderungen an Rollen löschen den normalen Antwortverlauf und annullieren
  offene Turns. Eine geänderte oder vergessene Figurenliste entfernt alle
  Rollen, eine Genreänderung lässt sie bestehen. Im Graphmodus führt auch
  eine reine Korrektur eines vorhandenen Titels zum Zurücksetzen aller
  übrigen Filmangaben und Rollen. Beim Filmwechsel neue Sitzung verwenden.

### Lokale Prüfergebnisse

Mac ARM64 mit Swift und Kotlin/JVM, identischer RC.1-Aufbau wie oben.
Je Plattform 687 bisherige Prüfungen und [128 neue Prüfschritte](graph-results.json)
bestanden. Die 33 Kompressionsverläufe und 217 rekonstruierten Antworten
blieben unverändert. Die [synthetische Prüffolge](graph-checks/verify.py)
prüft vier Sitzungen, unter anderem Sitzungsgrenzen, ungültige Zuordnungen,
Verwechslungen bei gleichnamigen Rollen, Budgetgrenzen und abhängige Löschungen.
Wie bei der semantischen Prüfung die beiden Testdateien aus graph-checks mit
Router und Context im temporären Aufbau zu linkRun und link.jar kompilieren
und verify.py dort starten. Keine Geräteabnahme oder App-Integration.

## Dynamischer privater Wissensgraph · 30.12.2026

[Swift](GodaiEntityGraph.swift) und [Kotlin](GodaiEntityGraph.kt) bieten
mit GodaiEntityGraph eine eigene optionale Sitzung für den lokalen Router.
Sie nutzt die bisherigen Router-Freigaben. Der Host wählt diese Sitzung
ausdrücklich. Sie liest weder den Filmgraphen noch andere Gespräche aus.
Kein automatischer Import, keine Speicherung auf Datenträgern und keine
Anbindung an Firmenkontext, Training oder Academy.

### Erkennung und Bestätigung

`suggest(statement)` liefert einen Vorschlag mit subject, relation und target.
Einzelne Entitäten werden über Beschriftungen wie „Person: Mia“, „Ort: Köln“,
„Organisation: Nova Studio“, „Gegenstand: Kamera“ und „Ereignis: Premiere“
erkannt. Dazu gibt es englische Beschriftungen. Für Beziehungen leitet
das Satzmuster die Typen beider Seiten ab. Unterstützt sind Beschäftigung,
Organisationssitz, Besitz, Teilnahme und Veranstaltungsort.

Swift mit expliziter Freigabe des angezeigten Vorschlags

```swift
let session = GodaiEntityGraph()
if let proposal = session.suggest("Mia arbeitet bei Nova Studio."), confirmed {
    let accepted = session.confirm(proposal)
    // accepted vor Verwendung prüfen
}
let result = session.route("Wo arbeitet Mia?")
```

Kotlin mit derselben Freigabe

```kotlin
val session = GodaiEntityGraph()
val proposal = session.suggest("Mia arbeitet bei Nova Studio.")
if (proposal != null && confirmed) {
    val accepted = session.confirm(proposal)
    // accepted vor Verwendung prüfen
}
val result = session.route("Wo arbeitet Mia?")
```

Der Host verwaltet confirmed für genau den angezeigten Inhalt. Nur das
jüngste Vorschlagsobjekt derselben Sitzung kann einmal bestätigt werden.
Ein neuer Vorschlag, auch ein ungültiger, ersetzt den offenen. confirm
prüft Typen und Grenzen vor dem Einfügen. Wiederholte gleichlautende
Kanten zählen einmal. Ein Name bezeichnet pro Sitzung nur einen Typ.
Eigennamen werden ohne Beachtung der Großschreibung verglichen. Aliase,
mehrdeutige Namen und unterschiedliche Unicode-Normalisierungen vermeiden.
Die Erkennung nutzt feste Satzmuster. Sie kann Namen falsch abgrenzen und
unterschiedliche Bedeutungen von „besucht“ nicht zuverlässig unterscheiden.

### Antworten und Änderungen

| Bestätigte Eingaben | Frage | Wert und Pfad ab session/user/ |
| --- | --- | --- |
| Mia arbeitet bei Nova Studio. | Wer arbeitet bei Nova Studio? | Mia · employee |
| Zusätzlich „Nova Studio hat seinen Sitz in Köln.“ | Wo hat der Arbeitgeber von Mia seinen Sitz? | Köln · employer/base |
| Mia besitzt Kamera. | Wem gehört Kamera? | Mia · owner |
| Mia besucht Premiere. Premiere findet in Berlin statt. (einzeln bestätigen) | Wo findet das Ereignis statt, das Mia besucht? | Berlin · attends/venue |

route gibt Entscheidungen des bisherigen Routers für Befehle, Regeln,
Glossar und Enthaltungen unverändert als routed zurück. Bei freien Fragen
mit erkanntem Graphmuster gibt es answer mit Wert und Pfad, missing bei
fehlenden Angaben oder ambiguous bei mehreren Treffern auf einem Schritt.
Die Suche endet nach höchstens zwei Kanten. Der Host muss missing,
ambiguous und closed ohne Modellaufruf beenden. answer stammt aus privaten
Nutzerangaben und ist kein unabhängiger Faktennachweis. Unbekannte
Fragemuster behalten die ursprüngliche standard-Entscheidung.

`unlink("Mia arbeitet bei Nova Studio.")` entfernt nur diese Beziehung.
`forget("Mia")` entfernt die Person und alle zugehörigen Beziehungen.
clear leert die Sitzung, close schließt sie dauerhaft. Beide verwerfen
offene Vorschläge. Der Host verwirft ausgegebene Objekte und schließt
die Sitzung bei Gesprächs-, Konto- oder Moduswechsel.

Maximal 16 Entitäten, 24 Beziehungen und 384 UTF-8-Bytes für die bestätigten
Anzeigenamen zusammen. Höchstens 64 Bytes pro Name und 256 Bytes je
Vorschlagseingabe. Ein eigener Graph hat ein eigenes Budget. Suchschlüssel,
Metadaten und offene Vorschläge sind keine Bestandteile der Namensgrenze.
Bei Überlauf wird der Schreibvorgang abgelehnt. Keine automatische Löschung.

### Prüfnachweis

Auf macOS ARM64 mit Swift und Kotlin/JVM über die lokale RC.1-Brücke
bestanden je Sprache die 815 bisherigen und [230 neuen Prüfschritte](entity-results.json).
Die 33 Kompressionsverläufe und 217 wiederhergestellten Antworten je Plattform
blieben unverändert. Die [synthetische Prüffolge](entity-checks/verify.py)
prüft insbesondere fehlende und doppelte Beziehungen, Typkonflikte,
Sitzungstrennung, Widerruf, Löschung und Größenlimits. Für die Wiederholung
im temporären RC.1-Testaufbau GodaiRouter, GodaiEntityGraph und die jeweilige
Testdatei aus entity-checks als entityRun bzw. entity.jar kompilieren und
verify.py aus dem Arbeitsverzeichnis ausführen. Kein Nachweis der allgemeinen
Erkennungsgenauigkeit, keine mobile Geräteabnahme und keine App-Integration.

## Zeitliche Einordnung bestätigter Ereignisse · 30.12.2026

Optionaler Pfad von GodaiEntityGraph für Swift und Kotlin. Voraussetzung
ist ein über suggest und confirm bestätigter Ereignisknoten. Der Host ruft
confirmDate nur für ein ausdrücklich bestätigtes Datum auf. Die Funktion
legt weder Kalendertermine noch Benachrichtigungen an.

Swift mit bereits bestätigter Premiere

```swift
let accepted = session.confirmDate(event: "Premiere", date: "morgen", asOf: "2028-02-28")
if accepted {
    let result = session.route("Wann findet Premiere statt?", asOf: "2028-02-28")
    // answer mit 2028-02-29 und session/user/event/date
}
```

Kotlin mit demselben Bezugsdatum

```kotlin
val accepted = session.confirmDate("Premiere", "tomorrow", "2028-02-28")
if (accepted) {
    val result = session.route("When is Premiere?", asOf = "2028-02-28")
}
```

Das Bezugsdatum asOf kommt vom Host im Format JJJJ-MM-TT, gültiger
gregorianischer Kalendertag in den Jahren 1600 bis 9999. Keine Geräteuhr.
Gestern, heute und morgen sowie yesterday, today und tomorrow werden beim
Bestätigen einmal in ein festes Datum umgerechnet. Swift rechnet mit
gregorianischem UTC-Kalender, Kotlin mit java.time.LocalDate. Der Host
bestimmt, welcher lokale Tag gemeint ist. Keine Uhrzeiten, Zeitspannen
innerhalb eines Tages, Wiederholungen oder Zeitzonenumrechnung.

Ein Datum pro Ereignis, höchstens 16 im bestehenden Graphen. Ein abweichendes
Datum wird abgelehnt. Zum Ändern zuerst removeDate für das Ereignis aufrufen.
forget entfernt auch sein Datum. clear und close löschen alle Daten. Das
Datum ist ein privates Attribut und zählt separat zum bisherigen Namensbudget.

| Beispiel | Bedeutung | Pfad ab session/user/event/ |
| --- | --- | --- |
| Wann findet Premiere statt? | Bestätigtes Datum | date |
| Zeitstatus von Premiere? | vergangen, heute oder zukünftig | status |
| Wie viele Tage bis Premiere? | Ganze Kalendertage ab Bezugsdatum, heute 0, bei Vergangenheit missing | days |
| Was kommt zuerst: Casting oder Premiere? | Früheres von zwei Ereignissen | first |
| Was findet morgen statt? | Einzelner Treffer am Folgetag | relative |
| Nächstes Ereignis | Erster Termin nach dem Bezugstag | next |
| Welches Ereignis besucht Mia als nächstes? | Nur Termine mit bestätigter Teilnahme von Mia | attends/next |
| Ereignisse chronologisch | Alle Termine, gleiche Tage nach Namen in UTF-16-Reihenfolge | timeline |

Der bisherige Aufruf route ohne asOf bleibt unverändert. Beim neuen Aufruf
haben bestehende Befehle, Fakten, Regeltreffer und Enthaltungen Vorrang.
Ungültiges asOf ergibt im verbleibenden Pfad missing. Bei fehlendem Datum
in der untersuchten Ereignismenge gibt es keine Teilrangfolge. Mehrere
Treffer am selben Tag ergeben bei einer Einzelauswahl ambiguous. Auch
Vergangenheitsangaben beschreiben nur die Lage eines Termins und belegen
keine tatsächliche Durchführung. Keine automatische Modellweiterleitung
bei missing oder ambiguous.

### Lokale Prüfung

Mac ARM64 mit Swift und Kotlin/JVM im bisherigen RC.1-Testaufbau. Je Sprache
1.045 bestehende und [216 zusätzliche Prüfschritte](temporal-results.json).
Die [synthetische Prüffolge](temporal-checks/verify.py) berechnet die erwarteten
Kalenderübergänge separat mit Python datetime. Sie enthält unter anderem
Schaltjahre, Jahrhundertgrenzen, ungültige Daten, Konflikte, Rückfragen,
Sitzungstrennung, Löschung und gleichzeitige Termine. Im Protokoll trennt
~ die Timeline-Zeilen. Die beiden Testdateien mit GodaiRouter und
GodaiEntityGraph im temporären Aufbau zu dateRun und date.jar kompilieren
und verify.py im Arbeitsverzeichnis ausführen. Die mobile Abnahme steht aus.

## Abhängigkeiten und Terminfolgen · 30.12.2026

Optionaler Teil von GodaiEntityGraph für Swift und Kotlin. Eine bestätigte
Beziehung A → B mit Mindestabstand n bedeutet, dass B frühestens n Kalendertage
nach A liegen darf. Kalenderdaten allein erzeugen keine Beziehungen.
Die Simulation beantwortet bedingte Fragen unter diesen Annahmen.
Sie weist keine reale Ursache nach und prognostiziert keine Eintrittswahrscheinlichkeit.

Beispiel mit bereits bestätigten Ereignissen und Daten im selben privaten
Graphen. Der Dreh ist am 28.02.2028, der Schnitt am 02.03.2028 und die
Premiere am 05.03.2028 geplant. Der Host übernimmt jede Bedingung erst
nach Bestätigung und prüft das Ergebnis jedes einzelnen Schreibvorgangs.

```swift
let first = session.confirmDependency(prerequisite: "Dreh", dependent: "Schnitt", minimumDays: 2)
let second = session.confirmDependency(prerequisite: "Schnitt", dependent: "Premiere", minimumDays: 2)
if first && second {
    let result = session.simulateDelay(event: "Dreh", days: 3)
}
```

```kotlin
val first = session.confirmDependency("Dreh", "Schnitt", 2)
val second = session.confirmDependency("Schnitt", "Premiere", 2)
if (first && second) {
    val result = session.simulateDelay("Dreh", 3)
}
```

| Ereignis | Bestätigt | Ein Tag Drehverzug | Drei Tage Drehverzug |
| --- | --- | --- | --- |
| Dreh | 28.02.2028 | 29.02.2028 | 02.03.2028 |
| Schnitt | 02.03.2028 | 02.03.2028 | 04.03.2028 |
| Premiere | 05.03.2028 | 05.03.2028 | 06.03.2028 |

### Abfragen und Grenzen

- Der optionale Aufruf routeDependencies erkennt etwa „Was hängt von Dreh ab?“,
  „Wovon hängt Premiere ab?“ und „Was passiert, wenn sich Dreh um 3 Tage
  verzögert?“. Englische Varianten sind „What depends on Dreh?“, „What does
  Premiere depend on?“ und „What if Dreh is delayed by 3 days?“. Bisherige
  Befehle, Regeln, Fakten und Enthaltungen haben Vorrang. Unbekannte
  Formulierungen folgen dem ursprünglichen Router.
- Die Antwort enthält bestätigte direkte und indirekte Verbindungen mit
  Mindestabständen oder simulierte Termine als Alt- und Neudatum je Zeile.
  Die Pfade sind session/user/dependency/upstream, downstream oder scenario
  unter demselben Präfix. Das Szenario zeigt auch unveränderte Folgetermine.
  Ohne bekannte Nachfolger wird nur der Ausgangstermin verschoben.
- Der Graph lässt bis zu 16 Entitäten und insgesamt 24 Beziehungen zu.
  Nur Ereignisse können voneinander abhängen. Selbstbezüge, Zyklen,
  konkurrierende Abstände für dieselbe Kante und Werte außerhalb von 0 bis
  36500 Tagen werden abgelehnt. Zum Ändern zuerst removeDependency mit
  prerequisite und dependent verwenden. forget entfernt angrenzende
  Beziehungen. clear und close verwerfen alle Abhängigkeiten.
- Die Simulation akzeptiert Verzögerungen von 1 bis 36500 Tagen. Sie prüft
  die betroffenen Termine einschließlich aller weiteren Voraussetzungen.
  Bei fehlenden Daten oder Datumsüberlauf folgt missing, bei einem bereits
  widersprüchlichen Ausgangsplan ambiguous. Kein Teilplan und kein Modellaufruf.
  Ein unverbundenes Ereignis ohne Datum blockiert die Simulation nicht.
- In Abhängigkeitsreihenfolge zählt jeweils das späteste Datum aus bisherigem
  Termin und sämtlichen neu berechneten Mindestterminen. Vorhandener Puffer
  wird so zuerst genutzt. Die Berechnung ändert keine gespeicherten Termine.
  Keine Ressourcenkonflikte, Feiertage, Arbeitszeiten, alternativen
  Voraussetzungen oder automatischen Kalendereinträge.

### Lokale Reproduktion

Mac ARM64 mit Swift und Kotlin/JVM im bisherigen RC.1-Aufbau. 1261 bestehende
und [541 zusätzliche Prüfschritte](dependency-results.json) je Sprache bestanden.
Die 33 Kompressionsverläufe und 217 rekonstruierten Antworten blieben unverändert.
Die [Prüffolge](dependency-checks/verify.py) enthält unter anderem 60
Szenarien auf zwölf verzweigten Graphen mit Python-Zufallsstartwert 30122026.
Python datetime berechnet die erwarteten Termine in numerischer Knotenfolge.
Die Implementierungen bestimmen die Reihenfolge aus den bestätigten Kanten.
Für die Wiederholung im temporären Aufbau die Dateien aus dependency-checks
mit GodaiRouter und GodaiEntityGraph als dateRun bzw. date.jar kompilieren
und verify.py dort ausführen. Im Protokoll steht ~ für einen Zeilenwechsel.
Keine Geräteabnahme oder App-Integration.

## Vergleich von Terminoptionen · 30.12.2026

Die optionale Methode evaluate von GodaiEntityGraph vergleicht zwei bis acht
Alternativen im selben bestätigten Plan. Jede Alternative setzt die Verschiebung
genau eines Ereignisses um 0 bis 36500 Kalendertage an. Null steht für den
unveränderten Plan. Das Ereignis muss das Ziel selbst oder eine direkte bzw.
indirekte Voraussetzung sein. Jede Alternative startet vom selben Stand.
Die Projektionen laufen lokal unter der Sitzungssperre. Sie ändern keine
Termine und führen keine Empfehlung aus.

Beispiel mit dem oben beschriebenen Dreh, Schnitt und der Premiere in Swift

```swift
let result = session.evaluate(
    [.init(event: "Dreh", days: 2), .init(event: "Premiere", days: 1)],
    target: "Premiere", criteria: [.target, .affected])
```

Kotlin

```kotlin
val result = session.evaluate(
    listOf(GodaiEntityGraph.DelayOption("Dreh", 2), GodaiEntityGraph.DelayOption("Premiere", 1)),
    "Premiere", listOf(GodaiEntityGraph.Criterion.TARGET, GodaiEntityGraph.Criterion.AFFECTED))
```

| Alternative | Datum der Premiere | target | affected | total | peak |
| --- | --- | ---: | ---: | ---: | ---: |
| Dreh zwei Tage später | 05.03.2028 | 0 | 2 | 3 | 2 |
| Premiere einen Tag später | 06.03.2028 | 1 | 1 | 1 | 1 |

target misst die Verzögerung des Ziels in Tagen. affected zählt alle
verschobenen Termine einschließlich des Ausgangsereignisses. total summiert
die Verschiebungstage aller betroffenen Termine einschließlich Seitenzweigen.
Diese Summe ist keine Projektdauer. peak misst die größte Einzelverschiebung.
Alle vier Kriterien werden minimiert. Andere Aspekte wie Qualität, Aufwand,
Kosten, Ressourcen oder Eintrittswahrscheinlichkeit fließen nicht ein.

- Der Host wählt ein bis vier unterschiedliche Kriterien. Die optionale
  deadline ist der späteste zulässige Zieltag einschließlich dieses Tages im
  Format JJJJ-MM-TT. scores enthält die Kennzahlen, den Zieltag und eligible
  je Alternative in Eingabereihenfolge, auch bei einer Fristverletzung.
- Standardmäßig bleiben alle zulässigen Optionen übrig, für die keine
  andere bei allen gewählten Kriterien mindestens gleich gut und bei
  mindestens einem besser ist (Pareto-Vergleich). Bei prioritized = true
  entscheidet jeweils das erste abweichende Kriterium in Eingabereihenfolge.
- finalists enthält die nullbasierten Indizes der verbleibenden Optionen.
  Nur bei genau einer Option liefert recommendation deren Index. Im Beispiel
  ergibt sich tradeoff, bei Vorrang für target Index 0, bei Vorrang für
  affected Index 1. Mit deadline 2028-03-05 ist nur Index 0 zulässig.
- Bei gleichen gewählten Kennzahlen bleibt tie, bei unterschiedlichen
  nicht dominierten Ergebnissen tradeoff. Schließen die Fristen alle aus,
  lautet das Ergebnis infeasible. Die Eingabereihenfolge der Alternativen
  bricht keinen Gleichstand.
- invalid, missing, inconsistent und closed liefern weder Teilauswertung
  noch Empfehlung. Die Bedingungen des Abschnitts zur Terminsimulation gelten
  weiterhin. Datumsüberlauf zählt als missing. Für die mehrdeutigen Fälle
  bleibt die Entscheidung beim Menschen.

### Lokale Prüfung

Mac ARM64 mit Swift und Kotlin/JVM im bisherigen RC.1-Aufbau. 1802 bisherige
und [563 neue Prüfschritte](decision-results.json) pro Sprache bestanden.
206 davon rufen evaluate direkt auf, die übrigen bauen die Graphen auf oder
prüfen deren Zustand. Die [synthetische Prüffolge](decision-checks/verify.py)
enthält 180 Vergleiche auf zehn verzweigten Graphen mit Python-Zufallsstartwert
30122026. Python datetime und eine unabhängige Berechnung der Kriterienvektoren
liefern die Sollwerte. Vergleichszeilen enthalten Ergebnis, Finalisten,
Empfehlung (-1 für keine) und je Option Datum, Zulässigkeit, target,
affected, total und peak. Die 33 Kompressionsverläufe und 217 rekonstruierten
Antworten blieben unverändert. Im temporären Aufbau die Dateien aus
decision-checks mit GodaiRouter und GodaiEntityGraph als decisionRun und
decision.jar kompilieren und verify.py dort ausführen. Keine Geräteabnahme,
keine Integration in die App und keine Aussage über reale Projektentscheidungen.

## Unsicherheit und Kalibrierung der Absichtserkennung · 30.12.2026

[Swift](GodaiConfidence.swift) und [Kotlin](GodaiConfidence.kt) ergänzen
den Router um eine optionale, rein lesende Einordnung. Die bisherige
Entscheidung bleibt maßgeblich. Eine Schätzung darf keine Freigabe erteilen,
keine Enthaltung überstimmen und keinen Modellaufruf auslösen.

```swift
let request = GodaiRouter.analyzeMultiple(text)
let basis = GodaiConfidence.assess(request.analysis.decision)
let estimate = GodaiConfidence.lab.estimate(request)
```

```kotlin
val request = GodaiRouter.analyzeMultiple(text)
val basis = GodaiConfidence.assess(request.analysis.decision)
val estimate = GodaiConfidence.lab.estimate(request)
```

### Grundlage

assess akzeptiert auch einen Turn aus GodaiContext, ein Graphenergebnis
oder eine Szenarienbewertung. Quellen, Revisionen, Status und Entscheidung
bleiben beim ursprünglichen Ergebnis. Die Kategorien beschreiben dessen
Grundlage und ersetzen keine Prüfung des Inhalts.

| Kategorie | Bedeutung |
| --- | --- |
| glossary | Lokaler Glossartreffer mit Quelle und Revision |
| calculation, deduction | Rechnung bzw. regelbasierte Ableitung |
| user, history | Private Angaben und daraus abgeleitete Graphbezüge bzw. ältere Antwort |
| conditional | Simulation oder Empfehlung unter vorgegebenen Annahmen |
| unverified, command | Freier Pfad ohne inhaltlichen Nachweis bzw. Hostbefehl |
| missing, conflict, ambiguous | Fehlende Angaben, expliziter Widerspruch bzw. nicht eindeutiges Graphenergebnis |
| tie, tradeoff, infeasible | Gleichstand, Zielkonflikt bzw. keine zulässige Alternative |
| invalid, blocked, closed | Ungültige Eingabe, Sperre oder geschlossene Sitzung |

Die Klassifikation folgt den bereits vorhandenen Statuswerten. So liefert
die Einzelsimulation bei inkonsistentem Plan ambiguous, die vergleichende
Bewertung dagegen inconsistent, hier als conflict erfasst.

### Laborprofil

Die Schätzung betrifft ausschließlich die Frage, ob eine erkannte einzelne
Absicht mit der vorgegebenen Kategorie übereinstimmt. Sie sagt nichts über
die Qualität einer Antwort oder die Wahrscheinlichkeit eines Ereignisses aus.
Für freie Einzelanfragen werden vier Klassen unterstützt. Pro vorhergesagter
Klasse gilt die Laplace-Glättung (Treffer + 1) / (Anzahl + 2). Alle Eingaben
derselben Klasse erhalten denselben Wert. Die API liefert die beiden Zähler
mit. Keine numerische Schätzung für andere Kategorien, erkannte Mehrfachaufträge,
Enthaltungen oder weniger als zehn Vergleichsfälle. Zehn ist eine gewählte
Untergrenze und kein Beleg statistischer Sicherheit.

Das Profil lab ist ausdrücklich für lokale Experimente. Calibration akzeptiert
auch andere vorab geprüfte aggregierte Zähler über counts. Keine automatische
Anpassung, keine Übernahme privater Gespräche und keine Speicherung der Anfragen.
Bei Änderungen der Erkennung Profil und Prüfsatz neu bewerten.

### Reproduktion und Messgrenzen

Am Mac ARM64 mit Swift und Kotlin/JVM einschließlich der unveränderten
RC.1-Brücke liefen die 2365 bisherigen sowie 59 neue Funktionsprüfungen je
Sprache. [Prüfergebnisse und Fehlzuordnungen](confidence-results.json).
Die 33 Kompressionsverläufe und 217 rekonstruierten Antworten blieben gleich.

Im temporären Prüfaufbau GodaiRouter, GodaiEntityGraph, GodaiContext und
GodaiConfidence zusammen mit dem jeweiligen [Swift-Test](confidence-checks/main.swift)
bzw. [Kotlin-Test](confidence-checks/Exec.kt) zu confidenceRun und confidence.jar
kompilieren. Mit lokalem JAVA_HOME zuerst [fit.py](confidence-checks/fit.py)
und danach [verify.py](confidence-checks/verify.py) aus dem Arbeitsverzeichnis
aufrufen. Das [synthetische Material](confidence-checks/dataset.py) besteht
aus 59 Kalibrierungs- und 46 getrennten Prüfbeispielen ohne Textüberschneidung.
57 Kalibrierungsbeispiele erreichten eine der vier Kategorien. Je zwölf
Treffer bei 15 als Erklärung, 16 als kreativ, 13 als Übersetzung und
13 als Zusammenfassung klassifizierten Anfragen.

Im Prüfsatz erhielten 35 von 46 Anfragen einen Wert. 28 der 35 wurden
richtig zugeordnet. Die elf übrigen hatten keine Schätzung. Swift und
Kotlin lieferten identische Ergebnisse. Beispielsweise wurde „Schreibe
eine Kurzfassung der Rede.“ als kreativer Auftrag eingeordnet.

| Verfahren auf denselben 35 Beispielen | Brier-Score | Kalibrierungsfehler ECE |
| --- | ---: | ---: |
| Klassenspezifisch geglättet | 0,1556 | 0,0548 |
| Konstanter Anteil 48/57 aus der Kalibrierungsmenge | 0,1618 | 0,0421 |

Der Brier-Score ist der mittlere quadratische Fehler gegenüber richtig/falsch.
ECE mittelt die absolute Abweichung von Trefferquote und Schätzung gewichtet
nach Gruppengröße, gruppiert nach identischem Schätzwert. Bei beiden Maßen
sind kleinere Werte besser. Das Ergebnis ist gemischt. Kleine, teils
schablonenartige Beispiele mit manuell gesetzten Kategorien belegen keine
Verbesserung im Alltag. Keine öffentliche Freigabe oder Geräteabnahme.

## Optionale Klärung mehrdeutiger Aufträge · 30.12.2026

[Swift](GodaiClarifier.swift) und [Kotlin](GodaiClarifier.kt) ergänzen den
Router um eine flüchtige Sitzung je privatem Gespräch. Der Host ruft begin
mit den bisherigen Router-Freigaben auf. Die Sprache der Rückfrage wird
vom Host gewählt. Deutsche und englische Eingabemuster sind in beiden
Modi verfügbar.

```swift
let session = GodaiClarifier()
let result = session.begin("Fasse das zusammen oder übersetze es.", language: .de)
if case .ask(let prompt) = result {
    // Nach einer tatsächlichen Nutzerauswahl mit demselben Prompt
    let next = session.reply(prompt, answer: userChoice)
}
```

```kotlin
val session = GodaiClarifier()
val result = session.begin("Summarize or translate this.", GodaiClarifier.Language.EN)
if (result is GodaiClarifier.Result.Ask) {
    val next = session.reply(result.prompt, userChoice)
}
```

| Ergebnis | Bedeutung für den Host |
| --- | --- |
| routed | Unveränderte Mehrfachanalyse. Die ursprüngliche Entscheidung bleibt maßgeblich. |
| selected | Absicht und unveränderter Originaltext. Nur die gewählte Absicht weiterverarbeiten. Keine automatische Ausführung, kein neuer Werkzeugzugriff. |
| ask | question und nummerierte labels anzeigen. Bis zur Auswahl keine Aufgabe starten. |
| cancelled, stale, closed | Ohne Ausführung beenden. |

Die Klärung wird nur für den freien Standardpfad ohne erkannte Schrittfolge
aktiv. Ausgewählte Formulierungen für Kurzfassungen, Übersetzungen und
Rechenfragen erhalten direkt eine präzisere Absicht. selected mit calculation
liefert keine berechnete Zahl. Für eine Auswahl zwischen zwei Tätigkeiten,
eine mögliche Erwähnung eines Wortes oder einen vagen Bearbeitungsauftrag
gibt es unterschiedliche Fragen. Angebote zur Textbearbeitung sind eine
begrenzte Auswahl. Eine andere Aufgabe muss neu formuliert werden.

reply akzeptiert nur den aktuellen Prompt derselben Sitzung, eine angebotene
Nummer ab 1 oder unterstützte Antwortwörter. „Nur das Wort“ und Ablehnungen
wie „keine davon“ beenden die Anfrage. Eine unbekannte Antwort führt zu
genau einer vereinfachten Rückfrage mit neuem Prompt. Die zweite unklare
Antwort beendet den Vorgang. Eingaben mit NUL oder über 96 UTF-8-Bytes
brechen die Auswahl ab. Befehle in Antworten werden nicht ausgeführt.
Für eine neue Anfrage begin verwenden. clear verwirft den offenen Vorgang.
Beim Wechsel von Gespräch, Konto oder Modus close aufrufen und eigene
Referenzen freigeben. Keine Speicherung auf Datenträgern, Modellaufrufe
oder automatische Anpassung des Kalibrierungsprofils.

### Prüfung auf macOS ARM64

Je Sprache bestanden die 2424 bisherigen und [188 neuen Prüfschritte](clarification-results.json).
Die 33 Kompressionsverläufe und 217 wiederhergestellten Antworten blieben
gleich. Der erste Lauf fand eine fehlende Behandlung von „neither“ bei
einer vagen Anfrage. Nach Korrektur wurden die Ablehnungen separat geprüft.

Beim [Wiederholungslauf](clarification-replay.json) der 46 bekannten
Kalibrierungsprüfbeispiele korrigierte die optionale Schicht vier
Zuordnungen und fragte dreimal nach. Die übrigen 39 Ergebnisse folgten
dem bisherigen Pfad. Die sieben Fehler waren bei der Entwicklung bekannt.
Dies ist eine Regressionsprüfung. Es gibt keine neue unabhängige Messung
der Genauigkeit oder des Nutzens der Rückfragen. Die Konfidenzwerte des
alten Profils dürfen nicht auf korrigierte Absichten übertragen werden.

Im temporären RC.1-Aufbau jeweils GodaiRouter, GodaiClarifier und die
Testdatei aus clarification-checks zu clarifierRun und clarifier.jar
kompilieren. Danach [verify.py](clarification-checks/verify.py) und
[replay.py](clarification-checks/replay.py) aus dem Arbeitsverzeichnis
aufrufen. Beide Skripte vergleichen Swift mit Kotlin/JVM. Keine Geräteabnahme
oder App-Integration.

## Mehrstufige Gespräche mit GodaiDialogue (2026-12-30)

Optionale lokale Steuerung für Swift und Kotlin nach RC.1. Pro privatem
Gespräch eine Instanz anlegen. Der Host entscheidet explizit zwischen einer
neuen Anfrage mit `begin` und einer Antwort auf den aktuellen Prompt mit
`reply`. Die Sprache de oder en bestimmt die Rückfrage.

| Phase | Bedeutung und nächster Schritt |
| --- | --- |
| idle | Bereit für eine neue Anfrage. Bei terminal die Enthaltung respektieren oder den Befehl an den bisherigen lokalen Pfad übergeben. |
| asking | Prompt anzeigen. Für die Antwort genau dieses Objekt an reply übergeben. Bei erneuter Rückfrage den Prompt ersetzen. |
| awaiting | Bei ready zuerst work.turn.decision auswerten. Nur standard erlaubt lokale Generierung. Nach Erfolg finish aufrufen, bei Abbruch cancel mit demselben Work-Objekt. |
| closed | Endzustand. Beim Wechsel von Konto, Modus oder Gespräch close aufrufen und eigene Referenzen freigeben. |

Beispiel mit synthetischen Daten aus dem Testlauf

1. `begin("Bearbeite diesen Text.", …)` liefert eine Rückfrage.
2. `reply` mit „2“ wählt Übersetzen. Der Originalauftrag bleibt erhalten.
   Der Host muss Text und Zielsprache bei Bedarf separat erfragen.
3. Der Host liefert über `finish` die lokale Antwort „Ergebnis 🌙“.
4. Bei „Erkläre das.“ verweist `work.turn.reference` auf diese Antwort.
   Die Nummer „2“ und die Rückfrage belegen keinen Platz im Verlauf.

Die Liste `work.intents` beschreibt bei standard die ausgewählte Absicht
oder die erkannte Reihenfolge. Eine Schrittfolge hat einen gemeinsamen
Abschluss. Für fact und rule gilt ausschließlich die belegte Antwort aus
der Entscheidung. Hier finish ohne Antworttext aufrufen. Ein ungültiger
Abschluss verbraucht den Auftrag und liefert false. Alte oder fremde
Objekte werden abgewiesen. begin ersetzt offene Vorgänge. Laufende externe
Arbeit des Hosts muss dieser selbst stoppen und verspätete Ergebnisse
verwerfen. Die Phase dient der Anzeige. Maßgeblich für den Abschluss ist
der Rückgabewert von finish.

Der komprimierte GodaiContext hält bis zu acht kurze Antworten im RAM
mit 384 Byte Nutzlast nach Kompression. Die bisherigen festen Bezugsmuster
gelten weiter. Eine abgebrochene Rückfrage lässt den letzten gültigen
Bezug bestehen. Nach abgebrochener Bearbeitung fehlt der direkte Bezug bis
zum nächsten erfolgreichen Abschluss. clear leert die Sitzung. Keine
Persistenz, Modellaufrufe, automatische Ausführung oder App-Anbindung.

### Lokale Prüfung

Im temporären RC.1-Aufbau GodaiRouter, GodaiContext, GodaiClarifier und
GodaiDialogue mit dialogue-checks/main.swift bzw. dialogue-checks/Exec.kt
zu dialogueRun bzw. dialogue.jar kompilieren. Im Arbeitsverzeichnis
`python3 dialogue-checks/verify.py` ausführen. Das Skript vergleicht Phase
und Ergebnis jedes Schritts mit dem Sollwert und zwischen beiden Sprachen.

Auf macOS ARM64 bestanden in Swift und Kotlin/JVM je [148 neue
Prüfschritte](dialogue-results.json), darunter 32 konkurrierende
Abschlussversuche mit genau einem Erfolg. Die bisherigen 2612 Prüfschritte
je Sprache wurden mit den vorhandenen lokalen Prüfprogrammen wiederholt.
Die Zahlen zählen Zustandsübergänge und Einzelprüfungen. Sie messen keine
allgemeine Dialogqualität. Eine Prüfung auf Mobilgeräten steht aus.

## Kontextbezüge mit GodaiCoreference (2026-12-30)

Optionales Modul nach RC.1 in [Swift](GodaiCoreference.swift) und
[Kotlin](GodaiCoreference.kt). Eine private Instanz besitzt ihren eigenen
GodaiEntityGraph. Der Host ruft route vor der normalen Dialogverarbeitung
auf. Nur bei routed mit standard darf der Originaltext zum freien lokalen
Dialog weitergehen. Befehle, Regeln, Fakten und Enthaltungen behalten
Vorrang. Keine automatische Kopplung an GodaiDialogue oder die App.

1. Mit suggest eine Aussage vorlegen und nur nach ausdrücklicher Bestätigung
   das aktuelle Proposal an confirm übergeben. Neue Eingaben verwerfen
   offene Vorschläge. Eine erfolgreiche Bestätigung fokussiert die beiden
   Endpunkte der Beziehung oder das einzelne bestätigte Objekt.
2. Nach bestätigtem „Mia arbeitet bei Nova Studio“ und „Nova Studio hat
   seinen Sitz in Köln“ beantwortet route die Frage „Wo arbeitet Mia?“
   mit Nova Studio. „Wo hat diese Firma ihren Sitz?“ ergibt Köln über
   session/user/base. Die Pfade bezeichnen Sitzungsangaben des Nutzers.
3. Mit select kann der Host die aktuell besprochenen bestätigten Namen
   ausdrücklich setzen. Bei Mia und Tom liefert „Wo arbeitet sie?“ ein
   ask mit beiden Namen. Die Auswahl über choose benötigt das originale
   Choice-Objekt und einen angebotenen Namen. Alte, fremde oder bereits
   benutzte Objekte ergeben stale. Keine Geschlechtsableitung aus Namen.
4. Bei fehlendem Bezug oder Beleg liefert der Graph missing, bei mehreren
   passenden Beziehungszielen ambiguous. Beide Fälle ohne Generierung
   beenden. Nach einer erfolgreichen Auflösung bleiben nur Ausgangsobjekt
   und Ergebnis im Fokus. Ein Themenwechsel über eine freie Anfrage setzt
   den Fokus zurück. forget entfernt einen Namen und seine Beziehungen.
   clear leert die Sitzung, close beendet sie dauerhaft. Bei einem Wechsel
   von Konto, Modus oder Gespräch close aufrufen und Hostreferenzen lösen.

Unterstützt werden feste deutsche und englische Frageformen zu Arbeitgeber,
Firmensitz, Beschäftigten, Besitz, Eigentümern, besuchten Ereignissen,
Teilnehmenden und Veranstaltungsort. Der Bezug ergibt sich aus dem
erwarteten Typ im aktuellen Fokus. Freie Texte, Pluralbezüge und mehrere
mögliche Bedeutungen einer Formulierung werden nicht allgemein analysiert.
Keine Persistenz, Modellaufrufe oder Übernahme aus privaten Chatverläufen.

### Lokale Prüfung auf macOS ARM64

Im temporären RC.1-Aufbau GodaiRouter, GodaiEntityGraph, GodaiCoreference
und die jeweilige Testdatei aus coreference-checks zu coreferenceRun und
coreference.jar kompilieren. Anschließend im Arbeitsverzeichnis
`python3 coreference-checks/verify.py` ausführen. Die synthetischen
Dialogfolgen prüfen Ergebnis, Quellenpfad und Sitzungsgrenzen.

Der erste Lauf erreichte je 172 von 173 Schritten. Nach Korrektur des
Dativs bei „bei dieser Firma“ und Ergänzung zweier Fragevarianten bestanden
[177 von 177 Schritten](coreference-results.json) mit identischen Ausgaben
in Swift und Kotlin/JVM. Die vorhandenen lokalen Prüfprogramme bestanden
erneut 2760 Schritte je Sprache. Keine Messung allgemeiner Sprachgenauigkeit
und keine Geräteabnahme.

## Themenverwaltung mit GodaiTopics (2026-12-30)

Das optionale Modul in [Swift](GodaiTopics.swift) und [Kotlin](GodaiTopics.kt)
kapselt je Thema einen GodaiDialogue und eine GodaiCoreference mit eigenem
Bestand bestätigter Beziehungen. Es gibt keine automatische Anbindung an
SKYDOWN oder RC.1. Die Steuerung erkennt explizite, eigenständige
Formulierungen in Deutsch und Englisch. Sie klassifiziert keine freien
Gespräche nach Inhalt.

| Eingabe an begin | Wirkung |
| --- | --- |
| Neues Thema: Drehbuch / New topic: Script | Leeres Thema anlegen und aktivieren |
| Zurück zu Drehbuch / Back to Script | Bestehendes Thema wieder aufnehmen |
| Wechsle zu Musik / Switch to Music | Bestehendes Thema aktivieren |
| Vorheriges Thema / Previous topic | Zwischen den letzten beiden wechseln, ohne aktive Auswahl das zuletzt aktive Thema wählen |

Die Sitzung startet ohne Thema. Der Host zeigt bei blocked die verfügbaren
Namen über names an, das jüngste Thema zuerst. current ist die aktive
Auswahl. Unbekannte, doppelte, ungültige oder überzählige Ziele heben die
Auswahl auf und erhalten die gespeicherten Themen. Es gibt keine unscharfe
Namenssuche. Leerraum wird vereinheitlicht und ein abschließendes Satzzeichen
(. ! ?) toleriert. Der Vergleich ignoriert Großschreibung. Namen haben
höchstens 48 UTF-8-Bytes und erlauben A–Z, a–z, deutsche Umlaute, ß,
Ziffern sowie nach dem ersten Zeichen Leerzeichen und Bindestriche.

### Einbindung

- Eine Instanz pro privatem Gespräch verwenden. Die vier Plätze sind eine
  lokale Entwurfsentscheidung. Es gibt keine automatische Verdrängung.
  Jedes Thema hat sein eigenes Limit von acht kurzen Dialogantworten
  und 384 Byte komprimierter Nutzlast sowie den separaten Graphen mit
  höchstens 16 Entitäten. Dem Modell nur den aktiven Bezug übergeben.
- Bei switched ist der Wechsel abgeschlossen. Bei blocked keine Antwort
  generieren. Explizite Befehle und Enthaltungen bleiben auch ohne aktives
  Thema als terminal verfügbar. Im aktiven Thema gelten die bisherigen
  Regeln von GodaiDialogue inklusive reply, finish und cancel.
- Für Beziehungen im aktiven Thema suggest und erst nach ausdrücklicher
  Freigabe confirm verwenden. Mit selectEntities den Fokus setzen und
  Rückfragen zur Person oder Sache mit choose beantworten. Graphantworten
  behalten ihren Quellenpfad. „Wo arbeitet sie?“ nutzt den Entitätsfokus,
  „Erkläre das“ die letzte abgeschlossene Dialogantwort. Graphantworten
  belegen keinen Dialogplatz.
- Ein neuer Auftrag oder Wechsel verwirft offene Aufträge, Rückfragen und
  unbestätigte Vorschläge. Alte Objekte bleiben auch nach der Rückkehr
  ungültig. Laufende Arbeit im Host separat stoppen. forget löscht ein
  benanntes Thema, clear alle Themen. Bei Konto- oder Moduswechsel close
  aufrufen und eigene Referenzen freigeben. Keine Persistenz, Telemetrie
  oder Modellaufrufe.

### Lokale Prüfung

Im temporären RC.1-Aufbau GodaiRouter, GodaiContext, GodaiClarifier,
GodaiDialogue, GodaiEntityGraph, GodaiCoreference und GodaiTopics mit
tracking-checks/main.swift bzw. tracking-checks/Exec.kt zu trackingRun
und tracking.jar kompilieren. Danach im Arbeitsverzeichnis
`python3 tracking-checks/verify.py` ausführen. Die synthetischen
Dialogfolgen vergleichen das aktive Thema und das Ergebnis jedes Schritts
mit dem Sollwert und zwischen Swift und Kotlin/JVM.

Auf macOS ARM64 bestanden je Sprache [142 neue Prüfschritte](tracking-results.json).
Die bisherigen lokalen Prüfprogramme bestanden erneut 2937 Schritte je
Sprache. Zusätzlich wurden 33 Kompressionsverläufe mit 217 rekonstruierten
Antworten geprüft. Keine Geräteabnahme oder Messung freier Themenerkennung.

## Automatische Themenwechsel (2026-12-30)

Die optionale Methode `GodaiTopics.beginAutomatic` in [Swift](GodaiTopics.swift)
und [Kotlin](GodaiTopics.kt) prüft die Eingabe und verarbeitet sie innerhalb
derselben Sperre im gewählten Thema. Der Host verwendet die bisherigen
Step-Ergebnisse. Ein automatischer Wechsel liefert direkt das Ergebnis
der ursprünglichen Anfrage. Für die Themenanzeige dient current. Die
Anfrage nur einmal übergeben. Für rein manuelle Steuerung bleibt begin
verfügbar. Explizite Steuerbefehle behalten Vorrang. Nur der freie
Standardpfad kommt für die Erkennung infrage.

Die Heuristik arbeitet ausschließlich mit den bereits angelegten Themen.

- Eine direkte Frage wie „Wie läuft Bühne 2?“ kann einen eigenen Themennamen
  treffen. Dafür muss der Name nach einer unterstützten Einleitung und
  gegebenenfalls einem Artikel den ganzen Rest der Eingabe bilden.
- Für Musik, Drehbuch, Kamera und Schnitt gibt es deutsche und englische
  Wortlisten mit alternativen Themenbezeichnungen. Bei einer passenden
  Frage oder Aufforderung reichen zwei verschiedene Fachwörter aus.
  „Wie passen Melodie und Rhythmus zusammen?“ kann so von Drehbuch zu
  Musik wechseln, ohne dass der Themenname vorkommt.
- Ein schwacher Hinweis auf ein zweites Thema verhindert den Wechsel.
  Treffen mehrere starke Kandidaten zu, wird die aktive Auswahl aufgehoben.
  Der Host erhält blocked mit select und kann names zur Auswahl anbieten.
  Einzeln erwähnte Schlagwörter, Zitate, bestimmte Verneinungen und
  Alternativen lösen keinen Wechsel aus. Die normale Verarbeitung der
  Eingabe im aktuellen Thema bleibt dann bestehen.
- Bei der Erkennung gelten maximal 384 UTF-8-Bytes und ein eingeschränkter
  Zeichensatz. Die Regeln erkennen weder beliebige Umschreibungen noch
  jede Verneinung oder Mehrdeutigkeit. Neue Themen werden nur explizit
  angelegt. Keine Modellaufrufe, Speicherung auf Datenträgern oder
  automatische Aktivierung in der App.

### Lokale Prüfung

Den oben beschriebenen Aufbau für trackingRun und tracking.jar mit den
aktualisierten Dateien aus tracking-checks kompilieren. Danach sowohl
`python3 tracking-checks/verify.py` als auch
`python3 automatic-checks/verify.py` ausführen. Die synthetischen Fälle
vergleichen pro Schritt den aktuellen Namen und das Ergebnis mit den
Sollwerten sowie zwischen Swift und Kotlin/JVM.

Im ersten Lauf waren je Sprache 107 von 110 Gesamtergebnissen korrekt.
Die Themenwahl stimmte in allen Fällen. Bei drei englischen Erklärungsfragen
war die erwartete Absicht im Test falsch. Nach Anpassung der Erwartungen
und zwei zusätzlichen Kontrollen des manuellen Einstiegs bestanden auf
macOS ARM64 [112 von 112 neuen Prüfschritten](automatic-results.json)
je Sprache. Auch die 3079 früheren Schritte je Sprache bestanden erneut.
Keine Geräteabnahme oder unabhängige Messung der Erkennungsgenauigkeit.

## Semantische Themenprofile (2026-12-30)

Die optionale Methode `GodaiTopics.beginSemantic` ergänzt beginAutomatic
um lokale Profile für beliebige bereits angelegte Themen. Die bisherigen
Einstiege begin und beginAutomatic bleiben unverändert nutzbar. Es gibt
keine automatische Profilerstellung aus dem Chat oder Übertragung an
andere Sitzungen. Ein Host darf nur ausdrücklich freigegebene lokale
Begriffsgruppen oder Themenvektoren hinterlegen.

Beispiel für ein schon angelegtes Thema namens Nordlicht in Swift

```swift
let accepted = topics.setProfile("Nordlicht", concepts: [
    ["rosen", "blumen", "flowers"], ["wasser", "gießen", "watering"]
])
if accepted {
    let step = topics.beginSemantic("Brauchen die Blumen Wasser?", language: .de)
    // Das Ergebnis wie einen normalen GodaiTopics.Step behandeln.
}
```

Entsprechender Aufruf in Kotlin

```kotlin
val accepted = topics.setProfile("Nordlicht", concepts = listOf(
    listOf("rosen", "blumen", "flowers"), listOf("wasser", "gießen", "watering")
))
if (accepted) {
    val step = topics.beginSemantic("Brauchen die Blumen Wasser?", GodaiClarifier.Language.DE)
}
```

Zwei verschiedene Gruppen müssen im Text vorkommen. „Rosen und Blumen“
zählt einmal. Das Profil erlaubt 2 bis 12 Gruppen mit jeweils 1 bis 8
eindeutigen Einzelwörtern bis 48 UTF-8-Bytes. Formen und Übersetzungen
müssen explizit enthalten sein. Ein ungültiges Profil lässt das bisherige
Profil bestehen. forget, clear und close entfernen die jeweiligen Profile.

Optional nehmen setProfile und beginSemantic die Parameter space und
vector entgegen. Der Host liefert einen lokal berechneten Themenvektor
und für die Anfrage einen passenden Textvektor. space bezeichnet Modell,
Version und Vorverarbeitung. Nur gleiche Kennungen und Dimensionen von
2 bis 4096 werden verglichen. Die Kosinusähnlichkeit muss mindestens 0,80
erreichen. Liegt ein weiterer Treffer weniger als 0,10 unter dem besten
Wert, wird eine Auswahl verlangt. Diese Schwellen sind Entwurfswerte.
Ungültige Anfragevektoren werden ignoriert. Begriffsgruppen und die
bisherige automatische Erkennung bleiben verfügbar. Bei konkurrierenden
Zielen liefert der Router blocked mit select. Befehle und strenge
Entscheidungen haben Vorrang. Die Profilsuche ist auf 384 UTF-8-Bytes
begrenzt und überspringt ausgewählte Folgefragen und Verneinungen.

### Prüfstand auf macOS ARM64

Mit dem aktualisierten tracking-checks-Aufbau trackingRun und tracking.jar
kompilieren. Danach `python3 meaning-checks/verify.py` ausführen. Die
121 neuen Schritte bestanden in Swift und Kotlin/JVM.
Auch die 3191 früheren Schritte bestanden je Sprache. Im ersten Lauf
lenkte ein hoher Vektorwert „Erkläre das“ um. Nach Korrektur wurden
weitere Bezugsmuster geprüft. Ein irrtümlich als ungültig eingestufter
Vektor mit einer kleinen Einzelkomponente ist jetzt ein Positivfall.

Der Test nutzt synthetische Vektoren. Er prüft die Auswahl und die
Sitzungsgrenzen. Das SDK enthält hier keinen Textencoder. Allgemeines
Verstehen unbekannter Umschreibungen, Modellgüte und mobile Abnahme
sind offen. Keine App-Integration oder Änderungen am RC.1.

## Lokaler Textencoder für Themen (2026-12-30)

Historischer Stand V2. Der aktuelle Stand und die Reproduktion stehen im Abschnitt zu V3 am Ende dieser Datei.

Das optionale Modell `godai-de-en-topic24-v2` ist in
[Swift](GodaiLocalEmbedding.swift) und [Kotlin](GodaiLocalEmbedding.kt)
eingebettet. Es benötigt zur Laufzeit weder Dateien noch Netzwerk,
Schlüssel oder Python. Ein Host bindet zusätzlich GodaiLocalEmbedding
und GodaiEmbeddingWeights der jeweiligen Sprache ein. In Kotlin sind
die beiden Erweiterungsfunktionen aus dem Paket de.skydown.godai.sdk.routing
zu importieren. Die App und RC.1 verwenden diese Erweiterung bislang nicht.

Für ein bereits angelegtes Thema in Swift

```swift
if topics.setEmbeddedProfile("Nordlicht", description: "Garten Pflanzen") {
    let step = topics.beginEmbedded("Do roses need water?", language: .en)
}
```

In Kotlin

```kotlin
if (topics.setEmbeddedProfile("Nordlicht", "Garten Pflanzen")) {
    val step = topics.beginEmbedded("Do roses need water?", GodaiClarifier.Language.EN)
}
```

Die Beschreibung ist eine explizite Vorgabe. Ein erfolgreich gesetztes
Profil ersetzt das frühere Profil einschließlich der optionalen
Begriffsgruppen. Der Encoder speichert keine Eingabetexte. Er summiert
die Vektoren verschiedener bekannter Wörter und normiert die Summe.
Wortreihenfolge und Häufigkeit gehen dabei verloren. Mindestens zwei
bekannte Wörter müssen zueinander passen. Die paarweisen Skalarprodukte
geteilt durch 127² müssen mindestens 0,5 betragen. Bei schwacher oder
gemischter Evidenz, NUL oder über 384 UTF-8-Bytes liefert encode keinen
Vektor. Ein Profilwechsel scheitert dann ohne Überschreiben. Für Anfragen
läuft beginSemantic ohne Vektor weiter. Die bisherigen Regeln für
Befehle, Enthaltungen, Folgefragen und mehrdeutige Treffer gelten weiter.

### Training und Reproduktion

Der [eigens erstellte Korpus](generalization-checks/v2/corpus.txt) enthält 384
kurze deutsche und englische Wortgruppen zu 32 Themen. Keine Chats,
externen Datensätze oder vorhandenen Qwen-Gewichte flossen ein.
Das [Trainingsskript](generalization-checks/v2/train.py) optimiert eine lineare
Projektion aus 1112 Wörtern auf 24 Dimensionen und einen Softmax-Klassifikator
in 600 Schritten anhand von Wortgruppen und Einzelwörtern. Es verwirft den
Klassifikator und quantisiert normierte Zeilen auf vorzeichenbehaftete
8-Bit-Werte. Die generierten Quelldateien speichern die Zahlen als Text.

Für eine Reproduktion train.py und corpus.txt in ein temporäres
Unterverzeichnis embedding-checks legen. Vom temporären Arbeitsverzeichnis
aus `VECLIB_MAXIMUM_THREADS=1 python3 embedding-checks/train.py` ausführen.
Die beiden generierten GodaiEmbeddingWeights-Dateien werden im
Arbeitsverzeichnis überschrieben. Auf macOS ARM64 mit NumPy 2.0.2 und
Startwert 42 erzeugte der zweite Lauf bytegleiche Dateien.

### Prüfung und Grenzen

Im temporären RC.1-Aufbau die Quellen der Themenverwaltung, die beiden
neuen Modelldateien je Sprache und embedding-checks/main.swift bzw.
embedding-checks/Exec.kt zu embeddingRun und embedding.jar kompilieren.
`python3 embedding-checks/verify.py` vergleicht beide Laufzeiten und
berechnet alle 384 Trainingsbeispiele in Python nach. Die Gewichte sind
in drei Textblöcke pro Sprache aufgeteilt, damit jeder Block in eine
JVM-Zeichenkettenkonstante passt. Nur Vektoren desselben Modellstands
sind vergleichbar. Alte v1-Profile bei Bedarf aus den freigegebenen
Beschreibungen neu erstellen. Die Methoden und das Limit von vier
aktiven Themen pro Sitzung bleiben unverändert.

### Erweiterung von v1 auf v2 am 30.12.2026

Alle 285 bisherigen Wörter behalten ihre Themenzuordnung. 827 weitere
Wörter ergänzen die bisherigen Bereiche und 16 neue Gebiete. Diese
umfassen Regie, Casting, Drehorte, Drehplanung, Kostüm, Animation,
visuelle Effekte, Filmvertrieb, Softwareentwicklung, Design, Kochen,
Laufen, Wandern, Sprachen, Holzbearbeitung und Schach.

Die 986 Embedding-Prüfschritte je Sprache
enthalten die 293 bisherigen Eingaben mit ihren Sollwerten. Dazu kommen
3314 weitere Routerprüfungen einschließlich der [123 Prüfungen der
semantischen Profile](meaning-results.json). Auf macOS ARM64 bestanden
damit je 4300 Schritte in Swift und Kotlin/JVM.

| Entwicklungsfragen | Richtige erste Wahl unter 32 Profilen |
| --- | ---: |
| Frühere Fragen zu den bisherigen Themen | 32/32 |
| Zusätzliche Fragen zu den bisherigen Themen | 32/32 |
| Fragen zu neuen Themen | 64/64 |

Für den Vergleich wurden die Vektoren aller 32 Beschreibungen separat
ausgewertet. Der Router selbst wurde in Gruppen zu vier Themen geprüft.
Für jeden Treffer verlangt der Test eine Kosinusähnlichkeit ab 0,80 und
mindestens 0,10 Abstand zum nächsten Kandidaten. Weitere Prüfungen
umfassen gemischte Themen, unbekannte Wörter und Sitzungswechsel.

Während der Entwicklung führten „hat“, „suit“ und „suits“ zu falschen
Themenhinweisen. Eindeutigere Kleidungsbegriffe und weitere Wortformen
korrigierten die betroffenen Beispiele. In „gibt es“ blockiert „es“ die
Profilsuche jetzt nicht mehr. Die Rückverweise „Wem gehört es?“ und
„Wo findet es statt?“ wurden zusätzlich getestet.

Die Fragen verwenden bekannte Wörter und wurden bei der Entwicklung
berücksichtigt. Die Ergebnisse sind keine unabhängige Messung der
Genauigkeit bei freien Gesprächen. Unbekannte Beugungen, mehrdeutige
Begriffe und andere Fachgebiete bleiben Grenzen. Eine Prüfung auf
Mobilgeräten steht aus.

## Erste Prüfung mit neuen Fragen für topic24-v2 (2026-12-30)

Das bestehende Modell, seine 32 Profilbeschreibungen und die Schwellen
blieben unverändert. Die [160 neuen Fragen](holdout-checks/questions.txt)
wurden mit Sollthemen vor dem ersten Lauf festgelegt. Die ersten 32 Zeilen
enthalten je Thema eine direkte und eine indirekte Frage auf Deutsch,
dann auf Englisch. Die letzten acht Zeilen prüfen fachfremde und gemischte
Inhalte. Die Zuordnung zu direkt und indirekt erfolgte beim Schreiben.
Die Fragen wurden eigens für diesen Test mit Kenntnis des Wortschatzes
formuliert. Sie stammen aus keiner unabhängigen Nutzerstichprobe.
Nach diesem Lauf sind sie bekannte Regressionsfälle.

[Prüfprogramm](holdout-checks/verify.py) und [Einzelergebnisse](holdout-results.json)
unterscheiden zwei Messungen. Für das Modell wurden echte Vektoren beider
Laufzeiten mit den 32 unveränderten Profilen aus embedding-results.json
verglichen. Erforderlich waren mindestens 0,80 Kosinusähnlichkeit und
0,10 Vorsprung. Für den Router wurde jede Fachfrage separat mit vier
neutral benannten Themen aus der bisherigen Gruppierung gestartet.
Anfangs war immer ein anderes Thema aktiv. Gemessen wurde das aktive
Thema nach beginEmbedded. Ein ausbleibender Wechsel zählt als nicht
erkannt. Der Versuch misst keine Antwortqualität.

| Fragentyp | Modell richtig | Modell ohne Treffer | Router im Zielthema |
| --- | ---: | ---: | ---: |
| Direkt | 62/64 | 2 | 58/64 |
| Indirekt | 2/64 | 62 | 2/64 |
| Zusammen | 64/128 | 64 | 60/128 |
| Deutsch | 33/64 | 31 | 30/64 |
| Englisch | 31/64 | 33 | 30/64 |

In den 128 Fachfragen gab es keine falsche aktive Neuwahl. Die 64
fehlenden Modelltreffer bestanden aus 58 Fragen mit weniger als zwei
verschiedenen bekannten Wörtern und sechs mit Wörtern aus mehreren
Bereichen. Beispiel „background noise“ kombiniert Casting und Ton.
Die Routerfilter für „ohne“, „oder“ und „without“ unterbanden vier
passende Wechsel. Bei den separaten Kontrollfragen enthielt sich das
Modell bei 16/16 gemischten und 14/16 fachfremden Fragen. Zwei
Reklamationsfragen mit Kleidungsbegriffen landeten im Bereich Kostüm.
Die Ergebnisse lassen sich wegen der bewusst gewählten Zusammensetzung
nicht auf den gesamten Alltagsgebrauch hochrechnen.

Zur Wiederholung den temporären lokalen RC.1-Prüfaufbau der Embedding-Tests
verwenden. Statt der dortigen Testtreiber holdout-checks/main.swift und
holdout-checks/Exec.kt als holdoutRun bzw. holdout.jar kompilieren.
Die Verzeichnisstruktur mit embedding-checks/corpus.txt und
embedding-results.json beibehalten. Im temporären Arbeitsverzeichnis
`python3 holdout-checks/verify.py` ausführen. Der Test prüft die Prüfsumme
der Fragen und schließt identische normalisierte Eingaben aus Trainingskorpus
und früherem Embedding-Protokoll aus. Auf macOS ARM64 waren alle
Vektorkoordinaten und Themenzustände von Swift und Kotlin/JVM gleich.
Der Wiederholungslauf ergab ein bytegleiches Protokoll. Keine Geräteabnahme.

## Semantic Generalization mit topic24-v3 (2026-12-30)

Die aktive Version in [Swift](GodaiLocalEmbedding.swift) und
[Kotlin](GodaiLocalEmbedding.kt) ist `godai-de-en-topic24-v3`.
setEmbeddedProfile und beginEmbedded behalten ihre Signaturen.
Profile aus V2 müssen aus den freigegebenen Beschreibungen neu erzeugt
werden. Nur die Forschungsversion im SDK wurde geändert.

Das [Trainingsskript](embedding-checks/train.py) verwendet 800 Schritte
und den [erweiterten Korpus](embedding-checks/corpus.txt) mit 576
Beispielgruppen, 1773 Wörtern und 32 Themen. Die früheren Testfragen
haben die Auswahl der Umschreibungen beeinflusst. Das Modell verarbeitet
keine privaten Chats für das Training. Die Reproduktion mit NumPy 2.0.2
und Startwert 42 ergab bytegleiche Tabellen.

- Nach Kleinschreibung und NFC-Normalisierung kommen zuerst exakte Wörter
  und danach einfache deutsche und englische Endungsregeln zum Einsatz.
- Für unbekannte Wörter mit 5 bis 40 Zeichen werden Vierergruppen mit
  Wortgrenzen gebildet. Mindestens drei gemeinsame Gruppen und ein
  Dice-Koeffizient ab 0,62 sind erforderlich. Die Vektoren passender
  Nachbarn werden nach gemeinsamer Gruppenzahl gemittelt. Die Wortteile
  verwenden damit gelernte Wortvektoren, ohne eigene trainierte Tabelle.
- Abgeleitete und ausgewählte mehrdeutige Wörter brauchen ein zweites
  passendes Wort. Mehrfachformen desselben Eintrags zählen einmal.
  Bestimmte Reklamationsbegriffe unterdrücken den Vektor. Bei fehlender
  Evidenz bleiben die bisherigen lokalen Routerregeln verfügbar.
- Es gelten weiter 384 UTF-8-Bytes und 24 Dimensionen. Das Verfahren
  berücksichtigt keine allgemeine Satzstruktur. Verwechslungen durch
  Mehrdeutigkeit oder Wortähnlichkeit bleiben möglich.

### Vergleich mit neuen Fragen

[Fragen](generalization-checks/questions.txt) und [Modellprüfsummen](generalization-checks/model.sha256)
standen vor dem ersten Vergleich fest. Der Test schließt normalisierte
Duplikate aus Training, Embedding-Prüfung und alter Fragensammlung aus.
Die Beispiele wurden für dieses Projekt mit Kenntnis des Modells formuliert.
Sie sind keine unabhängige Stichprobe echter Nutzeranfragen. Das
[Prüfprogramm](generalization-checks/verify.py) nimmt für beide Versionen
dieselben 32 Profile, mindestens 0,80 Kosinusähnlichkeit und 0,10 Vorsprung.
Der Router beginnt je Fachfrage in einem anderen Thema aus einer Gruppe
von vier neutral benannten Profilen.

| Neue Fragen | [V2](generalization-v2.json) | [V3](generalization-v3.json) |
| --- | ---: | ---: |
| Direkt richtig | 59/64 | 58/64 |
| Indirekt richtig | 0/64 | 19/64 |
| Deutsch richtig | 30/64 | 40/64 |
| Englisch richtig | 29/64 | 37/64 |
| Modell insgesamt richtig | 59/128 | 77/128 |
| Router im richtigen Thema | 58/128 | 74/128 |
| Gemischte Fragen ohne Zuordnung | 16/16 | 16/16 |
| Fachfremde Fragen ohne Zuordnung | 12/16 | 13/16 |

Bei 51 Fachfragen lieferte V3 keinen Modelltreffer. Unter den übrigen
77 gab es keine falsche Wahl. Bei den Kontrollfragen wurden zwei
Umtauschfragen zu Kostüm und eine Frage nach einer Bäckerei zu Bahn
zugeordnet. Die direkte Erkennung fiel um einen Treffer. Die
[Wiederholung früherer Fragen](generalization-replay.json) ergab 106/128
Modelltreffer und 101/128 Routertreffer. Diese Werte betreffen bekannte
Entwicklungsfälle und bleiben außerhalb des neuen Vergleichs.

### Reproduktion auf macOS ARM64

Im temporären Prüfaufbau mit embedding-checks/verify.py wie oben die
1178 Embedding-Schritte prüfen. Weitere 3314 Routerprüfungen liefen
erneut erfolgreich. Mit den Testtreibern aus holdout-checks die aktuellen
Quellen zu holdoutRun und holdout.jar kompilieren. Den Ordner
generalization-checks sowie holdout-results.json, embedding-results.json
und den Unterordner embedding-checks neben den Quellen bereithalten.
Im temporären Arbeitsverzeichnis `python3 generalization-checks/verify.py`
ausführen. Das alte Skript holdout-checks/verify.py ist für V2 reserviert.

Für den direkten Vergleich in einem separaten temporären Modellordner
die [V2-Trainingsdateien](generalization-checks/v2/) nach embedding-checks
legen und dortige train.py wie oben ausführen. Die beiden Encodertexte
ohne die Endung .txt als V2-Quellen verwenden. Mit denselben Testtreibern
und den V2-Tabellen holdoutV2Run und holdoutV2.jar erstellen. Im
Arbeitsverzeichnis zusätzlich `python3 generalization-checks/verify.py --baseline`
ausführen. Die V2-Ergebnisse der alten Fragen werden dabei vorab gegen
das archivierte Protokoll geprüft. Swift und Kotlin/JVM lieferten gleiche
Themenzustände und Vektoren innerhalb 1e-12. Beide Durchläufe erzeugten
identische Ergebnisdateien. Keine Prüfung auf Mobilgeräten.

## Indirekte Fragen mit topic24-v4 (2026-12-30)

V4 ist die aktuelle optionale Forschungsfassung von GodaiLocalEmbedding
in [Swift](GodaiLocalEmbedding.swift) und [Kotlin](GodaiLocalEmbedding.kt).
Sie verwendet die unveränderten gelernten V3-Gewichte und ergänzt eine
regelbasierte Kontextauswertung. Kein neues Training und keine zusätzlichen
Laufzeitabhängigkeiten. Die Kennung lautet `godai-de-en-topic24-v4`.
Beim Wechsel setEmbeddedProfile mit den freigegebenen Beschreibungen
erneut aufrufen. beginEmbedded und die bisherigen Limits bleiben erhalten.

Die [Kontexttabelle](indirect-checks/contexts.txt) enthält pro Thema
zwei Ankerwörter aus dem Modell sowie starke und ergänzende Hinweise.
Die Tabelle wurde unter Kenntnis der früheren Fehlfälle erstellt.
Für Fragen mit abschließendem Fragezeichen, mindestens vier verschiedenen
Wörtern und weniger als zwei verwertbaren V3-Merkmalen prüft der Encoder
die Hinweise. Starke Hinweise zählen vier Punkte, ergänzende zwei.
Jedes Wort zählt je Thema einmal. Das führende Thema braucht mindestens
sechs Punkte, das zweite weniger als vier. Der Vektor ist dann der
normierte Mittelwert der beiden Anker. Diese Ähnlichkeit ist kein
Wahrscheinlichkeitswert für das Verständnis der Frage. Einige
Umtauschbegriffe sperren die Vektorausgabe. Bei fehlendem Vektor bleiben
die normalen Routerregeln aktiv.

### Neuer Vergleich mit V3

Die [160 Fragen](indirect-checks/questions.txt) und
[Modellprüfsummen](indirect-checks/model.sha256) standen vor dem ersten
Vergleich fest. Das Prüfprogramm schließt normalisierte Duplikate aus
den beiden früheren Fragenkatalogen, den Embedding-Prüfungen, dem
Trainingskorpus und den Feldern der Kontexttabelle aus. Die Fragen wurden
mit Kenntnis der Implementierung formuliert. Sie sind keine unabhängige
Nutzerstichprobe. Nach der Messung gelten sie als Entwicklungsfälle.

| Messung | [V3](indirect-v3.json) | [V4](indirect-v4.json) |
| --- | ---: | ---: |
| Encoder indirekt | 21/64 | 31/64 |
| Encoder direkt | 56/64 | 57/64 |
| Encoder alle Fachfragen | 77/128 | 88/128 |
| Router indirekt | 17/64 | 25/64 |
| Router direkt | 52/64 | 53/64 |
| Router alle Fachfragen | 69/128 | 78/128 |
| Encoder ohne Zuordnung bei Mischfragen | 16/16 | 16/16 |
| Encoder ohne Zuordnung außerhalb des Fachgebiets | 16/16 | 16/16 |

Der Encodervergleich nutzt dieselben 32 Profile mit Schwelle 0,80 und
Mindestabstand 0,10. Der Router startet je Fachfrage bei einem anderen
von vier Themen. Ein ausbleibender Wechsel zählt als nicht erkannt.
Bei 33 indirekten Fragen lieferte V4 keinen Treffer. In den 128
Fachfragen traf keine Version eine falsche Themenwahl. Beim
[Wiederholungslauf](indirect-replay.json) der bekannten Fragen blieben
zwei falsche Zuordnungen in den Kontrollgruppen. Weder die Qualität
generierter Antworten noch die Leistung auf Mobilgeräten wurden gemessen.

### Reproduktion im temporären Prüfaufbau

- Die [V3-Encoder](indirect-checks/v3/) ohne die Endung .txt mit den
  unveränderten Gewichtstabellen und den Testtreibern aus holdout-checks
  wie oben zu holdoutV3Run und holdoutV3.jar kompilieren. Für die ältere
  generalization-checks-Prüfung ebenfalls die archivierten V3-Quellen
  und ihre damaligen Programmnamen verwenden.
- In der temporären Kopie erzeugt `python3 indirect-checks/generate.py`
  aus V3, den beiden Kontextvorlagen und der Tabelle die V4-Encoder.
  Für Änderungen die Vorlagen bearbeiten. Die erzeugten Dateien und
  identischen Testtreiber zu holdoutV4Run und holdoutV4.jar kompilieren.
- Mit den bisherigen JSON-Protokollen und den relativen Quellpfaden
  im Arbeitsverzeichnis `python3 indirect-checks/verify.py --baseline`
  ausführen. Ohne --baseline wird nur V4 geprüft. Das Programm prüft
  die alte V3-Messung, vergleicht Vektoren bis 1e-12 und verlangt gleiche
  aktive Themen. Zwei Läufe auf macOS ARM64 mit Swift und Kotlin/JVM
  ergaben bytegleiche Berichte. Die 1178 Embedding- und 3314 weiteren
  Schritte je Sprache bestanden separat.

## Embedding V5 und indirekte Fragen (2026-12-30)

Die aktuelle Forschungsfassung `godai-de-en-topic24-v5` nutzt die
bisherigen 24-dimensionalen Wortvektoren und ergänzt den V4-Encoder
um einen lokal trainierten Klassifikator. Für den Build zusätzlich
GodaiQuestionWeights.swift bzw. GodaiQuestionWeights.kt einbinden.
Die Signaturen von setEmbeddedProfile und beginEmbedded bleiben gleich.
Profile bei Versionswechsel aus den freigegebenen Beschreibungen neu
erzeugen. Keine App-Anbindung oder Änderung an RC.1.

### Verfahren

Liefert V4 einen Vektor, bleibt dieser erhalten. Das gilt auch bei
Fehlzuordnungen. Bei fehlendem Vektor werden Fragen mit mindestens vier
verschiedenen Wörtern und einem abschließenden Fragezeichen geprüft.
Befehlszeichen, einige Zitate, Alternativen und Reklamationsbegriffe
sperren diesen Zusatzpfad. Die Grenzen des bisherigen Routers gelten
weiter. Der Klassifikator addiert gelernte ganzzahlige Gewichte für
einmalig gezählte Wörter und Fünfergruppen von Buchstaben. Der höchste
Wert muss mindestens 125 erreichen, der zweite unter 105 liegen.
Erforderlicher Vorsprung ist 85. Die zusätzliche Ablehnungsklasse muss
unter 60 bleiben. Diese Werte sind heuristische Schwellen. Die Ausgabe
ist der vorhandene Ankervektor des gewählten Themas. Es erfolgt kein
Training mit privaten Nutzereingaben.

Das [Trainingsskript](v5-checks/train.py) verwendet 576 Wortgruppen,
[256 neue Umschreibungen](v5-checks/paraphrases.txt) und die 480
früheren Fragen aus holdout-checks, generalization-checks und
indirect-checks. Diese drei Sätze sind damit Trainingsdaten. 96 gemischte
oder fachfremde Fragen bilden die Ablehnungsklasse. Nach 220 Schritten
des linearen Softmax-Modells mit L2-Regularisierung bleiben 5068
Merkmale mit quantisierten Gewichten. Die Wortvektoren wurden beibehalten.

### Vergleich mit 160 weiteren Fragen

[Fragen mit Sollthemen](v5-checks/questions.txt) und
[Modellprüfsummen](v5-checks/model.sha256) standen vor dem ersten Vergleich
fest. Das [Prüfprogramm](v5-checks/verify.py) schließt normalisierte
Duplikate aus. Die Fragen wurden mit Kenntnis des Modells formuliert.
Verwandte Formulierungen sind möglich. Eine unabhängige Stichprobe
realer Gespräche und mobile Geräteabnahme fehlen.

| Messung | [V4](v5-baseline.json) | [V5](v5-results.json) |
| --- | ---: | ---: |
| Encoder indirekt | 20/64 | 31/64 |
| Encoder direkt | 60/64 | 60/64 |
| Encoder insgesamt | 80/128 | 91/128 |
| Router indirekt | 17/64 | 25/64 |
| Router direkt | 57/64 | 57/64 |
| Router insgesamt | 74/128 | 82/128 |
| Gemischte Fragen ohne Encoder-Zuordnung | 16/16 | 16/16 |
| Fachfremde Fragen ohne Encoder-Zuordnung | 16/16 | 16/16 |

Beide Versionen wurden auf denselben Fragen verglichen. Die Werte der
früheren V4-Messung gehören zu einem anderen Fragensatz. Der Encoder
vergleicht 32 Profile mit Schwelle 0,80 und Mindestabstand 0,10. Die
Routerprüfung beginnt mit jeweils vier Themen und einem anderen aktiven
Thema. Bei 37 Fachfragen enthielt sich der V5-Encoder, bei 46 fand kein
richtiger Themenwechsel statt. Kein falscher Wechsel wurde beobachtet.
Die Leistung ist auf diesem Fragensatz unter den vorgeschlagenen
Zielwerten. Daraus folgt keine Freigabe für RC.2.

### Wiederholung auf macOS ARM64

In einer temporären Kopie mit den genannten Korpora und Prüfsätzen
`VECLIB_MAXIMUM_THREADS=1 python3 v5-checks/train.py` ausführen.
Die beiden GodaiQuestionWeights-Dateien werden dabei neu geschrieben.
NumPy 2.0.2 erzeugte in zwei Läufen identische Gewichte. Mit den
Treibern aus holdout-checks und dem bisherigen temporären RC.1-Aufbau
die V5-Quellen inklusive beider Gewichtstabellen zu holdoutV5Run und
holdoutV5.jar kompilieren. Für den V4-Vergleich die archivierten
[Encoder](v5-checks/v4/) ohne Endung .txt verwenden und wie bisher
holdoutV4Run und holdoutV4.jar erstellen. Den V4-Generator nur in einer
separaten V4-Kopie ausführen, da er die Encoder überschreibt.

`python3 v5-checks/verify.py --baseline` verifiziert erst den früheren
V4-Lauf und wertet danach die neuen Fragen aus. Ohne --baseline läuft
nur V5. Zwei Läufe lieferten identische Protokolle. Swift und Kotlin/JVM
stimmten bei den Themenzuständen und bis auf 1e-12 bei den Vektoren
überein. Je Sprache bestanden 1178 Embedding- und 3314 weitere
Routerprüfungen. Diese Funktionsprüfungen messen keine Trefferquote.

## Embedding V6 mit Gesprächskontext (2026-12-30)

Die optionale Sitzung GodaiEmbeddingV6 in [Swift](GodaiEmbeddingV6.swift)
und [Kotlin](GodaiEmbeddingV6.kt) ergänzt den V5-Encoder für Dialoge.
Der 24-dimensionale Vektorraum, die Gewichte und die bisherigen Einstiegspunkte
bleiben unverändert. V6 erfordert kein Training und ist im Host noch
nicht aktiviert.

### Einbindung

1. Pro privatem Gespräch eine eigene Instanz erstellen. Mit begin ein
   Thema anlegen und optional über setEmbeddedProfile beschreiben.
   begin erhält die unveränderte Frage und die Sprache.
2. Bei ready das Request-Objekt aufbewahren. Zuerst work.turn.decision
   beachten. Nur standard erlaubt lokale Generierung. Als Bezug
   **Request.reference** verwenden. Bei einer V6-Folgefrage steht dort
   der zusätzliche Kontext. Die ursprüngliche Anfrage bleibt erhalten.
   depth 0 kennzeichnet den bisherigen Pfad, 1 und 2 die V6-Bezüge.
3. Bei erfolgreichem Abschluss finish mit demselben Objekt aufrufen.
   Für standard nur den tatsächlich ausgegebenen Antworttext übergeben.
   Bei Abbruch cancel verwenden. Ein false verwirft den Abschluss.
   Bei needsContext den Nutzer um den fehlenden Bezug bitten. Die
   übrigen Schritte folgen GodaiTopics, offene Rückfragen über reply.
   Die Sitzung stellt keine eigenen Schnittstellen zur Graphpflege bereit.
4. forget entfernt ein Thema, clear alle Themen und close beendet die
   Sitzung. Bei Wechsel von Konto oder Modus close aufrufen und eigene
   Referenzen auf Ergebnisse freigeben. setEmbeddedProfile verwirft den
   zusätzlichen V6-Bezug. Zum Ersetzen eines Gesprächs das Thema löschen
   und neu anlegen, da das ältere Dialoggedächtnis sonst erhalten bleibt.

### Verfahren und Grenzen

Nur erfolgreich abgeschlossene Standardaufträge mit einem Vektor aus
der Nutzeranfrage liefern einen neuen Bezug. Bei vorhandenem Themenprofil
muss die Kosinusähnlichkeit mindestens 0,80 sein. Der ausgegebene Text
ist Kontext für die nächste Anfrage, keine bestätigte Faktenquelle.
V6 hält je Thema zusätzlich höchstens eine Antwort bis 384 UTF-8-Bytes
und den Anfragevektor im RAM. Fakten und Regeln behalten ihre bisherigen
Pfade. Der Host muss lokale Arbeit selbst abbrechen.

Erkannte kurze Anschlussfragen übernehmen den letzten Vektor desselben
Themas. Ein ergänzendes Wort wie „Hefe“ muss im Modellwortschatz stehen
und mindestens 0,80 Ähnlichkeit zum vorherigen Vektor haben. Dann wird
der vorherige Vektor dreifach und der Wortvektor einfach gewichtet und
das Ergebnis normiert. Eine dritte Verkettung verlangt eine Klärung.
Ein neuer Themenentscheid des Routers hat Vorrang. Die Erkennung nutzt
abgegrenzte deutsche und englische Formen. Bei unbekannten Formulierungen
kann der normale Pfad ohne Bezug weiterlaufen. Die allgemeine Erkennung
isolierter Fragen wurde nicht geändert.

### Prüfung auf macOS ARM64

Mit dem lokalen V5-Prüfaufbau zusätzlich GodaiEmbeddingV6 und die Treiber
v6-checks/main.swift bzw. v6-checks/Exec.kt als v6Run und v6.jar
kompilieren. Die bestehenden Treiber aus embedding-checks separat als
embeddingRun und embedding.jar bereitstellen. Für den Vergleich werden
holdout-results.json, die Swift-Gewichtstabelle und die V6-Quellen
relativ zu v6-checks benötigt. Im temporären Arbeitsverzeichnis
`python3 v6-checks/verify.py` und `python3 v6-checks/compare.py` ausführen.

Die [606 neuen Schritte](v6-results.json) je Sprache prüfen unter anderem
alle 32 Themen, Referenztexte, unabhängig berechnete Vektoren mit Toleranz
1e-12, Abbruch, Löschung und fremde Sitzungsobjekte. Zusammen mit 4492
bisherigen Schritten bestanden je 5098 Prüfungen. Die Protokolle blieben
im zweiten Lauf bytegleich.

Für den [Dialogvergleich](v6-comparison.json) wurden 32 gezielt erstellte
[Anschlussfragen](v6-checks/followups.txt) jeweils nach einer Antwort
über Teig und einer über Keramik gestellt. Der bestehende V5-Treiber
verwendet für Rückfragen die Sprache Deutsch, V6 die jeweilige Sprache.
Es gab in diesen Fällen keine Auswahlprompts. Als Treffer zählt nur die
Übergabe des erwarteten Antworttexts. V5 erreichte 4/64, V6 36/64.
In 28 Fällen fehlte der Bezug. Kein falscher Bezug wurde beobachtet.
Die Fragen wurden mit Kenntnis der Regeln erstellt. Der Vergleich misst
weder Antwortqualität noch allgemeine Themengenauigkeit. Die Prüfung
auf iOS- und Android-Geräten bleibt offen.

## Qualitätstest mit neuen Fragen am 30.12.2026

[Methodik und Ergebnisse](quality-v6/README.md) für 192 neue Fragetexte in Swift und Kotlin.

## GODAI Embedding V7 am 30.12.2026

[Lokale Themenwahl und Rückfragen in Swift und Kotlin](v7-checks/README.md) mit getrenntem Abschlussvergleich.

## GODAI Embedding V8 am 30.12.2026

[Mehrdeutige Fragen und Schreibvarianten](v8-checks/README.md) im lokalen Vergleich mit V7.

## GODAI Embedding V9 am 31.12.2026

[Adaptive Gesprächsbezüge und Rückfragen](v9-checks/README.md) mit lokalem V8-Vergleich.

## GODAI Embedding V10 am 31.12.2026

[Lokales Training und Generalisierung](v10-checks/README.md) mit getrenntem V9-Vergleich.

## GODAI Embedding V11 am 31.12.2026

[Bewertung der Themenzuordnung und Fehlerrückgang](v11-checks/README.md) mit lokalem V10-Vergleich.

## GODAI Embedding V12 am 31.12.2026

[Kontextabhängige Themenentscheidungen](v12-checks/README.md) mit lokalem V11-Vergleich.

## GODAI Embedding V13 am 31.12.2026

[Wortformen, Synonyme und Satzmuster](v13-checks/README.md) mit lokalem V12-Vergleich.

## GODAI Embedding V14 am 31.12.2026

[Gelernte Gesprächseinstiege und Wortanfänge](v14-checks/README.md) mit 160 neuen Fragen im Vergleich zu V13.

## GODAI Embedding V15 am 31.12.2026

[Gesprächsbezüge über zwei Rückfragen](v15-checks/README.md) mit 64 neuen Dialogen im Vergleich zu V14.

## GODAI Embedding V16 am 31.12.2026

[Übertragung von Handlungen auf unterschiedliche Gegenstände](v16-checks/README.md) mit 64 neuen Dialogen und zwölf Kontrastgruppen.

## GODAI Embedding V17 am 31.12.2026

[Grammatische Prüfung von Gesprächsbezügen](v17-checks/README.md) mit 84 Satzpaaren im Vergleich zu V16.

## GODAI Embedding V18 am 31.12.2026

[Kontextbezüge bei Wortgruppen und eingeschobenen Zusätzen](v18-checks/README.md) mit 96 neuen Fragevarianten im Vergleich zu V17.

## GODAI Embedding V19 am 31.12.2026

[Erweiterte Themenzuordnung und Gesprächsbezüge](v19-checks/README.md) mit Wiederholung des V18-Benchmarks und 288 weiteren Fällen.

## GODAI Embedding V20 am 31.12.2026

[Lokal gelernte Themenvektoren](v20-checks/README.md) mit Vergleich zu V19 und separater Schlussprüfung.

## GODAI Embedding V21 am 31.12.2026

[Gesprächsbezüge über bis zu vier Rückfragen](v21-checks/README.md) mit 28 Gesprächsketten und Vergleich zu V20.
