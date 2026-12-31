# GODAI · Chi: lokale Modelladaptierung

31.12.2026 · main, Arbeitsbaum auf 8a320e73. Experiment, keine App- oder Modellfreigabe.

## Versuchsaufbau

Mac-CPU auf Yotta, zwei Threads, llama.cpp 6f307ed553de21f8b0164268d3d32fafea76cef9. Die beiden lokalen GGUF-Dateien Qwen3 0.6B und 1.7B Q4_K_M stimmen per SHA-256 mit [den Modellpins](../../godai/model-candidates.json) überein. Kein zusätzlicher Download, kein Training mit Nutzerdaten. Der [Host](../../scripts/godai-bench/ChiFeatures.cpp) löscht den KV-Zustand zwischen Beispielen. Das ChatML-System stammt aus dem Android-Qwen-Adapter; alle Aufgaben verlangen als Antwort Yes oder No, auch bei deutschen Fragen. Gemessen wird das Vorzeichen der Logitdifferenz dieser beiden Tokens, **keine freie Antwort**. Diese erzwungene Wahl lässt weder Enthaltung noch eine andere Antwort zu.

[Datengenerator](../../scripts/godai-bench/chi_adapt_data.py): je zur Hälfte Deutsch und Englisch, positive und negative Sollwerte. Reihenfolge, Zeit-/Kostenlimits und Implikationen. 48 Trainingszeilen, 24 neue Formulierungen mit anderen Namen, 16 Additionen außerhalb der Trainingsfamilien. Ein zusätzlicher älterer [Vergleich](../../scripts/godai-bench/phase04-reflection.tsv) mit acht Fragen verwendet nur die Aufgaben und Sollwerte, nicht die damaligen Modellantworten. Keine Überschneidung der Fragetexte. Synthetische Daten, wenige Muster, keine repräsentative Stichprobe oder externe Blindstudie.

[Training](../../scripts/godai-bench/chi_adapt_fit.py): eingefrorenes Chi, 1024 letzte Merkmale, Normierung aus den Trainingsdaten. 400 Vollbatch-Schritte, Lernrate 3, L2 0,003, binäre Kreuzentropie. Sechs getrennte Köpfe mit je 1024 FP32-Koeffizienten plus Bias (4100 Nutzbytes). Rank-One korrigiert nur die vorhandene Ja/Nein-Differenz mit einem linearen Residuum; die anderen ersetzen den binären Auslesekopf. Hartes Lehrerziel = Vorzeichen von Ka, weich = Sigmoid der Ka-Differenz bei Temperatur 2. Gemischt = 75 % Sollwert, 25 % weiches Ziel. Gezieltes Training zählt Fehler der unveränderten Chi-Basis doppelt. Keine Gradienten im Transformer, kein LoRA, keine Anpassung des restlichen Vokabulars.

## Ergebnisse und Entscheidung

[Messdaten einschließlich Vorhersagen](godai-chi-adaptation-results.json). Brier = mittlerer quadratischer Fehler der binären Wahrscheinlichkeit (kleiner ist besser); die Bitfolgen folgen der Reihenfolge von cases(). Ein Paar zählt nur bei zwei richtigen Antworten auf entgegengesetzte Varianten derselben Situation.

| Variante | Training /48 | Umformuliert /24 | Neu /16 | Paare /20 | Frühere Fragen /8 |
|---|---:|---:|---:|---:|---:|
| Chi unverändert |24|12|8|0|4|
| Ka als Lehrer |37|16|8|4|–|
| Chi + Rang-1-Korrektur |46|14|8|2|6|
| Sollwerte |46|14|8|2|5|
| Ka hart |33|14|8|2|4|
| Ka weich |33|13|8|1|4|
| Mischtraining |48|15|8|3|4|
| Fehler doppelt gewichtet |38|13|8|1|5|

Chi bevorzugte in allen 40 neuen Fällen Yes. Der Mischkopf verbessert 20/40 auf 23/40, löst aber nur drei Paare vollständig. Die drei zusätzlichen Treffer stammen aus Zeit/Kosten (+2) und Implikation (+1), nicht aus Reihenfolge oder Rechnen. Die perfekte Anpassung an die Trainingsfragen bei schwacher Übertragung ist ein Warnsignal. Distillation allein übertrifft direkte Sollwerte nicht. Keine Variante als Standard übernehmen. Rang-1 und Mischkopf auf getrennten neuen Aufgaben mit vertauschten Rollen und knappen Grenzfällen vergleichen. Fehler des Lehrers vor dem Lernen gegen verifizierbare Sollwerte prüfen. LoRA und Training für freie Antworttexte wurden nicht durchgeführt; sie erfordern einen getrennten Versuch mit geeigneter Trainingslaufzeit.

Merkmalserfassung für 88 Fragen einschließlich Hoststart: Chi 46,25 s, Ka 131,50 s. Kein Geschwindigkeitstest auf Mobilgeräten. Zwei Trainingsläufe auf denselben erfassten Merkmalen lieferten sechs bytegleiche NPY-Dateien und identische scores.json. Keine Wiederholung der vollständigen Extraktion.

## Wiederholung

Leeren Laborordner LAB auf Yotta verwenden. Lokale statische Bibliotheken wie im [Hostvergleich](godai-phase04-hybrids.md) mit ChiFeatures.cpp statt HybridHost.cpp nach LAB/features linken. Keine Modellpfade im App-Code. Python mit vorhandenem NumPy 2.0.2 vom Repository-Stamm:

```sh
python3 -B scripts/godai-bench/chi_adapt_data.py "$LAB" "$MODELLE" chi
python3 -B scripts/godai-bench/chi_adapt_data.py "$LAB" "$MODELLE" ka
python3 -B scripts/godai-bench/chi_adapt_data.py "$LAB" "$MODELLE" chi --replay
python3 -B scripts/godai-bench/chi_adapt_fit.py "$LAB"
```

Die Ausgaben werden exklusiv neu angelegt. Zeilenreihenfolge und Prompt-Hash beider Profile müssen übereinstimmen. Reale Laufzeit auf Apple Foundation Models und Android ONNX, Rechte für eine spätere Verteilung und der Zugriff auf interne Merkmale im mobilen Graphen sind nicht geprüft.
