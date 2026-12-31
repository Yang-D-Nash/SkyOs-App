# GODAI · Satzsuche oder direkte Antwort? · 31.12.2026 (MEZ)

**Entscheidung:** Den bestehenden lokalen Relationsspeicher in SKYDOWN und
der Einzel-App behalten. E5 ist ein Laborvergleich, keine App-Abhängigkeit.
Die native Suche kennt zusätzliche deutsche, englische, französische,
spanische und italienische Fragewörter und Begriffe. Allgemeine Ortsnomen
wie „Stadt“ entscheiden nicht mehr allein über Wohnort oder Geburtsort.
Ein unbekanntes Inhaltswort, eine unklare Person oder konkurrierende
Beziehungen dürfen die Suche weiterhin abbrechen. Keine Aussage über
vollständige Sprachabdeckung oder die Qualität einer nachfolgenden Generierung.

## Vergleich auf Yotta

[Modellkarte](https://huggingface.co/intfloat/multilingual-e5-small)
· [feste Revision](https://huggingface.co/intfloat/multilingual-e5-small/tree/614241f622f53c4eeff9890bdc4f31cfecc418b3)
· [Messprogramm](../../scripts/godai-bench/e5_probe.py).
Öffentliche Gewichte, Tokenizer und Konfiguration separat geladen; keine
Modell-API. Keine privaten Daten. Modellkarte: MIT; keine Verteilungsfreigabe.
Die SHA-256 für Gewichte und Tokenizer sind im Programm hinterlegt,
Git-Blob der Konfiguration: 60a2a84020f1d74cc53ea9e8c4e91cf4af6c2b68.
Die Dateien liegen außerhalb von Git in Godai Lokal/Modelle/E5-Lab.ZFuVHFfu auf Yotta.

Mac, CPU, zwei Torch-Threads, Einzelanfragen, query:/passage:, ungekürzte
synthetische Beispiele, Mean Pooling und Normierung, 384 Dimensionen.
Nur Modell- und Tokenizerladen im letzten Lauf 671 ms, ohne Import und
Dateiprüfung. Warme Frage inklusive Vergleich mit vorab kodierten Aussagen:
Median 11,44 ms, p95 38,87 ms (54 Fragen). Gesamter Python-Prozess
644.810.432 Byte Peak-Footprint; Gewichte 470.641.600 Byte. Kein Mobilprofil.

| Satz | Native vorher | Native jetzt | E5 Rang 1 bei Beleg | E5 ab 0,85: richtig ausgewählte Belege / falsche Auswahlen |
| --- | ---: | ---: | ---: | ---: |
| [Erste Probe](../../scripts/godai-bench/phase04-embedding-probe.tsv) | 8/12 | 12/12 | 8/8 | 7 / 3 |
| [Sprachprobe](../../scripts/godai-bench/phase04-e5-probe.tsv) | 11/24 | 24/24 | 16/16 | 12 / 4 |
| [Transfer](../../scripts/godai-bench/phase04-e5-transfer.tsv) | nicht gemessen | 15/18 | 11/12 | 9 / 2 |

Vorher: historische erste Probe und Swift-Host vor der Anpassung. Jetzt:
Swift-Host und beide Kotlin-Release-Klassen auf JVM identisch, zusätzlich
139/139 Regressionen und Sitzungsprüfungen. Erste zwei Proben dienten zur
Optimierung, Transfer danach erstellt, kein unabhängiger Blindtest.

Native Punkte zählen auch korrekte Enthaltungen. E5 wählt einen Satz,
extrahiert keine Antwort und kennt ohne Schranke kein „weiß ich nicht“.
Bei nur einem Kandidaten ist Rang 1 trivial. Die Schwelle 0,85 ist ein
Vergleichswert, keine kalibrierte Wahrscheinlichkeit. Ohne Schranke werden
alle 18 unbelegten Fragen einem Satz zugeordnet. Die Transferfrage 1
verwechselt bei E5 Linz und Graz (Wohnort/Arbeitsort); bei 14 wird eine
Negation trotz hoher Ähnlichkeit übergangen. Native Transferfälle 3, 5
und 12 bleiben ohne Direktantwort (Exit 1): Arbeit nachgehen, Herkunft,
italienische Autorschaft. Keine nachträgliche Anpassung an diesen Satz.

## Wiederholen

Mit vorhandener Python-Umgebung (Torch, Transformers, Tokenizers, Safetensors):
`python -B scripts/godai-bench/e5_probe.py "/Volumes/Yotta/Godai Lokal/Modelle/E5-Lab.ZFuVHFfu"`.
Die [nativen Treiber](godai-phase04-memory.md) je mit den drei oben
verlinkten TSV-Dateien und phase04-memory.tsv separat starten.
Den Encoder vor einer eventuellen Nutzung auf Mobilgeräten mit quantisierten
Gewichten, echtem Gerätespeicher und einem unabhängigen Korpus prüfen.
Keine ungeprüfte Ausgabe allein aufgrund semantischer Nähe.

Prüfstand: Kotlin-Release-Kompilierung beider Ziele offline, isolierte
Swift-Typprüfung von RelationEmbedding und ConversationMemory für arm64
iOS-Simulator und statische Grenzen erfolgreich. Übergreifende Typprüfung
aus früherem Build-Aufruf nicht reproduzierbar: generierte Asset-Symbole,
Firebase-Modulkarten und VFS-Overlay fehlen im bereinigten Cache.
Keine Geräteabnahme, kein vollständiger iOS-Build.
