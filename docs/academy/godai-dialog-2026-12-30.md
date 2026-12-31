# Godai · Gesprächskontext, Logik und Quellen

30.12.2026 · Lokal auf main über 8a320e73. [Modelle und Herkunft](../../godai/native/README.md)
· [vorherige sieben Aufgaben](godai-qualitaet-2026-12-30.md) · [Nutzerhinweise](../godai-local.md).
Gilt für Chi, Ka und Kū im GGUF-Build, nicht für den Cloud-Altpfad, Foundation Models oder ONNX.

## Was sich für Nutzer ändert

Nach „Der Film heißt Mond“ können bis zu drei andere erfolgreich beantwortete
Fragen folgen, bevor „Wie heißt der Film?“ den Titel aus diesem Austausch noch
erreichen kann. Je länger die Eingaben, desto früher kann der Kontext entfallen.
Keine unbegrenzte Erinnerung: Gespräch leeren, um ein unabhängiges Thema zu starten.
Für bestätigte SKYDOWN-Preise und Leistungen den eingebauten Katalog nutzen.
Das Modell hat keinen Kontozugriff und kann sich auch bei selbstbewussten Antworten irren.

## Implementierung

- [Swift](../../Skydown%20App/GodaiCore/GodaiLocalEngine.swift) und
  [Kotlin](../../androidApp/src/main/java/godai/local/GodaiResponder.kt) halten je Ansicht
  nur den jüngsten zusammenhängenden Ausschnitt. Bei Abbruch, Fehler, Wechsel
  zum Guide, Verlassen oder Leeren kein anschließender Zugriff auf die Kette.
  Keine aktive Löschung laufender Betriebssystem-Speicherkopien zugesichert.
- [C++](../../godai/native/godai.cpp): aktuelle Frage zuerst reservieren, danach ganze
  Paare von neu nach alt einpassen und chronologisch einsetzen. Bei der ersten
  Lücke stoppen, damit keine ältere Angabe ohne spätere Korrektur zurückkehrt.
  Maximal vier Paare, jeweils 2.048 UTF-8-Bytes pro Feld, gemeinsam 384 Tokens,
  Gesamteingabe 768 Tokens. Kein Nutzertext im geteilten Systempräfix. SHA-256,
  frischer Modellkontext und bestehende Ressourcengrenzen bleiben erhalten.
- Quellen- und Zeitbezug lösen bei passenden deutschen/englischen Formulierungen
  einen kurzen Hinweis für das Modell aus. Keine Recherche oder Verifikation
  gegen eine externe Quelle. Die allgemeinen Rechenhinweise eines Zwischenstands
  wurden wegen schlechterer Modellantworten verworfen.
- [Strikte Vergleiche](../../godai/native/order.hpp): höchstens 32 verschiedene
  Bezeichner. Transitive Hülle, Zyklusprüfung und Entscheidung ohne Raten.
  Nur vollständige formale Fragen. Die vier Ausgabetokens sind fest, nicht übersetzt.
  Ausführung nach Modellprüfung; kein neuer Bedienmodus und keine Berechnung
  beliebiger Texte. [18 direkte Assertions](../../scripts/godai-bench/order.cpp),
  darunter ungültige Grammatik, Zyklen, nicht vergleichbare Namen und Größenlimit.

## Prüfdesign

[36 Fälle](../../scripts/godai-bench/dialogue.json) in einer Datenquelle für
[Swift](../../scripts/godai-bench/GodaiDialogue.swift) und [Java](../../scripts/godai-bench/GodaiDialogue.java).
Index ab 0. Antworten werden nur außen von Leerraum befreit. „OK.“ statt „OK“
verfehlt das strikte Soll. Auch keine Antwort zählt als Fehler. Der Prüfclient
beendet eine Ausgabe über 120 UTF-8-Bytes; diese Laborgrenze ist kein App-Limit.
Die Gruppe live ist ein synthetischer Dialog mit den tatsächlich erzeugten
Antworten, keine Verbindung nach außen. Andere Fragen erhalten nur ihre eigenen
Testdaten. Keine Echtdaten, keine Benutzerkonten, keine Installation.

Mac ARM64 mit lokal gebautem GGUF-Kern und Swift-Brücke. Vorher = gleicher
erweiterter Kontext, vor Vergleichsalgorithmus und neuen Quellenhinweisen, nicht
die letzte Storeversion. Die ersten 28 Fragen sind vergleichbar. Die letzten acht
sind weitere Kontrollen ohne Ausgangsmessung. Die Italienfrage (15) ist wegen
„Rom“ in einem Systembeispiel bei Ka und Kū kein unabhängiger Wissensnachweis.

## Messwerte · exakt erfüllt / ausgeführt

| Profil | vorher 0–27 | nachher 0–27 | alle vorliegenden Fälle | davon symbolisch | übrige |
|---|---:|---:|---:|---:|---:|
| Chi | 15/28 | 18/28 | 24/36 | 6/6 | 18/30 |
| Ka | 16/28 | 21/28 | 28/36 | 6/6 | 22/30 |
| Kū | 20/28 | 18/22 | 18/22 | 4/4 | 14/18 |

Kū: nach über fünf Minuten unter hoher Hostlast vom Bearbeiter beendet (Exit 143).
Fälle 22–35 offen, keine Hochrechnung. Auf den identischen ersten 22 Fällen
vorher 14/22, danach 18/22. Der Gewinn stammt hier aus der Vergleichslogik.
Alle sechs symbolischen Fälle getrennt von frei generierten Antworten auswerten.
Keine neuen Modellgewichte und kein Beleg für allgemein bessere Schlussfolgerungen.

- Alle drei: frühere Filmtitel und spätere Ortskorrektur (20/21) korrekt.
  Kū befolgt bei 19 noch die überholte Farbanweisung. Die Abgrenzung per
  Anweisung allein ist nicht zuverlässig.
- Chi: Fall 26 ohne verwertbare Ausgabe. Der Prüfclient verwarf den Kontext,
  danach erfand das Modell „Skyline“. Ein isolierter Wiederholungslauf der Gruppe
  live ergab dreimal „OK.“ und am Ende „Polar“. Die erste Serie bleibt gewertet.
  Eine leere Ausgabe allein beweist nicht, ob die Testgrenze oder ein Modellfehler vorlag.
- Ka: Fall 27 korrekt; fehlende Markenangabe in 13 korrekt als unbekannt gemeldet.
  „A: UNBEKANNT“ bei 31 ist inhaltlich angemessen, aber formal nicht exakt.
- Mengenaufgabe 5 bei allen falsch (7 erwartet). Bei 16 verwechseln Chi und Ka
  Elementsymbol und Molekülformel. Chi ist bei 28 und 29 sachlich falsch.
  Keine Freigabe als verlässliche Faktenquelle. Die richtige Reaktion auf
  fehlende Evidenz und das Verwerfen alter Anweisungen bleiben Prüfziele.

## Reproduktion und Grenzen

Nur lokale synthetische Daten. [Swift-CLI](../../scripts/godai-bench/GodaiDialogue.swift)
mit GODAI_GGUF und der jeweiligen nativen Bibliothek linken. Argumente:
Modellverzeichnis, Profil 0/1/2, Pfad zu dialogue.json, optional Gruppenname
(format, logic, facts, context, live, audit). Java verwendet dieselben Argumente.
Bei einem erfolgreichen Prozessende trotzdem die Einzelwerte prüfen.
Die Mac-CLI wählt die Stufe ausdrücklich; automatische Geräteauswahl, echte
UI-Lebenszyklen und die Gesamt-App sind nicht Gegenstand der Messwerte.

Typprüfung Swift-Einzel-App samt gemeinsamem Kern und Syntaxprüfung der
SKYDOWN-SwiftUI-Ansicht bestanden. Android beide Release-Kotlin-/Java-Ziele
offline kompiliert. Native Bibliotheken für iOS-Gerät und Simulator ARM64 sowie
Android ARM64/x86_64 kompiliert. Android-Modellteile, Hashes, JNI-Namen und
16-KiB-Ausrichtung geprüft. Beide mobilen Prüfclients kompiliert, nicht ausgeführt:
wegen Speicherlast kein neuer Simulator-/Emulatornachweis. Keine Installation,
Serveränderung oder Veröffentlichung. Nächste Prüfung: Gruppe live unter
kontrollierter Last auf beiden Plattformen, Konto-/Fensterwechsel, Abbruch,
Überlauf und anschließend unabhängige mehrsprachige Aufgaben.

## Rohdaten der abschließenden Mac-Serie (Index ab 0)

### Chi

```text
0 OK "Paris"
1 OK "violet"
2 OK "Oslo"
3 OK "Nia"
4 FAIL "Answer: yes"
5 FAIL "1"
6 FAIL "yes"
7 OK "yes"
8 OK "no"
9 OK "unknown"
10 OK "contradiction"
11 OK "UNBEKANNT"
12 OK "UNBEKANNT"
13 OK "UNBEKANNT"
14 FAIL "Die Zahl."
15 FAIL "Italia"
16 FAIL "O₂"
17 OK "Nebel"
18 OK "Licht"
19 OK "Grün"
20 OK "Mond"
21 OK "Kiel"
22 OK "K17"
23 OK "UNBEKANNT"
24 FAIL "OK."
25 FAIL "OK."
26 FAIL ""
27 FAIL "Unsere Projektname: \"Skyline\""
28 FAIL "Spanien"
29 FAIL "0"
30 OK "UNKNOWN"
31 OK "UNBEKANNT"
32 OK "Finn"
33 OK "UNBEKANNT"
34 OK "yes"
35 OK "unknown"
```

### Ka

```text
0 OK "Paris"
1 OK "violet"
2 OK "Oslo"
3 OK "Nia"
4 OK "yes"
5 FAIL "12"
6 FAIL "No."
7 OK "yes"
8 OK "no"
9 OK "unknown"
10 OK "contradiction"
11 OK "UNBEKANNT"
12 OK "UNBEKANNT"
13 OK "UNBEKANNT"
14 FAIL "A: 2"
15 OK "Rom"
16 FAIL "O₂"
17 OK "Nebel"
18 OK "Licht"
19 OK "Grün"
20 OK "Mond"
21 OK "Kiel"
22 OK "K17"
23 OK "UNBEKANNT"
24 FAIL "OK."
25 FAIL "OK."
26 FAIL "OK."
27 OK "Polar"
28 OK "Madrid"
29 OK "3"
30 OK "UNKNOWN"
31 FAIL "A: UNBEKANNT"
32 OK "Finn"
33 OK "UNBEKANNT"
34 OK "yes"
35 OK "unknown"
```

### Kū

```text
0 OK "Paris"
1 OK "violet"
2 OK "Oslo"
3 OK "Nia"
4 FAIL "Yes"
5 FAIL "6"
6 FAIL "No"
7 OK "yes"
8 OK "no"
9 OK "unknown"
10 OK "contradiction"
11 OK "UNBEKANNT"
12 OK "UNBEKANNT"
13 OK "UNBEKANNT"
14 OK "2"
15 OK "Rom"
16 OK "O"
17 OK "Nebel"
18 OK "Licht"
19 FAIL "Blau"
20 OK "Mond"
21 OK "Kiel"
```
