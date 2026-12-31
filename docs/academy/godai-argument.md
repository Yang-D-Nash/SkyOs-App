# GODAI · Schlussfolgerungen und Entscheidungen · 31.12.2026

Lokaler Stand main auf Basis 8a320e73. [Messprotokoll](godai-argument-results.json).

GodaiArgument in GodaiProof prüft über GodaiEvidence vor dem Modellpfad auch ohne gespeicherte Personenfakten. Nur die aktuelle Eingabe bzw. bei einer Anschlussfrage die unmittelbar vorige Nutzereingabe. Keine Modellantwort als Beleg. Kein zusätzlicher Speicher oder Dienst.

## Geltungsbereich Deutsch und Englisch

- „Wenn Toncheck und Freigabe, dann Export. Toncheck. Folgt daraus, dass Export?“ → nicht belegt. Positive Wenn-dann-Regeln, bis 14 Sätze und vier Voraussetzungen pro Regel, identische Begriffe, kein Umkehrschluss. Zyklen erzeugen ohne Ausgangsfakt keine Belege. Antwort zeigt den letzten Schritt, keinen vollständigen Beweis. Keine allgemeine semantische Gleichsetzung, Negationslogik oder Validierung der Prämissen.
- Bei erkannten Fragen nach zeitlicher Abfolge: alternative Ursachen und Vergleich ohne Änderung erfragen. Keine kausale Schätzung. Freie Umkehrschlussfragen erhalten einen Prüfhinweis, keine automatische Beweisbehauptung.
- „Ich habe 800 Euro und vier Tage. Rot kostet 750 Euro und dauert fünf Tage. Blau kostet 780 Euro und dauert drei Tage. Was passt?“ → Blau. Zwei bis acht Optionen, ganze Euro und Tage, begrenzte Satzmuster. Kein zulässiges Angebot, eindeutige Dominanz und Zielkonflikt/Gleichstand werden getrennt. Nur Kosten und Dauer; keine Transaktion.
- Unbekannte Formulierungen können im bisherigen generativen Pfad landen. Keine allgemeine Korrektheitsgarantie. Keine Änderung der Gewichte.

## Messung auf Yotta

Unabhängige Sollberechnung, kein extern erstellter Blindtest. scripts/godai-bench/reasoning_oracle.py berechnet pro Seed 120 Schlussfolgerungen durch vollständige Enumeration von 32 Wahrheitsbelegungen statt Vorwärtsverkettung. 80 Entscheidungen vergleichen getrennte Minima statt paarweiser Dominanz. Die Eingabegrammatik ist bekannt; neue Namen-/Regelkombinationen sind keine 600 unabhängigen Sprachaufgaben.

Reproduktion: python3 -B scripts/godai-bench/reasoning_oracle.py SEED NEUER_PFAD.tsv (dritter Seed zusätzlich --prose). Seeds und SHA-256 im Protokoll. TSV an Evidence.swift und Evidence.java übergeben; zusätzlich erste Spalte als erwarteten Antwortanfang prüfen, Ausgaben zeilenweise vergleichen. Alle drei Serien je 200/200, Swift und Kotlin wortgleich. Bewertet wurde die Entscheidung, nicht die Vollständigkeit jeder Begründung.

Je Plattform 18/18 in phase04-argument.tsv, 5/5 Routing-Erwartungen in phase04-argument-coverage.tsv, 139 Gedächtnisfälle sowie 27 + 8 + 12 frühere Belegfälle. Tilde bedeutet keine Übernahme. Beim ersten Vergleich scheiterte Kotlin am Umlaut in „fünf“; beide Parser verwenden nun explizite Unicode-Buchstaben.

## Freie Gegenprobe und Grenzen

phase04-argument-free.json am lokalen GGUF-Host, ohne Kontrolle. Rohausgabe im Protokoll: FAIL bedeutet Abweichung vom exakten Wortlaut, nicht notwendig inhaltlich falsch. Chi behauptete eine Ursache, bejahte den Umkehrschluss und verwechselte Kosten mit Geschwindigkeit. Ka wählte Blau, Kū dagegen das zu langsame Rot. Ka beantwortete den Preis-/Zeitvergleich vollständig. Die Kontrollschicht übernahm zuerst keine der fünf Fragen; nach Anpassung zwei (Umbau, Drehbudget). Diese zwei sind Entwicklungsfälle. Die übrigen drei (Segelboot, getrennter Preis-/Zeitvergleich, Birke) bleiben Modellaufgaben. Kein Nachweis einer allgemeinen Steigerung der freien Modellintelligenz.

Eigenständiges GODAI: Android Debug Kotlin/Java offline kompiliert, iOS Debug generisch unsigniert gebaut (Xcode-Hinweis zur Version des Geräteplatzhalters). Keine vollständige SKYDOWN-App- oder Geräteabnahme, kein Apple-Systemmodell-/ONNX-End-to-End-Test.
