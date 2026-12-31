# GODAI Chi · zwei Lehrer und niedrigrangige Anpassung

31.12.2026 · lokaler Mac-Host auf Yotta · Arbeitsbaum main, Basis 8a320e73. Ergänzung zur [ersten Versuchsreihe](godai-chi-adaptation.md), kein App-Release.

## Ergebnis: kein Wechsel des Standardmodells

[Protokoll beider Läufe](godai-chi-teachers-results.json). Hauptlauf ohne Präfixwiederverwendung. Ka trifft 32/48 neue Trainingslabels, Kū 39/48. In sieben Fällen unterscheiden sie sich, neunmal liegen beide falsch. Das sind Lehrerwerte auf Trainingsfragen, nicht die folgenden Ergebnisse ihrer Schüler.

| Kopf | Fit /96 | Alt /24 | Addition /16 | Frisch /24 | Gesamt Test /64 | Paare /32 | Replay /8 |
|---|---:|---:|---:|---:|---:|---:|---:|
| chi | 48 | 12 | 8 | 12 | 32 | 0 | 4 |
| old | 71 | 14 | 8 | 12 | 34 | 2 | 5 |
| gold | 78 | 14 | 8 | 12 | 34 | 2 | 5 |
| ka | 69 | 13 | 8 | 12 | 33 | 1 | 5 |
| kaMix | 75 | 13 | 8 | 12 | 33 | 2 | 5 |
| ku | 73 | 13 | 8 | 12 | 33 | 3 | 5 |
| kuMix | 78 | 14 | 8 | 12 | 34 | 2 | 5 |
| ensemble | 71 | 17 | 8 | 12 | 37 | 5 | 5 |
| ensembleMix | 79 | 14 | 8 | 12 | 34 | 2 | 4 |
| verified | 78 | 14 | 8 | 12 | 34 | 2 | 5 |
| loraBase | 48 | 12 | 8 | 12 | 32 | 0 | 4 |
| lora | 77 | 14 | 8 | 13 | 35 | 3 | 6 |
| nf4Base | 48 | 12 | 8 | 12 | 32 | 0 | 4 |
| nf4 | 76 | 14 | 8 | 13 | 35 | 3 | 6 |

chi = unverändert, old = alter Sollwertkopf, gold = alle Sollwerte. ka/ku/ensemble = weiche Signale der jeweiligen Lehrer für die Erweiterung, Mix = gemischt, verified = beide korrekt. loraBase und nf4Base sind die zwei Vergleichsprojektionen ohne Anpassung. Replay sind acht bekannte, separat nachgeladene Fragen der vorherigen Gegencheck-Reihe. Sie zählen nicht zu den 64 Tests. Die Bitfolgen in den Messdaten folgen cases() plus data().

**Entscheidung:** Das Ensemble erreicht 37/64 statt 32/64 bei Chi, aber nur 12/24 auf den frischen Fragen und nur 5/32 vollständig richtige Paare. Kein Beleg für allgemeine Übertragung. Die beiden LoRA-Varianten erreichen je 35/64 und 13/24 frisch. Keine belastbare Überlegenheit der NF4-Variante. Bei fünf Initialisierungen je 35/64; maximaler numerischer Gradientenfehler 3,63 × 10⁻¹¹. Die rekonstruierte FP32-Projektion und die Host-Logitdifferenz korrelieren mit rund 0,9987, ohne Wechsel der binären Entscheidung. Kein Nachweis einer bitidentischen Rekonstruktion.

**Sensitivität:** Der Vorlauf mit Präfixwiederverwendung erreicht 39/64 beim Ensemble. Kein Wechsel der binären Ausgangsentscheidungen, aber zum Teil erhebliche Abweichungen der Logitdifferenzen (bis 6,00 bei Ka). Kein Nachweis, welche numerische Ursache dafür verantwortlich ist. Maßgeblich ist der Lauf ohne gemeinsame Präfixe. Zeiten für die zusätzliche Merkmalserfassung inklusive Hoststart: Chi 72 Zeilen 37,7 s; Ka bzw. Kū je 48 Zeilen 49,8 bzw. 122,4 s. Keine mobilen Latenzwerte.

Als Nächstes: neue Paaraufgaben aus unabhängigen Quellen mit vertauschten Bedingungen, variierter Satzrichtung und eigener Testgruppe für unlösbare Fragen. Nicht auf die ausgewerteten Prüffragen nachtrainieren.

## Welche Frage der Versuch beantwortet

Kann Chi auf binären Entscheidungen mehr auf neue Formulierungen übertragen, wenn Ka, Kū oder beide einen Teil der Trainingssignale liefern? Und kann ein kleiner, faktorisierter Eingriff in die Ausgabeschicht dasselbe leisten? Der Vergleich misst **nicht** die Qualität frei formulierter Antworten. Nur die Differenz der Logits für Yes und No zählt; Gleichstand zählt als No. Das ist keine Konfidenzmessung für den ganzen Wortschatz.

## Daten und Trennung

- Alt: 48 Trainingsbeispiele, 24 Transferfragen und 16 Additionsfragen aus dem [vorigen Generator](../../scripts/godai-bench/chi_adapt_data.py). Die früher unbekannte Familie Addition ist jetzt Teil des Trainings; ihre 16 alten Aufgaben sind nur noch ein Regressionstest.
- [Erweiterung](../../scripts/godai-bench/chi_teachers_data.py): 48 weitere Trainingsfragen zu Addition, Größenvergleich und notwendigen Bedingungen, 24 neue Transferfragen mit anderen Namen, Zahlen und Formulierungen. Keine identischen Fragen über die 160 Zeilen. Die zwei Sprachen und Varianten derselben Szenarien sind nicht statistisch unabhängig. Keine extern verblindete Studie.
- Die 64 Testzeilen bilden 32 Paare mit gegenteiligen Sollwerten. Ein Paar zählt nur bei zwei Treffern. Der Versuch bleibt bewusst binär, deutsch/englisch, mit englischen Antworttokens. Die Modelle erhalten nie das Sollfeld. Keine privaten Chats, Kontakte, Konten oder Nutzerdaten.
- [Modellpins](../../godai/model-candidates.json) per SHA-256 geprüft. Qwen3-GGUF 0.6B, 1.7B, 4B. Im neuen Lauf erhalten die beiden Lehrer nur dieselben 48 zusätzlichen Trainingsfragen. Das alte Chi-Merkmalsarchiv wird wiederverwendet.

## Verfahren

[Auswertung](../../scripts/godai-bench/chi_teachers_fit.py): Alle linearen Köpfe lernen die ursprünglichen 48 Sollwerte. Nur der alte Vergleichskopf stoppt dort. Die Erweiterungen nutzen für die 48 neuen Zeilen entweder die Sollwerte, die mit Temperatur 2 geglätteten Lehrersignale oder deren Mittelwert. Mischtraining: 75 % Sollwert, 25 % Lehrersignal. Bei „geprüft“ fließen Lehrersignale nur ein, wenn beide Lehrer die richtige Klasse wählen. Der Rest bleibt beaufsichtigt. Keine Testzeile bestimmt Normalisierung, Zielwert oder Trainingsdauer.

[LoRA-Prüfung](../../scripts/godai-bench/chi_low_rank.py): [ChiOutput.cpp](../../scripts/godai-bench/ChiOutput.cpp) liest zwei Zeilen aus dem geteilten Q6_K-Tensor token_embd.weight. Die Q4_K_M-Datei besteht nicht ausschließlich aus 4-Bit-Tensoren. Die ausgelesenen Zeilen werden in FP32 rekonstruiert. Ein lernbares Produkt A (1024×1) mal B (1×2) wird nur für die Projektion addiert, nicht für das Eingabe-Embedding. 1026 Parameter, 4104 Nutzbytes pro Adapter. Adam, 150 Vollbatch-Schritte, Lernrate 0,002, Seed 42. Nur geprüfte Sollwerte. Keine Veränderung der Originale.

Der zweite Versuch packt die beiden rekonstruierten Zeilen neu in 4-Bit-NF4-Blöcke à 64 Werte mit FP32-Skalierung (1152 Bytes, inklusive Skalen) und entpackt sie für die Rechnung. Das ist eine **QLoRA-Teilprüfung**, kein QLoRA-Lauf des gesamten Netzes. Keine doppelte Skalenquantisierung, kein Training in Attention oder MLP, kein Gradient durch den eingefrorenen Transformer. Die erneute Quantisierung aus Q6_K ist kein Ersatz für ein unquantisiertes Ausgangsmodell. Die zwei eingefrorenen Projektionen werden deshalb auch separat ohne Adapter gemessen.

## Reproduktion

In leeren Laborordnern mit vorhandenen Werkzeugen, keine Paketauflösung. Den Host wie in der ersten Versuchsreihe bauen: einmal [ChiFeatures.cpp](../../scripts/godai-bench/ChiFeatures.cpp) nach LAB/features, einmal ChiOutput.cpp nach LAB/output. Bei OLD die frühere chi.npz nutzen oder mit chi_adapt_data.py neu erzeugen. LAB und OUT müssen existieren, alle erzeugten Dateien werden exklusiv angelegt.

```sh
python3 -B scripts/godai-bench/chi_teachers_data.py "$LAB" "$MODELLE" ku
python3 -B scripts/godai-bench/chi_teachers_data.py "$LAB" "$MODELLE" ka
python3 -B scripts/godai-bench/chi_teachers_data.py "$LAB" "$MODELLE" chi
python3 -B scripts/godai-bench/chi_teachers_fit.py "$OLD" "$LAB" "$MODELLE" "$OUT"
python3 -B scripts/godai-bench/chi_teachers_check.py "$OLD" "$LAB" "$MODELLE" "$OUT"
```

[Kontrollen](../../scripts/godai-bench/chi_teachers_check.py): alle NF4-Codes in beiden Halbbytes, numerische Gradienten beider Faktoren, unveränderte Projektion, gespeicherte Adapter gegen Wiederholung und Startwerte 42, 13, 71, 151, 257. Die fünf Läufe variieren die Initialisierung, nicht die Daten.

Für den Zusatzvergleich zusätzlich OLD/chi-replay.npz wie im ersten Versuch bereitstellen. Für den separaten Sensitivitätslauf PREFIX ein eigenes leeres Verzeichnis mit denselben zwei Laborprogrammen verwenden und nur dort GODAI_SYNTHETIC_PREFIX=1 für die drei Extraktionen setzen. Der Hauptlauf erfolgt ohne diese Variable. Die Wiederverwendung des identischen Tokenanfangs betrifft nur das synthetische Laborprogramm. [Vergleich](../../scripts/godai-bench/chi_teachers_compare.py) mit OLD, PREFIX, LAB und MODELLE als Argumenten; dafür die Ausgaben von Training und Extraktion jeweils zusammen in PREFIX bzw. LAB ablegen.

## Grenzen der mobilen Integration

Androids [Standardadapter](../../godai/core/android/qwen/GodaiDeviceModel.kt) verwendet den ONNX-Generator, dessen lokales Paket Logits und KV-Zustände ausgibt, nicht den für diesen Adapter erforderlichen letzten Merkmalsvektor. Der [iOS-Standardpfad](../../Skydown%20App/Services/AI/GodaiDeviceModel.swift) nutzt das Apple-Systemmodell. Keiner dieser Pfade übernimmt hier GGUF-Adapter. Der [SDK-Laborpfad](../../godai/sdk/MODELS.md) bleibt unverändert. Der reine NPZ-Export ist kein installierbares LoRA-Modell.

Werkzeugprüfung: In der vorhandenen separaten Yotta-Laufzeit sind torch und MLX auffindbar, nicht aber PEFT, bitsandbytes oder mlx_lm. Im benutzten Modellordner liegen quantisierte GGUF-Dateien. Die Messung verwendet vorhandenes NumPy und den vorhandenen lokalen llama.cpp-Build. Aus diesen Befunden folgt keine generelle Aussage, dass vollständiges Training auf dem Mac unmöglich wäre.
