# GODAI · nativer E5-Kern · 31.12.2026 (MEZ)

**Lokaler Prototyp, nicht in den Apps aktiviert.** Eingabe: eine bereits
tokenisierte, ungepolsterte XLM-R-Sequenz (3–128 IDs inkl. BOS 0 und EOS 2).
Ausgabe: 384 normierte Float-Werte. iOS und Android verwenden dieselbe
[C-Schnittstelle](../../godai/native/e5/godai_e5.h). Keine Nutzertexte,
Modellinstallation, Hintergrundjobs oder Netzanfragen. Das Sitzungswissen
und die bisherigen App-Pfade bleiben unverändert.

## Speicher- und Betriebsvertrag

Der [ARM64-Kern](../../godai/native/e5/godai_e5.cpp) liest eine unveränderliche
Datei per read-only mmap. 102.992.320 Byte inkl. eingebetteter Skalen, ohne
Tokenizer. Nur angefragte Wortzeilen werden entpackt (INT4, Blöcke von 32).
Die zwölf BERT-Schichten verwenden FP16-Gewichte, NEON, FP32-Akkumulation
und Mean-Pooling mit L2-Normierung. Keine Pooler-Schicht nötig. Keine
Konvertierung der gesamten Tabelle in RAM. Temporäre Hauptpuffer:
6 × 384 × Tokenzahl × 4 Byte, maximal 1.179.648 Byte, nach der Anfrage
überschrieben. Attention zeilenweise statt vollständiger quadratischer Matrix.
Ein Rechenthread je Aufruf, kein eigener Threadpool.

[Swift-Actor](../../godai/native/e5/GodaiE5.swift) und
[Java-Adapter](../../godai/native/e5/GodaiE5.java) mit [JNI](../../godai/native/e5/android.cpp)
öffnen verzögert. Je Host nur eine Instanz. Bei Hintergrundwechsel,
Speicherdruck oder Sitzungsende den Swift-Task abbrechen und unload aufrufen,
auf Android close und für neue Arbeit neue Instanz erstellen. Der C-Kern
prüft Abbruch am Schichtanfang und vor dem Feed-forward-Block. Niemals
parallel zum laufenden encode freigeben. Ergebnisse zusätzlich an den
aktuellen App-Sitzungsstand binden. Keine automatische Cloud-Ersatzantwort.

## Messung · Apple M3, Mac-Host, nicht auf Mobilgeräten

[Referenz](godai-phase04-e5-mobile.md): Torch W4FP16. 54 synthetische Fragen,
75 Belegsätze, drei warme Durchläufe. Tokenisierung außerhalb der Messung.
Je ein Prozess pro Tabellenzeile, kein erzwungenes Leeren des OS-Dateicaches.
CPU-Mittel der 162 warmen Aufrufe; RSS und Instruktionen für den Gesamtprozess
inklusive Referenzvergleich und Grenztests.

| Variante | Öffnen ms | Erste Anfrage ms | Median / p95 ms | CPU ms | Peak RSS MB | Mrd. Instruktionen |
|---|---:|---:|---:|---:|---:|---:|
| Vorher, 4/1 Token | 0,93 | 283,6 | 36,7 / 53,7 | 28,65 | 51,28 | 52,67 |
| NEON 8/4/2/1, A | 2,65 | 252,4 | 32,3 / 49,1 | 27,40 | 51,97 | 45,61 |
| NEON 8/4/2/1, B | 0,68 | 70,3 | 34,6 / 50,9 | 28,02 | 51,49 | 45,59 |

Rund 13 % weniger Instruktionen, nur 2–4 % weniger mittlere CPU-Zeit.
Keine Messung in Joule. Das Öffnen umfasst keine vollständige Gewichtsprüfung;
Seitenfehler fallen bei erster Nutzung an. RSS ist kein fester RAM-Deckel.
Die ältere Python-Messung umfasst Tokenizer und andere Laufzeitkosten;
kein direkter Geschwindigkeitsvergleich.

Alle 129 Vektoren: minimale Kosinusähnlichkeit 0,99999905, maximale
Abweichung eines Frage-Beleg-Scores 0,00012779. Keine geänderte Auswahl
oder Entscheidung bei 0,85; weiterhin 35/36 richtige Ersttreffer und bei
Schwelle 28 richtige, 9 falsche Auswahlen. Nicht zur alleinigen Freigabe.
Geprüft: falsche Dateigröße, ungültige IDs, 128/129 Tokens, Abbruch,
Wiederöffnung sowie Swift-Abbruch, Wiederholung und Entladen. Android ARM64
API 26 mit NDK 29 gebaut, 16-KiB-ELF-Ausrichtung und vier JNI-Symbole gegen
javac-Header geprüft. iOS 17 ARM64 C++-Bibliothek und Swift-6-Adapter
separat kompiliert. Kein End-to-End-Build, keine JNI-Laufzeitabnahme.

## Reproduktion

[Exporter](../../scripts/godai-bench/e5_native_export.py),
[C++-Messung](../../scripts/godai-bench/e5_native_check.cpp),
[Swift-Lebenszyklus](../../scripts/godai-bench/E5Lifecycle.swift).
Laborablage: /Volumes/SkyOS-Workspace/BuildCache/E5Native.A4KoprSB.
Für neue Läufe leeres OUT, ROOT = E5-Lab-Ordner, W4 = w4fp16.safetensors.
Aus dem Repo mit vorhandener Offline-Python-Umgebung auf Apple Silicon:

```sh
python -B scripts/godai-bench/e5_native_export.py "$ROOT" "$W4" "$OUT"
clang++ -O3 -std=c++17 -Igodai/native/e5 godai/native/e5/godai_e5.cpp scripts/godai-bench/e5_native_check.cpp -o "$OUT/host"
/usr/bin/time -l "$OUT/host" "$OUT/e5.bin" "$OUT/reference.bin"
```

SHA-256 e5.bin: dfb12f0c7e1533b3cd0bdfc36af779d200fafeb5d5f6af8c65ec6aa82d18c0a9.
Der Export prüft die Laborquelle; der Loader selbst prüft nur Größe, Dateityp
und Formatkennung. Vor Auslieferung: Paketintegrität vor Mapping sicherstellen,
nativen Tokenizer samt Normalisierung und query:/passage:-Präfixen abgleichen,
App-Lifecycle verdrahten, JNI nach R8 prüfen, Geräteprofile für Energie,
Wärme und längere Texte erstellen. Keine Vertriebsfreigabe.
