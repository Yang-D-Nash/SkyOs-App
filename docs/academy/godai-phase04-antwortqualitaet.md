# GODAI · Antwortqualität, Phase 04

30.12.2026 · main, Arbeitsbaum auf 8a320e73 · macOS 27.2.1, ARM64, 16 GiB.
[Antworten und Bewertungen](godai-phase04-results.json) · ausschließlich synthetische Eingaben.

## Was die Ergebnisse bedeuten

Vergleich mit unveränderten Solltexten: [47 Dialoge](../../scripts/godai-bench/dialogue.json),
[9 Transferfälle](../../scripts/godai-bench/transfer.json), [18 neue Aufgaben](../../scripts/godai-bench/phase04.json).
Ein exakter Treffer erfordert auch die vorgesehene Schreibung und Interpunktion.
Eine abweichende Übersetzung ist nicht zwingend falsch. Die 18 neuen Aufgaben wurden
zur Fehlersuche und zur Nachprüfung verwendet, nicht als unabhängige Stichprobe.
Keine allgemeine Genauigkeitsquote, kein Modelltraining, keine Gerätefreigabe.

| Pfad | Katalog | Vorher | Mit Korrekturen |
|---|---|---:|---:|
| Apple-Systemmodell, Lite-Ausgabelimit | 47 + 9 + 18 | 27 + 3 + 10 = 40/74 | 33 + 4 + 15 = 52/74 |
| Chi, GGUF | 18 neu | 9/18 | 14/18 |
| Ka, GGUF | 18 neu | 10/18 | 13/18 |
| Kū, GGUF | 18 neu | 13/18 | 15/18 |

**Apple:** [SystemQuality](../../scripts/godai-bench/GodaiSystemQuality.swift)
mit dem echten Swift-Geräteadapter auf dem Mac. Pro Datei einmal ohne und
nach den Änderungen mit `--policy`. Datenfelder apple und final8 plus Katalogname.
Kein automatischer SDK-Router, keine Oberfläche. Ausgabe kann schwanken.
Die Verbesserung enthält Regelergebnisse und geänderte Instruktionen, keine Aussage
über einen isolierten Trainingseffekt. Beispielsweise Aufgaben 21/27 des Dialogkatalogs:
Kiel nach Korrektur und Polar nach drei vorherigen Schritten. Der Firmenname aus einer
früheren Assistentenantwort ist kein Nutzerbeleg (neuer Fall 16).

**GGUF:** [Swift-Brücke](../../godai/native/apple/GodaiGGUF.swift) mit neu kompiliertem
[gemeinsamem C++-Kern](../../godai/native/godai.cpp), lokalen llama.cpp-Bibliotheken,
Qwen3 0.6B/1.7B/4B Q4_K_M. Der Standardlauf des [Dialogtreibers](../../scripts/godai-bench/GodaiDialogue.swift)
enthält native Regeln, nicht nur Inferenz. Alle drei erreichten vor den Hoständerungen
47/47 und 9/9 (orig0–2). Nur die neuen 18 wurden komplett nachgemessen (m8 und fix8,
jeweils Suffix 0–2). Vorschaugrenze 120 UTF-8-Bytes. Der erste Nachlauf nutzte
die direkte Textregel. Nach der zusätzlichen Korrekturfilterung wurde nur der
betroffene Fall 9 mit GODAI_HOST_POLICY erneut geprüft (f8). Alle drei lieferten
„Salz“, Ka zuvor „Asche“. Das entspräche 14 statt 13 bei Ka; kein zweiter
Gesamtlauf. Für den Mac die reine GodaiTurnPolicy aus GodaiDeviceModel.swift mit
dem macOS-Profilstub übersetzen, nicht das iOS-spezifische Speicherprofil.

## Parität und Kontrollfälle

- Swift/macOS und Kotlin/JVM mit RC.1 (lokale JNI-Brücke, Android-AAR-Klassen):
  169/169 [Routerfälle](../../godai/sdk/research/routing/language-results.json)
  und 48/48 Vergleiche je Sprache. Je Richtungspaar A vor B, C nach B,
  dann richtige und umgekehrte Reihenfolge, Kreis und unverbundene Kennung.
  Die erste Swift-Prüfhülle ließ eine leere Zeile aus. Nach Erhalt der
  Leerzeile wurden alle 217 pro Sprache gegen die Sollwerte verglichen.
- Die reinen Hostregeln wurden separat aus den Swift-/Kotlin-Dateien kompiliert.
  74 gleiche Übergaben, bei den verketteten Fällen mit vorgegebenen vorigen
  Sollantworten. 19 direkte Treffer je Plattform, alle exakt. 55 Weitergaben
  (Minus im Protokoll) sind keine Modelltreffer. Zusätzlich 16/16
  [Kontrollfälle](../../scripts/godai-bench/phase04-controls.json) je Plattform.
  Null steht für keine Direktantwort, nicht für eine geprüfte Modellablehnung.
- Kein iPhone, Simulator oder Android-Emulator verwendet. Kein Android-ONNX-
  Generierungslauf. Kotlin/JVM, Swift/macOS und GGUF ersetzen diese Abnahme nicht.

## Grenzen und Konsequenzen

- Das Apple-Modell zieht ohne SDK aus A > B und C > B teilweise eine unbelegte
  Reihenfolge und übersieht Widersprüche. Für strikte Vergleiche in SKYDOWN
  `#rule` verwenden; der automatische Router bleibt eine Debug-Option.
- Alle drei GGUF-Übersetzungen von „Fundbüro“ verfehlten den Sinn (Büro, Börse,
  Tatort). Auch „shoot“ wurde im Filmkontext falsch interpretiert. „The entry is free“
  ist dagegen eine mögliche Übersetzung trotz abweichendem Solltext. Keine Freigabe
  für ungeprüfte Fachübersetzungen. Nächste Prüfung: neuer, unabhängiger Katalog
  mit mehreren zulässigen Varianten sowie Muttersprachlerbewertung.
- Die neuen Regeln erkennen begrenzte DE/EN-Satzmuster: Wortpositionen,
  Ziffernfolgen, exakte Ganzzahldivision, gleichartige Bestände und einzelne
  persönliche Angaben. Kein vollständiger Schutz vor Irrtümern bei freier Sprache.
  Auf Geräten Abbruch, Speicherfenster, korrigierte Angaben, Übersetzungen,
  Zahlen und Einheiten separat prüfen. Keine echten Kundendaten verwenden.
