# GODAI · Selbstkontrolle im Gespräch · 31.12.2026 MEZ

Lokaler Arbeitsbaum auf Yotta, Basis main 8a320e73. [Messprotokoll](godai-phase04-transfer-check.json) · [Vorherige Prüfung](godai-phase04-self-check.md)

## Was sich im Gespräch ändert

„Die Mentorin von Mila ist Yuna. Mila arbeitet in Linz. Yuna arbeitet in Hamburg.“
Auf „Wo arbeitet die Mentorin von Mila?“ folgt **Hamburg**. Auch bei „Bist du sicher?“ zählt die ursprüngliche Nutzerangabe, nicht die letzte Modellantwort. Ohne Arbeitsort von Yuna fragt GODAI nach Yuna. Der Arbeitsort von Mila ist kein Ersatz.

Swift und Kotlin nutzen GodaiProof über GodaiEvidence und den flüchtigen Gesprächsspeicher. Bis zu zwei benannte Beziehungen vor dem Zielattribut auf Deutsch oder Englisch. Fehlende Zwischenglieder, Konflikte und Zyklen führen bei erkanntem Pfad zu einer Rückfrage. Einfache Wohn- und Arbeitsorte und ausgewählte Bestätigungsfragen zusätzlich auf Französisch, Spanisch, Italienisch, Portugiesisch, Niederländisch, Polnisch, Türkisch und Japanisch. Pronomen in ausgewählten deutschen und englischen Anschlussfragen benötigen einen eindeutigen Bezug in der unmittelbar vorherigen Nutzerfrage. Kein dauerhafter Verlauf, keine Netzabfrage, kein Training.

## Lokale Ergebnisse je Plattform

- 139 bestehende Gedächtnisfälle. Zusätzlich 27 bisherige Belegfälle, 8 Entwicklungsfälle und 12 Nachfragen einschließlich Themenwechsel und Wiederholung; letztere drei Gruppen wortgleich in Swift und Kotlin.
- Zwei Serien mit je 90 nachträglich erzeugten Varianten: pro Serie 42 exakte Werte, 24 Rückfragen (Fragezeichen), 24 bewusste Nichtentscheidungen (~). Alle 180 Sollentscheidungen erfüllt, Ausgaben identisch. ~ bedeutet Weitergabe an den bisherigen Pfad, keine Garantie gegen eine spätere Falschaussage.
- Reproduktion: python3 -B scripts/godai-bench/evidence_transfer.py ZIELORDNER SEED mit jeweils neuem existierendem Leerordner, Seeds 1476343265 und 2058608559. transfer.tsv wie phase04-evidence.tsv, phase04-proof-dev.tsv und phase04-recheck.tsv an Evidence.swift bzw. Evidence.java übergeben. Vergleich mit dem Messprotokoll in Zeilenreihenfolge. Erste Serie nach Ergänzung der Bestätigungsfragen erneut unverändert geprüft, zweite danach erzeugt.
- Namen, Ablenkungen, Reihenfolge und Verlaufslängen variieren, Aufgabenmuster sind bekannt. Kein unabhängiger Sprachbenchmark. Insbesondere keine umfassende Prüfung von Flexion, Mehrdeutigkeit oder vollständig freien Gesprächen.

## Gegenprobe ohne Kontrolle

Sechs synthetische Aufgaben des ersten Seeds je lokalem GGUF-Modell auf dem Mac, nicht die mobile Laufzeit. Bei den fünf lösbaren Aufgaben traf Chi 4/5, Ka und Kū je 5/5 (inhaltlich, Satzzeichen toleriert; das Rohprotokoll markiert auch Satzzeichen als FAIL). Chi verwechselte im französischen Fall Fina und Dario. Beim fehlenden Wohnort von Milas Editor nannten **alle drei Linz**, obwohl nur Milas Wohnort vorlag. Die gemeinsame Prüfung fragt stattdessen nach Yuna. Keine Änderung der Modellgewichte. Keine Hochrechnung dieser Stichprobe auf allgemeine Intelligenz.

Eigenständiges GODAI: iOS Debug unsigniert für generisches Gerät gebaut (Xcode-Hinweis zur fehlenden Platzhalter-OS-Version), Android Debug Kotlin/Java offline kompiliert. Keine vollständigen SKYDOWN-Builds, physischen Geräte, Apple-Systemmodell- oder Android-ONNX-End-to-End-Tests. Kein Release.
