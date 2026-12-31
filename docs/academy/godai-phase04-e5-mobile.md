# GODAI · E5 mobil verkleinern · 31.12.2026 (MEZ)

**Status: lokaler CPU-Versuch auf Yotta.** Keine App-Auslieferung, keine
Gerätemessung, kein Download im Client. Das [Original und die 54 Fälle](godai-phase04-e5.md)
bleiben unverändert. Kein Nutzertext, Training oder Cloud-Dienst.

## Aufbau

- [Export und Messprogramm](../../scripts/godai-bench/e5_mobile.py). Eingaben
  unter `Godai Lokal/Modelle/E5-Lab.ZFuVHFfu`, Ausgaben unter
  `Godai Lokal/Modelle/E5-Quant.MmZbxbLG` auf Yotta. Die Gewichte bleiben
  außerhalb des Repositorys. Tokenizer (17.082.730 Byte) und config.json
  (655 Byte) kommen für alle Varianten hinzu.
- W8: symmetrische 8-Bit-Worttabelle, eine FP32-Skala je Zeile.
  W4: zwei 4-Bit-Werte pro Byte, eine FP32-Skala pro 32 Werte, Bereich
  −7 bis +7. Nur die angefragten Zeilen werden beim Lesen entpackt.
- Ohne FP16-Suffix: INT8-Gewichte je linearer Matrix mit dynamischer
  Aktivierungsquantisierung über QNNPACK; übrige Float-Parameter FP32.
  Mit FP16-Suffix: übrige Float-Gewichte und Encoderberechnung FP16.
  Mean Pooling und Normierung in FP32. W4 ist **kein** durchgängig
  in 4 Bit rechnender Transformer.
- Laborformat: Safetensors mit eigener Lookup-/Linear-Anbindung, kein
  direkt ladbares Core-ML-, ONNX- oder LiteRT-Paket. Die QNNPACK-Variante
  verwendet interne Torch-Operatoren und ist nicht als stabile SDK-API gedacht.
- Apple M3, 16 GiB, CPU, zwei Torch-Threads, separater Prozess je Lauf.
  54 synthetische Fragen je dreimal, Batch 1. Warme Latenz ab Tokenisierung
  einschließlich Suche gegen vorberechnete Belegsätze, ohne Aufbau des
  Belegindex. p95: aufgerundeter Rang. Prozess-CPU-Zeit summiert Threads.
  Keine Mittelung über unterschiedliche Hardware. Unreal, Motion und weitere
  Prozesse liefen parallel. Ladezeit ohne Python-Import, Dateicache nicht
  geleert. RSS und Peak-Footprint des gesamten Prozesses enthalten die
  Python-Laufzeit und sind keine isolierten Modellkosten.

## Messungen

Erster Lauf (CPU-Median erst ab W4 erfasst):

| Variante | MB | Laden ms | Erste ms | Median ms | p95 ms | CPU Median ms | Peak RSS MB | Peak Footprint MB | ≥0,85 richtig / falsch |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| fp32 | 470.6 | 2021.5 | 205.8 | 22.3 | 161.1 | – | 865.9 | 640.5 | 28 / 9 |
| w8 | 119.5 | 2101.0 | 210.4 | 64.1 | 187.1 | – | 779.4 | 681.3 | 32 / 13 |
| w4 | 82.5 | 1656.5 | 218.1 | 48.5 | 198.3 | 34.3 | 689.1 | 687.2 | 31 / 13 |
| w8fp16 | 140.3 | 1219.3 | 93.3 | 25.4 | 180.0 | 27.0 | 819.1 | 639.2 | 28 / 9 |

Zweiter Lauf (W4FP16 erstmals dabei):

| Variante | MB | Laden ms | Erste ms | Median ms | p95 ms | CPU Median ms | Peak RSS MB | Peak Footprint MB | ≥0,85 richtig / falsch |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| w4fp16 | 103.3 | 678.8 | 112.6 | 48.3 | 88.6 | 39.3 | 790.7 | 636.6 | 28 / 9 |
| w8fp16 | 140.3 | 1337.5 | 177.3 | 42.1 | 67.2 | 38.8 | 801.0 | 638.6 | 28 / 9 |
| w4 | 82.5 | 1468.9 | 157.0 | 70.7 | 98.8 | 58.5 | 841.3 | 679.4 | 31 / 13 |
| w8 | 119.5 | 1425.4 | 127.8 | 64.3 | 95.7 | 58.2 | 838.9 | 682.9 | 32 / 13 |
| fp32 | 470.6 | 1246.9 | 377.7 | 42.6 | 53.6 | 32.9 | 866.3 | 641.3 | 28 / 9 |

Alle Modelle: 35/36 richtige Ersttreffer, darunter 19/20 bei mehreren
Kandidaten. Die weiteren 18 Fragen haben keine passende Aussage.
Auch das Original ist nicht als alleinige Antwortfreigabe geeignet:
bei 0,85 acht unbelegte Freigaben plus eine falsche Auswahl. W8 und W4
lassen zwölf unbelegte Fälle und eine falsche Auswahl passieren.

| Gegen FP32 im zweiten Lauf | Geänderte Rang-1-Auswahl / 54 | Andere Freigabe / 54 | Mittlere absolute Abweichung des besten Kosinuswerts |
|---|---:|---:|---:|
| w8 | 0 | 8 | 0.007811 |
| w4 | 0 | 7 | 0.009185 |
| w8fp16 | 0 | 0 | 0.000092 |
| w4fp16 | 0 | 0 | 0.001185 |

**Entscheidung:** W4FP16 als platzsparenden Kandidaten für spätere
Gerätetests behalten, W8FP16 als genauere Alternative. 103,31 statt
470,64 MB Gewichte (−78,0 %), mit Tokenizer und Konfiguration 120,40 MB.
Nur ein W4FP16-Lauf. Kein Geschwindigkeitsgewinn belegt; Peak-Footprint
im zweiten Lauf nur 4,7 MB niedriger. Keine Aussage über Akkulaufzeit,
App-RAM, dauerhafte Modellqualität oder flüssige UI. Vor Integration:
native Konvertierung, Ausführung auf beiden Plattformen, längere Eingaben,
neue Negativfälle, Schwellenkalibrierung und Lizenzprüfung.
Die bestehenden Schutzregeln bleiben erforderlich.

## SHA-256 der Laborgewichte (Torch 2.15.0)

```text
w8 119463656 c0772cc101a589f76bea7a424eba2aa3a42a222b4c853723143005c9255b57c8
w4 82458444 5cea877ef558322ce5c8f972f1851993a730d5bbcd786437da8bc63e6a745c91
w8fp16 140319700 c88a14b14cf1bf6d78e4a87d37985a214216493397e73057fc54c0b5ca5ec4d7
w4fp16 103314320 4941a51fea1725b27509388e367bc0015a89ef385057ca9acea76f6ae05f8bbb
```

## Wiederholen

Mit der vorhandenen Python-Laufzeit auf Yotta, unverändertem Modellordner
und **neuem, leerem** Ausgabeordner. Die Eingaben wie im E5-Protokoll
prüfen. Export verweigert vorhandene Zieldateien.

```sh
python -B scripts/godai-bench/e5_mobile.py "$E5_SOURCE" "$E5_OUTPUT" export
/usr/bin/time -l python -B scripts/godai-bench/e5_mobile.py "$E5_SOURCE" "$E5_OUTPUT" w4fp16
```

Statt w4fp16 auch fp32, w8, w4 und w8fp16 einzeln ausführen.
Die JSON-Ausgabe enthält je Fall den Index des gewählten Belegs und die
Ähnlichkeit in der Reihenfolge der drei TSV-Dateien. Lauf 1: fp32 → w8 →
w4 → w8fp16. Lauf 2: w4fp16 → w8fp16 → w4 → w8 → fp32.
Kein automatischer Download; Tokenizer und Konfiguration nur lokal.
