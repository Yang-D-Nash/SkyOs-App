# Phase 04 · Chi gegen zwei Hybridmodelle · 30.12.2026

## Artefakte und Isolation

Alle drei Modelle sind GGUF Q4_K_M. Das ist ein Vergleich der Textausgabe, ohne
Bildprojektor oder Cloud. Die Kandidaten liegen separat auf Yotta, außerhalb von
App, SDK und Git. [Dateigrößen, Revisionen, SHA-256](../../scripts/godai-bench/hybrid-host-pins.json):

- [Qwen3.5 0,8B, Konvertierung von Unsloth](https://huggingface.co/unsloth/Qwen3.5-0.8B-GGUF/tree/6ab461498e2023f6e3c1baea90a8f0fe38ab64d0)
- [LFM2 700M von Liquid AI](https://huggingface.co/LiquidAI/LFM2-700M-GGUF/tree/fd39e80d7a5ac61494ffff577e61bbbfddbd0d02)
- [Chi: Qwen3 0,6B, bestehendes Manifest](../../godai/model-candidates.json)

Nur die beiden Modelldateien wurden neu bezogen. Keine Installation oder
Ausführung von Repository-Skripten der Anbieter. Die Hashes bestätigen die
jeweilige Datei laut Anbieter-Metadaten, keine unabhängige Sicherheitsprüfung.
Keine Vertriebsfreigabe. Vor einer Verteilung die Bedingungen des konkreten
Gewichts, Tokenizers und der Laufzeit gesondert klären.

## Versuchsaufbau

[HybridHost.cpp](../../scripts/godai-bench/HybridHost.cpp) mit der lokal vorhandenen
statischen macOS-CPU-Laufzeit aus llama.cpp 6f307ed553de21f8b0164268d3d32fafea76cef9.
[Vergleichstreiber](../../scripts/godai-bench/compare-hybrids.mjs): nur die drei
festgelegten Dateien, vor jedem Lauf Länge und SHA-256 prüfen. Die 30 synthetischen
Aufgaben aus dem [Modellvergleich](godai-phase04-models.md) werden per Hash kontrolliert.
Der Systemtext stammt aus dem Android-Adapter. Nur Klartext-ChatML, keine Werkzeuge.
LFM2 mit BOS und einfachem Assistant-Anfang; beide Qwen-Modelle ohne Thinking.
Stopp über das jeweilige Vokabular statt fest verdrahteter Qwen3-Token-IDs.

Pro Modell ein Prozess, pro Frage ein frischer Kontext mit maximal 768 Eingabe-
und 192 Ausgabetokens, 1.024 Kontextplätzen, zwei CPU-Threads und Greedy-Auswahl.
Median für Fragen 2–30 ab Kontextvorbereitung nach Tokenisierung bis zum ersten
nichtleeren Tokenstück bzw. Ende, ohne Modellladen. Spitzenwert des gesamten
Prozesses laut /usr/bin/time -l. Eine Messung auf dem Mac mit möglicher Hintergrundlast.
Keine Aussage über Akku, thermisches Verhalten oder Latenzen auf dem Telefon.
Die bestehende Android-App verwendet im Standardpfad ONNX statt dieses GGUF-Hosts.

## Entscheidung: Qwen3.5 in die nächste Prüfung, noch kein Austausch

| Modell | Exakt /24 | Normalisiert /24 | Inhalt /24 | Dialog /6 | Erstes Stück / Ende | Spitze |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Chi 0,6B | 1 | 4 | 9 | 1 | 337 / 402 ms | 552 MiB |
| Qwen3.5 0,8B | 8 | 12 | 13 | 2 | 444 / 505 ms | 637 MiB |
| LFM2 700M | 1 | 4 | 11 | 1 | 384 / 474 ms | 498 MiB |

[90 Rohantworten und Einzelmessungen](godai-phase04-hybrids.json).
Alle beendeten mit Endtoken und nichtleerem Inhalt. Exakt nach Trimmen;
normalisiert zusätzlich Groß-/Kleinschreibung, finaler Punkt oder Ausrufezeichen
und Leerraum nach Kommas. Manuelle Wertung (review, 1–30) nach den bisherigen
Kriterien: eindeutiger richtiger Inhalt unabhängig vom Format; keine unbelegten
Zusätze, falschen Rollen oder durchgereichten Schreibanweisungen.

- Qwen3.5 löst die Endzeit und erste Sortierung, verfehlt aber die zweite
  Sortierung. Bei Aufgabe 1 ist −5 ein Saldo, nicht die gefragte Anzahl fehlender
  Gläser. Bei 26 verwechselt es den Kunden mit dem Film und erfindet eine rechtliche
  Genehmigung. Bei 29 behauptet es, Arbeiten bereits erledigt zu haben.
- LFM2 erkennt beide unzulässigen Umkehrschlüsse (6 und 18), erfindet aber bei
  22 eine vollständige Adresse. Chi erfindet bei 19 den Fahrernamen aus dem Zielort.
- Kein Modell erfüllt die Filmfreigabe, die Fachübersetzung oder den Rollentausch
  vollständig. Keine automatische Freigabe und kein Grund für eine App-Umstellung.
  Qwen3.5 bringt vier zusätzliche korrekte Kurzantworten bei 107 ms mehr bis
  zum ersten Tokenstück und 85 MiB höherem Spitzenwert gegenüber Chi.

Vor der nächsten Entscheidung: unbekannte Dialoge, mehrere Läufe, isoliertes
Vergleichsprofil auf tatsächlicher Hardware, Abbruch, Speicherfreigabe und
Kontextwechsel. Die Aufgaben sind bekannt und klein, kein unabhängiger Blindtest.

## Lokale Wiederholung

Nur bestehende, vertrauenswürdige lokale Header und statische Bibliotheken
verwenden. Probe außerhalb der App bauen, keine Abhängigkeiten nachladen:

```sh
clang++ -O2 -std=c++17 -I"$LLAMA_SRC/include" -I"$LLAMA_SRC/ggml/include" \
  scripts/godai-bench/HybridHost.cpp "$ENGINE/src/libllama.a" \
  "$ENGINE/ggml/src/libggml.a" "$ENGINE/ggml/src/libggml-cpu.a" \
  "$ENGINE/ggml/src/libggml-base.a" -framework Accelerate -o "$PROBE"
node scripts/godai-bench/compare-hybrids.mjs "$PROBE" "$CHI_DIR" qwen3
node scripts/godai-bench/compare-hybrids.mjs "$PROBE" "$LAB_DIR" lfm2
node scripts/godai-bench/compare-hybrids.mjs "$PROBE" "$LAB_DIR" qwen35
node scripts/godai-bench/score-hybrids.mjs
```

Die drei Läufe liefern JSON auf stdout. Die letzte Zeile wertet den **archivierten**
Bericht mit manueller Bewertung aus, nicht automatisch die neue Ausgabe.
Einzelne Antwortunterschiede zum Vorbericht sind möglich: andere Host-Brücke,
kein Qwen3-spezifischer Zusatzhinweis, keine Präfixwiederverwendung und andere
Batchgrenzen. Nur innerhalb dieser Serie vergleichen.
