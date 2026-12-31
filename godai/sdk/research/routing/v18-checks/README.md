# GODAI Embedding V18 · 31.12.2026

Lokale Forschungsvariante für Swift und Kotlin mit der [V17-Schnittstelle](../v17-checks/README.md).
Pro Sitzung eine eigene Instanz von `GodaiEmbeddingV18` verwenden. Der
Aufrufer setzt Themenprofile, verarbeitet `begin` und bestätigt Antworten
mit `finish` oder bricht mit `cancel` ab. Der bestehende Wert
`resolvedByContext` umfasst auch die neue Zuordnung.

## Verfahren

Der [Generator](generate.py) übernimmt V17 und ergänzt die Zuordnung
der zweiten Rückfrage innerhalb eines bestätigten Gesprächs.

* Bei zwei direkt benachbarten englischen Substantiven mit einem ersten
  Wort im Singular bestimmt das zweite Wort die mögliche Handlung.
  So kann bei „camera shutter“ der Verschluss im Vordergrund stehen.
  Die Zuordnung bleibt auf das bestätigte Thema beschränkt.
* Die neue Regel entfernt bis zu drei bekannte [Zusätze](adverbs.txt)
  für die Prüfung einer kurzen Modalfrage oder Bedingung. Die übrigen
  vier Wörter müssen einem bekannten Muster entsprechen. Die ursprüngliche
  Anfrage wird unverändert weitergereicht.
* Eine Handlung muss direkt oder über die [Synonyme](aliases.txt) in der
  passenden Gegenstandsgruppe vorkommen. Für die zusätzliche Zuordnung
  sind eine gespeicherte Gruppe, ein grammatisches Merkmal und die
  unmittelbar zuvor bestätigte erste Rückfrage erforderlich. Die bisherigen
  Konfliktprüfungen liegen davor. Die Grammatikprüfung berücksichtigt
  zusätzlich die um Zusätze verkürzte Form.
* Die Tabellen sind handgeschrieben. Es gibt keine neuen trainierten
  Gewichte und kein Lernen aus privaten Sitzungen. Die Regeln kennen nur
  ausgewählte Satzmuster. Bedeutungsunterschiede zwischen Synonymen und
  die Funktion eines Adverbs werden nicht allgemein aufgelöst.

## Vergleich mit V17

| Messung | V17 | V18 |
|---|---:|---:|
| Passende Rückfragen aus den 84 V17-Paaren | 63/84 | 71/84 |
| Falsche Bezüge bei deren Grammatikfehlern | 0/84 | 0/84 |
| Passende neue Rückfragen nach festem Einstieg | 2/32 | 28/32 |
| Falsche Bezüge bei neuen Grammatikfehlern | 1/32 | 0/32 |
| Falsche Bezüge bei unpassender Handlung | 0/32 | 0/32 |
| Neue Folgen mit frei formuliertem V11-Einstieg vollständig | 2/32 | 21/32 |
| Ältere V16-Dialoge mit festem Einstieg vollständig | 43/64 | 44/64 |
| Ältere V16-Dialoge mit frei formuliertem Einstieg vollständig | 34/64 | 35/64 |

[Hauptlauf](../v18-results.json) und [Zusatzprüfung](transfer.json)
vergleichen die Antwortmarken und die Tiefe der Bezüge. Ein vollständiger
Dialog erfordert den richtigen Einstieg und zwei aufeinanderfolgende
richtige Antwortmarken. Alle zuvor erfolgreichen passenden Bezüge der
84 Paare blieben erhalten. Ein Einstieg dieser Reihe scheiterte in beiden
Versionen. Bei den neuen V11-Einstiegen erkannten beide Versionen 24 von 32.
Die 128 neuen Kontrollläufe ohne Sitzungshistorie, ohne Teilaspekt, nach
Themenwechsel und nach Löschen blieben ohne übernommene Antwortmarke.

Die [neuen Fälle](novel.txt) verwenden bekannte Einstiege und 32 Gruppen
mit jeweils einer passenden, einer grammatisch falschen und einer
inhaltlich unpassenden Rückfrage. Die 96 neuen Varianten wurden nach
Festlegung der Regeln in Kenntnis der Wortlisten geschrieben und normalisiert
gegen die V17-Paare, die V15- und V16-Dialoge, die V16-Kontrastfragen
und den Benchmark aus V13 geprüft. Die Stichprobe zielt auf die neuen
Muster. Aus dem großen Unterschied in dieser Gruppe lässt sich keine
allgemeine Erkennungsrate ableiten.

Vier passende neue Fälle nach festem Einstieg blieben ohne erwarteten
Bezug. Bei der Eröffnungsszene und der Lizenz kam es zur Weitergabe ohne
Bezug, bei der Nadel und den Setzlingen zur Klärung. In der älteren
V15-Kontrolle bleibt die versetzte Frage „Und wenn er zunimmt?“ nach
„Teig“ verknüpft. Dieser Bezug ist grammatisch und inhaltlich plausibel.
Die ältere Frage zum langsameren Laufen wurde wie zuvor auch ohne
genannten Teilaspekt dem Laufprofil zugeordnet.

Die V11-Reihe mit 112 Fällen und die V9-Langdialoge blieben gegenüber V17
unverändert. 606 Zustandsprüfungen, 118 Rückfrageaktionen, 67 Aktionen
an Sitzungsgrenzen und 24 Konfliktaktionen bestanden. Swift auf macOS
ARM64 und Kotlin/JVM mit lokalem JNI lieferten übereinstimmende Entscheidungen.
Mobile Geräte und die Qualität generierter Antworten bleiben ungeprüft.

## Lokale Wiederholung

In einer isolierten Kopie der Forschungsdateien mit vorhandenen Bibliotheken
gemäß [V7](../v7-checks/README.md), JAVA_HOME und GODAI_INCLUDE im
Routing-Verzeichnis ausführen.

```sh
python3 -B v18-checks/generate.py
bash v18-checks/run.sh
python3 -B v18-checks/transfer.py
```

Die erneute Quellgenerierung lieferte identische SHA-256-Prüfsummen.
