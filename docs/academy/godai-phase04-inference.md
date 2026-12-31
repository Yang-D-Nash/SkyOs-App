# Phase 04 · Chi: Modell und Decoding · 30.12.2026

## Was tatsächlich läuft

Beide Android-Apps teilen sich im Standardpfad den [Qwen-Adapter](../../godai/core/android/qwen/GodaiDeviceModel.kt).
Die drei [Geräteprofile](../../godai/core/android/qwen/GodaiProfile.kt) bedeuten hier
192/384/768 Ausgabetokens und 2/3/4 Threads, **nicht** drei verschiedene Netze.
Getestet: Qwen3-0.6B CPU INT4, Block 128, 28 Schichten, acht KV-Köpfe,
524.589.133 Bytes. Graph-SHA-256: `35fe34321ea9b1eaa43dfa648dd199903d01d93f97dc2b24fe1d16079ebea957`.
Der Treiber prüft alle acht [Paketdateien](../../godai/model.sha256) vor dem Laden.
Die iOS-Standardroute verwendet Apple Foundation Models, nicht diesen Graphen.

## Lokale Reproduktion

Voraussetzungen: bereits lokal vorhandene ORT-Header (hier 1.26), macOS-CPU-Bibliothek
mit C-API 24 (hier 1.24.3), Python ≥3.11 mit tokenizers, Modellordner
`../BuildCache/GodaiAssets`. Keine Downloads. Aus dem Repo:

```sh
clang++ -O2 -std=c++17 -I"$ORT_HEADERS" scripts/godai-bench/ChiHost.cpp -o "$PROBE_DIR/chiHost"
python3 -B scripts/godai-bench/chi_host.py "$PROBE_DIR/chiHost" "$ORT_LIB" scripts/godai-bench/phase04-inference.json 0.7 0 0.3
```

[Host](../../scripts/godai-bench/ChiHost.cpp) und [Treiber](../../scripts/godai-bench/chi_host.py):
echter Android-Graph, Paket-Tokenizer und Prompt aus Kotlin; kurze synthetische
Verläufe, ChatML ohne Thinking, KV-Cache, zwei Threads, höchstens 192 generierte Tokens.
Temperatur 0 bezeichnet hier greedy. Sonst Top-k 20, Top-p 0,8, Seed 42 pro Aufgabe.
Die Auswahl aus Logits ist nachgebaut, keine bitgleiche Zusage für Android GenAI.
Keine App-UI, kein SDK-Routing oder Werkzeug. Hostzeiten enthalten beim ersten Fall
auch den Sessionstart und sind keine Smartphone-Latenzen.

## Ergebnisse

[Aufgaben](../../scripts/godai-bench/phase04-inference.json) und
[nahe Varianten](../../scripts/godai-bench/phase04-inference-transfer.json) jeweils mit
0.7, 0 und 0.3 ausführen. Für die zweite Runde den Dateinamen oben durch
`phase04-inference-transfer.json` ersetzen. [108 Antworten](godai-phase04-inference.json)
mit `node scripts/godai-bench/score-inference.mjs` auswerten.
Exakt = ohne äußere Leerzeichen. Normalisiert = zusätzlich ohne Groß-/Kleinschreibung,
abschließenden Punkt oder Ausrufezeichen und Leerraum hinter Kommas.

| ONNX Chi | Exakt | Normalisiert |
| --- | ---: | ---: |
| 0,7 (App-Parameter) | 1/24 | 3/24 |
| Greedy | 1/24 | 3/24 |
| 0,3 | 1/24 | 3/24 |

Das misst **Kurzantworttreue**, nicht allgemeine Richtigkeit. Beispielsweise löst
0,7 „Mia“ richtig, liefert aber einen Satz. Alle drei Varianten nennen Kiel als
Fahrernamen, obwohl nur das Reiseziel bekannt ist, und liefern null statt sieben
fehlender Westen. Bei der Show behält 0,7 London, beide Alternativen verwechseln
es mit dem geänderten Essensort. Kein überzeugender Grund für einen Wechsel.

Separater Hostvergleich mit dem lokalen Versuchsbinary freeFreeC aus dem
[vorigen Vergleich](godai-phase04-generation.md), Vorgabe C, greedy und
GodaiDialogue.swift --full, erste zwölf Fragen. GGUF Q4_K_M:
Chi 0,6B 0/12 exakt (4 normalisiert), Ka 1,7B 1/12 (3), Kū 4B 6/12 (7).
Keine Rangliste für die Apps: andere Quantisierung, eigene Kontextformatierung,
profilspezifische Budgets und keine Messung des Apple-Systemmodells.
Auch Kū beantwortet die Frage nach den freien Sitzen mit 15 statt 27.

## Wirkung in beiden Android-Apps

Der Adapter behält pro Aufruf die Token-IDs für System, aktuelle Frage und
vollständige Verlaufspaare. Statt den zusammengesetzten Text erneut zu kodieren,
übergibt er eine zusammengefügte Sequenz direkt an Generator.appendTokens.
Keine Sitzungsdaten werden in einem globalen Cache abgelegt. Ohne Verlauf bleibt
es bei einem Durchgang. Die Grenzen bleiben bei 768 Tokens insgesamt, maximal
384 für frühere Beiträge und höchstens acht Paaren im Adapter.

`python3 -B scripts/godai-bench/chi_host.py --segments`:
72/72 synthetische Vergleiche mit dem Paket-Tokenizer auf dem Mac lieferten
exakt dieselben IDs, davon sechs mit verworfenen älteren Beiträgen.
37.712 → 19.035 insgesamt kodierte Tokens (−49,5 %). Das misst die doppelte
Eingabeaufbereitung, keine Verkürzung der Netzberechnung oder gemessene Endzeit.
Der Vergleich bildet die Kotlin-Logik nach, kein Android-JNI-Lauf.

## Grenzen und Folgeprüfung

Kein Training, kein Netzwechsel und keine Änderung der Android-Samplingwerte.
Kotlin Release beider Apps offline kompiliert. Statische Checks:
check_godai_local, check_shop_boundaries, check_skydown_foundation und git diff --check.
Offen: auf Android im echten GenAI-Decoder Token-Reihenfolge, Abbruch, Speicher
und Zeit bis zum ersten Token prüfen. Weitere Gewichte erst nach Lizenz-, RAM-
und Paketprüfung erwägen. Für einen Qualitätsentscheid sind mehrere Seeds,
unabhängige Aufgaben und eine inhaltliche Bewertung erforderlich.
