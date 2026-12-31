# GODAI Embedding V13 · 31.12.2026

Lokale Forschungsvariante für Deutsch und Englisch. Die Verwendung folgt
[V12](../v12-checks/README.md) mit GodaiEmbeddingV13 pro privater Sitzung.
Die neue Regel ergänzt canResolve in begin. resolvedByContext kennzeichnet
alle über V12 oder V13 hergestellten Kontextbezüge. Die statischen Methoden
encode und confidence sowie die Gewichte von V10 bleiben unverändert.

## Verfahren

[generate.py](generate.py) erzeugt beide Varianten aus V12. Gemeinsame
Quellen sind das [Lexikon](lexicon.txt), [Dativformen](dative.txt),
[Satzmuster](grammar.txt), [Kurzformen](expand.txt), [Funktionswörter](grammar-words.txt),
[Attribute](qualifiers.txt), [Verben](actions.txt) und [mehrdeutige Wörter](generic.txt).
Die Domäne wird über Wortformen und thematisch verwandte Begriffe bestimmt.
Nur die interne Prüfung normalisiert Schreibweisen. Der Dialog erhält die
unveränderte Eingabe. Die Erkennung umfasst ausgewählte Formen in 32 Themen.

Die zusätzliche Regel verlangt eine unmittelbar zuvor bestätigte Antwort
mit passendem Profil. Sie berücksichtigt höchstens die ersten zwei
Anschlussstufen und Fragen mit maximal 160 UTF-8-Bytes und drei bis
16 Wörtern nach Auflösung der Kurzformen. Bei einem expliziten Anschluss
wie „Wie sieht’s mit … aus?“ reicht ein eindeutiger Themenhinweis.
Die übrigen Inhalte müssen zum Thema passen. Konkurrierende Themen,
fremde starke Begriffe und unbekannte Inhaltswörter sperren diese
Erweiterung. Die bisherigen V12-Entscheidungen haben Vorrang.

## Vergleich

[64 neue Fragen](fresh.txt), je eine pro Sprache und Thema, sowie
[32 Gegenbeispiele](negative.txt) wurden nach dem Festschreiben der Regeln
mit Kenntnis der Regeln erstellt. Die V12-Fragen dienten zur Entwicklung.
Der Vergleich misst den Bezug auf eine synthetische Antwortmarke bei
Tiefe eins im richtigen Thema. Die Variante mit natürlichem Einstieg
kombiniert die gleichen Rückfragen mit bekannten V11-Fragen und vier
Themenprofilen. Sie ist keine unabhängige zweite Stichprobe.

| [Ergebnisse](../v13-results.json) | V12 | V13 |
|---|---:|---:|
| Neue Rückfragen bei vorgegebenem Thema | 4/64 | 55/64 |
| Richtiger Einstieg über eine V11-Frage | 51/64 | 51/64 |
| Richtiger Einstieg und Bezug auf die vorige Antwort | 3/64 | 45/64 |
| Alte Antwort bei fehlendem Verlauf | 0/64 | 0/64 |
| Alte Antwort bei unpassendem Verlauf | 0/64 | 0/64 |
| Alte Antwort bei irreführenden Begriffen | 0/32 | 0/32 |
| Frühere V12-Rückfragen bei vorgegebenem Thema | 44/64 | 58/64 |
| Frühere V12-Folgen mit natürlichem Einstieg | 38/64 | 49/64 |

Neun der neuen Rückfragen blieben ohne passenden Bezug, etwa „Bei den
Werkbänken, funktioniert das genauso?“ und „What about the later departure?“.
V13 erkannte die zuvor verfehlten Formen „Setzlingen“ und „Funktionen“.

Swift auf macOS ARM64 und Kotlin/JVM mit lokalem JNI stimmten bei den
geprüften Entscheidungen und Antwortmarken überein. Die 606 Zustandsprüfungen,
118 Aktionen zu Rückfragen, 24 Konfliktaktionen und 67 Aktionen zu
Sitzungsgrenzen bestanden. Der Abgleich der 33 Klassenwerte mit Python
umfasste 1.888 Eingaben. Die bisherigen V11-Ergebnisse für 112 Fragen
und die V9-Langdialoge blieben unverändert.

Die Ergebnisse erlauben keine Aussage über allgemeine Sprachkompetenz
oder die Qualität generierter Antworten. Die mobile Abnahme steht aus.

## Wiederholung

In der isolierten Testumgebung gemäß [V7](../v7-checks/README.md)
mit den vorhandenen lokalen Bibliotheken, JAVA_HOME und GODAI_INCLUDE
im kopierten Routing-Verzeichnis `python3 -B v13-checks/generate.py`
und anschließend `bash v13-checks/run.sh` ausführen. Die erneute
Quellgenerierung lieferte identische SHA-256-Prüfsummen.

