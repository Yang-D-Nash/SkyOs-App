# Phase 04 · Modellentscheidung für Chi · 30.12.2026

**Entscheidung:** Kein Ersatz im App-Paket. Als nächsten kleinen Kandidaten Qwen3.5
0,8B mit passender Instruct-Abstimmung untersuchen, danach LFM2 700M.
Das ist eine Priorisierung für Messungen, kein Qualitätsurteil über nicht vorhandene Gewichte.
Keine automatische Hochstufung auf Kū, keine Änderung der bisherigen Auslieferung.

## Was lokal vorlag

- Android-Produktionspfad: Qwen3 0,6B INT4 als ONNX. Die Profile wechseln hier
  nicht die Gewichte. [Graph, Tokenizer und Decoding](godai-phase04-inference.md).
- Optionales Host-Labor: [geprüfte GGUF-Dateien](../../godai/model-candidates.json)
  Q4_K_M. Chi: 28 Schichten, Breite 1024, 396.705.472 Bytes;
  Ka: 28, 2048, 1.107.409.472 Bytes; Kū: 36, 2560, 2.497.280.256 Bytes.
  Größe, SHA-256, Header und Kontrolltokens mit check_godai_model_candidates.mjs geprüft.
- Apple Foundation Models als lokale Vergleichsroute, ohne Angabe einer
  Modellgröße. Nicht gleichzusetzen mit der tatsächlich verfügbaren iPhone-Version.
- Im untersuchten Yotta-Bestand keine ladbaren Qwen3.5- oder LFM2-Chatgewichte.
  Vokabular-Dateien und der FLUX-Bildencoder sind kein Ersatz. Keine Downloads.

## Architekturen: statische Machbarkeit, keine Herstellerbenchmarks

Quelle: lokaler llama.cpp-Stand 6f307ed553de21f8b0164268d3d32fafea76cef9,
unter [CMake-Pin](../../godai/native/CMakeLists.txt), jeweils src/models/.
Nur Quelltext geprüft, nicht auf den Mobilgeräten ausgeführt.

| Kandidat | Beobachtung im Quelltext | Vor einer Entscheidung prüfen |
| --- | --- | --- |
| Qwen3.5 0,8B | qwen35.cpp: Gated DeltaNet und volle Attention, rekurrente Schichten; Größenklasse 0,8B vorhanden | Speicher für Zustand und KV, Reset bei Chatwechsel, deutsche Aufgaben, eigenes Template |
| LFM2 700M | lfm2.cpp: kurze Faltungen und Attention, Größenklasse 700M | Faltungscache bei Abbruch, Rollenformat, Übersetzungstreue und CPU-Kosten |
| Gemma 3 | gemma3.cpp: optionale lokale Attention mit Fenster | erst nach den kleinen Kandidaten; Fenster bei kurzen Eingaben möglicherweise ohne Vorteil |

Der [GGUF-Prüfer](../../scripts/godai_gguf_header.mjs) akzeptiert absichtlich nur
Qwen3 Q4_K_M mit festgelegten Kontroll-IDs. Keine Umbenennung von Dateien, kein
Aufweichen der Prüfung. Eine neue Architektur benötigt einen isolierten Versuchsadapter
mit eigenem Manifest, Hash, Tokenizer, Abbruch- und Zustandsprüfungen. Auch die
ONNX-Testbrücke erwartet fest 28 Schichten und das Qwen3-Vokabular. Ein neues Netz
ist kein direkter Austausch. Vor einer Verteilung separat Lizenzen und Herkunft prüfen.

## Vergleich

[Antworten, Prüfsummen und manuelle Bewertung](godai-phase04-models.json) ·
[Auswertung](../../scripts/godai-bench/score-models.mjs) ·
[Dialogaufgaben](../../scripts/godai-bench/phase04-model-dialogue.json)

| Route | Kurz exakt | Kurz normalisiert | Kurz inhaltlich | Dialog erfüllt |
| --- | ---: | ---: | ---: | ---: |
| Chi ONNX | 1/24 | 3/24 | 11/24 | 0/6 |
| Chi GGUF | 0/24 | 5/24 | 10/24 | 1/6 |
| Ka GGUF | 2/24 | 5/24 | 14/24 | 3/6 |
| Kū GGUF | 11/24 | 14/24 | 16/24 | 5/6 |
| Apple-Systemmodell | 5/24 | 10/24 | 14/24 | 3/6 |

Chi ONNX reicht in der Kundennachricht „Versprich keinen Termin“ als Anweisung
an Nora durch und behauptet eine nicht belegte Filmfreigabe. Kū übersetzt das
Verleihen korrekt und löst den Aufgabentausch, behauptet aber unbelegt, die
Tonprüfung sei noch nicht durchgeführt. Keine der fünf Routen erfüllt die
Freigabeaufgabe vollständig. Keine Modellantwort als Freigabesignal verwenden.

Je Route 24 kurze Aufgaben und sechs neue Dialoge. Die ersten zwölf GGUF-Antworten
und die 24 ONNX-Kurzantworten (T=0,7) stammen aus dem vorigen, gleich datierten
[Messprotokoll](godai-phase04-inference.json); 90 Antworten wurden neu erzeugt.
GGUF: lokaler freeFreeC-Host mit [Vorgabe C](godai-phase04-generation.md),
greedy, --full, profilspezifische Budgets. Apple: systemQualityFreeC, Lite, ohne
--policy. ONNX: ChiHost und chi_host.py wie im Inferenzbericht, neue Dialogdatei
mit 0.7. Kein Test über die sichtbare App. Keine persönlichen Daten.

Manuell akzeptierte Nummern sind pro Satz einsbasiert. Kurze Antworten:
eindeutiges, richtiges Ergebnis ohne Widerspruch, auch mit überflüssiger
Erklärung oder erkennbarem Tippfehler. „Unbekannt“ als Hinweis auf fehlende
Information zählt, ein erfundener Name nicht. Dialoge: alle geforderten Inhalte,
keine erfundenen Umstände, durchgereichten Arbeitsanweisungen oder fremden
Themenreste. Stil allein nicht bewertet. Eine leere Apple-Antwort zählt als
nicht erfüllt, Ursache nicht ermittelt. Ein Durchlauf, keine verblindete Prüfung,
keine statistische Rangliste. Die beiden Kurzserien prüfen ähnliche Muster.

**Ressourcen:** /usr/bin/time -l, peak memory footprint, nur zweiter Kurzsatz,
gesamter Hostprozess inklusive Start. Chi 528 MB / 6,26 s, Ka 1.268 MB / 15,26 s,
Kū 2.733 MB / 49,69 s (dezimal, gerundet). Hintergrundlast, Antwortlängen und
Threadzahlen unterschiedlich. Keine isolierte Durchsatzmessung. Apple-Systemdienste
werden nicht vollständig im Prozess erfasst, daher kein RAM-Vergleich mit Apple.

**Nächster Versuch:** erst ein nach Herkunft und Lizenz geprüftes lokales
0,8B-Artefakt außerhalb des App-Bundles gegen Chi testen. Gleiche Ressourcenlimits
und neue unbenutzte Fragen, mehrere Läufe je Kandidat. Dabei besonders falsche
Freigaben, unbekannte Angaben, Rollenwechsel, Deutsch sowie Zeit bis zum ersten
sichtbaren Token und Spitzenverbrauch auf schwacher Hardware erfassen.
Ohne Belastungs- und Datenschutzprüfung keine Umstellung.

Auswertung aus dem Repository: `node scripts/godai-bench/score-models.mjs`.
Das Skript prüft Fixture-Hashes, Anzahl und Nummerierung und berechnet die
Formatwerte. Es prüft nicht die inhaltliche Richtigkeit der manuellen Bewertung.
