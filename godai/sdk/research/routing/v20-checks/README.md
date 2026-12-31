# GODAI Embedding V20 · 31.12.2026

Lokaler Forschungsstand für Deutsch und Englisch. Swift auf macOS ARM64 und Kotlin auf der JVM mit JNI. App und SDK RC.1 bleiben unverändert. Es gibt keine Geräteabnahme und keine Messung der Antwortqualität.

## Bedeutungsdarstellung

Der Generator lernt aus 2.560 normalisierten synthetischen Beispielen. Dazu gehören die Trainingsdaten aus V10, jeweils vier direkte oder indirekte Fragen und die fachfremde Frage pro Zeile der Benchmarks V13 und V18 sowie 128 Wortgruppen in scenes.txt. Bekannte Fehler aus V19 halfen bei der Auswahl der Wortgruppen. Private Dialoge fließen nicht ein. Zur Laufzeit bleiben die Gewichte fest.

6.680 Einträge repräsentieren Wörter und Wortanfänge als dünn besetzte Vektoren über 32 Themen und eine zusätzliche Kategorie für Gegenbelege. Der Generator verbindet die geglätteten Themenhäufigkeiten eines Begriffs (72 %) mit denen gemeinsam auftretender Wörter (28 %). Das Verfahren ist ein überwachtes statistisches Modell ohne tiefes neuronales Netz. Es erfasst weder beliebige neue Themen noch die vollständige Satzbedeutung.

Die neue Zuordnung ergänzt die bisherigen Kandidaten und kann deren Konfidenzprüfung stützen. Die Ausgabe verwendet weiterhin das bestehende 24-dimensionale Themenprofil. Bei 4 bis 24 verschiedenen Wörtern müssen mindestens drei verschiedene Wortanfänge jeweils 31 Punkte beitragen. Das stärkste Thema braucht mindestens 95 Punkte und mindestens das Doppelte jedes Konkurrenzwertes plus 20. Ab 45 Punkten für Gegenbelege entfällt diese Zuordnung. Bestimmte Pronomen, Verknüpfungen und Folgeaktionen sperren sie ebenfalls. Die bisherigen Wege können weiterhin selbst eine Entscheidung treffen.

## Ergebnisse

| Prüfgruppe | V19 | V20 |
| --- | ---: | ---: |
| Schlussprüfung, Thema richtig | 20/32 | 23/32 |
| Schlussprüfung, richtige Enthaltung bei Gegenproben | 28/32 | 28/32 |
| Entwicklung, neue Formulierungen | 33/64 | 47/64 |
| Entwicklung, Gegenproben korrekt | 57/64 | 57/64 |
| Entwicklung, entferntere Formulierungen | 31/64 | 33/64 |
| Bekannte schwierige Fragen aus V19 | 9/32 | 14/32 |
| Vollständige Dialoge im V18-Durchlauf | 38/128 | 38/128 |

Die [Schlussprüfung](last.json) enthält 64 nach Festlegung der Schwellen formulierte synthetische Fragen ohne exakte normalisierte Trainingsduplikate. Pro Thema gibt es eine Frage und eine Gegenprobe. Die Bewertung verlangt mindestens 0,8 Ähnlichkeit und 0,1 Vorsprung. Beide Implementierungen lieferten übereinstimmende Entscheidungen. V20 erkannte zusätzlich Nähen, visuelle Effekte und Sprachlernen in drei Fällen. Neun Themenfragen blieben offen. Beide Versionen ordneten vier Gegenproben falsch zu, etwa den nächtlichen Energieverbrauch eines Kühlschranks dem Wandern. Die kleine, selbst erstellte Stichprobe erlaubt keine allgemeine Genauigkeitsangabe.

Die früheren Messungen mit zwei Hinweisen (two-signals.json und two-distant.json) dienten der Kalibrierung. 51/64 Themen wurden getroffen, zugleich stiegen die Fehlzuordnungen bei den Gegenproben von sieben auf elf. Deshalb verlangt V20 drei Hinweise. Die Entwicklungsdaten sind damit für eine unabhängige Bewertung verbraucht.

Der [V18-Durchlauf](replay/results.json) mit 1.024 Fragen enthält Trainingsmaterial. Er dient der technischen Kontrolle. Bei den Originalen betrug die maximale Vektordifferenz zwischen Swift und Kotlin null. Die [Regression](../v20-results.json) umfasst 606 Zustandsfälle, 118 Begründungen, 67 Grenzfälle und 24 Schutzprüfungen. In den V15-Dialogen bleiben zwei unerwünschte Verknüpfungen in unterschiedlichen Kontrollgruppen bestehen. Die V16-Dialoge erreichen wie zuvor 47/64 vollständige Verläufe.

## Lokal wiederholen

In einer isolierten Arbeitskopie des Routing-Verzeichnisses mit den lokalen Bibliotheken, Headern, JAVA_HOME und GODAI_INCLUDE wie bei V19 ausführen. Die Skripte schreiben generierte Quellen und Ergebnisse in diese Kopie.

```bash
set -e
shasum -a 256 -c v20-checks/training.sha256
python3 -B v20-checks/generate.py
bash v20-checks/run.sh
for test in evaluate distant last diagnostic benchmark
do
    python3 -B "v20-checks/$test.py"
done
```
