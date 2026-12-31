# GODAI Embedding V19 · 31.12.2026

Lokale Forschungsvariante für Swift und Kotlin. Pro Sitzung eine Instanz
von `GodaiEmbeddingV19` mit der [V18-Schnittstelle](../v18-checks/README.md)
verwenden. Der Aufrufer registriert Themenprofile, verarbeitet `begin`
und bestätigt oder verwirft die Anfrage mit `finish` oder `cancel`.
Keine Hostintegration.

## Verfahren

Der [Generator](generate.py) übernimmt V18. Zusätzliche
[Fachbegriffe und Wortpaare](coverage.txt) ergänzen die 32 Themen.
Die Regel verlangt mindestens drei verschiedene Wörter und genau ein
passendes Thema aus der neuen Tabelle. Bei einer Verbindung wie „und“
oder „or“ bleibt die neue Regel aus. Die bisherige starke Zuordnung
und die Konfliktprüfung haben Vorrang. Ein passender neuer Hinweis zählt
bei der Konfidenzprüfung als Anker. Der bisherige Ablehnungswert bleibt
aktiv. Die Gewichte und der 24-dimensionale Vektorraum sind unverändert.

Für kurze Rückfragen nach einer bestätigten Antwort können weitere
[Beschreibungen](details.txt) ausgeblendet werden. Die restlichen
Inhaltswörter müssen gemeinsam zu einer Gegenstandsgruppe des aktiven
Themas passen. Grammatik, Konfliktprüfung und Sitzungsgrenzen bleiben
aktiv. Der Originaltext bleibt erhalten. Kotlin entfernt bei der
Wortaufteilung vor der Merkmalsprüfung wie Swift leere Elemente.
Es gibt keine neuen gespeicherten Gesprächsinhalte und kein
Training mit privaten Eingaben.

## Entwicklungsvergleich

Die 1.024 Fragen aus dem [Benchmark V18](../intelligence-v18/README.md)
waren beim Erstellen der Regeln bekannt. Die [Wiederholung](replay/results.json)
misst den Fortschritt auf diesen Beispielen. Die Daten eignen sich nicht
als unabhängige Schätzung der allgemeinen Genauigkeit.

| Messung | V18 | V19 |
|---|---:|---:|
| Direkte Themenzuordnung | 170/256 | 237/256 |
| Indirekte Themenzuordnung | 72/256 | 205/256 |
| Richtiger Wechsel bei indirekter Frage und vier Profilen | 65/256 | 192/256 |
| Erster Bezug nach vorgegebenem Profil | 38/128 | 83/128 |
| Beide Bezüge nach vorgegebenem Profil | 20/128 | 40/128 |
| Freier Einstieg und beide Bezüge | 15/128 | 38/128 |
| Enthaltung bei Mischfragen und Fremdthemen | 248/256 | 248/256 |
| Plattformunterschiede bei Schreibvarianten | 2/1024 | 0/1024 |

Von den 128 frei begonnenen Folgen scheiterten 11 am Einstieg, 41 am
ersten Bezug und 38 am zweiten. Die [Leerzeichenprüfung](replay/diagnostic.json)
lieferte bei allen 64 Kombinationen einen Vektor auf beiden Plattformen.
Die beiden ursprünglichen Fragen betreffen den Regionalexpress und eine
Keramikschale. Im Hauptlauf waren die Vektoren der Originale identisch.

## Weitere Prüfungen

* [160 gezielte Fälle](fresh.json) mit neuen Formulierungen. Von 64 indirekten
  Fragen erkennt V19 58 gegenüber 38 in V18. Bei den übrigen sechs enthält
  sich V19. Von 64 Rückfragen nach bestätigtem Profil gelingen 53 gegenüber
  11. Keine Antwortmarke in je 64 fremden und leeren Kontexten. Beide
  Versionen enthalten sich in allen 32 Misch- und Fremdfragen. Die Fragen
  wurden in Kenntnis der Regeln erstellt.
* [64 schwierigere Fälle](challenge.json). Bei 32 freieren Umschreibungen
  erreichen beide Versionen 9 richtige, 2 falsche und 21 ausgelassene
  Zuordnungen. Bei 32 mehrdeutigen Kontrollen enthalten sich beide 25-mal.
  Drei zusätzliche Fehlzuordnungen des ersten V19-Laufs führten zu
  engeren Wortpaaren für Python, Venus und distribution. Auch die einzelne
  Zeitleiste wurde nach einem Fehler beim Erreichen der Sitzungstiefe
  als allgemeiner Hinweis entfernt. Diese Fälle sind Entwicklungsdaten.
* [64 letzte Fälle](final.json) nach den Korrekturen. Bei 32 neuen
  Fachfragen mit deutlichen Hinweisen steigt die Trefferzahl von 20 auf
  32. Bei 32 Gegenproben sinkt die Zahl erwarteter Enthaltungen von 27
  auf 25. Eine Kontrollfrage zur Tonart einer Durtonleiter war fälschlich
  als fachfremd markiert. Die Rohdaten bleiben erhalten. Ohne diese
  Frage sind es 26/31 gegenüber 25/31. V19 ordnet das Logo auf einer
  Briefmarke zusätzlich dem Design zu. Die Trennung zwischen gemeinter
  und wörtlich möglicher Bedeutung ist damit weiterhin unvollständig.

Die Stichproben sind synthetisch und keine Feldstudie. Bei den
[Regressionstests](../v19-results.json) blieben alle bisher erfolgreichen
71/84 und 28/32 passenden Bezüge erhalten. Keine falschen Bezüge bei
den zugehörigen 116 Grammatikfehlern und 32 unpassenden Handlungen.
Von 64 Dialogen aus V16 gelangen 47 vollständig gegenüber 44 in V18.
Die ältere V15-Reihe bleibt bei 52/64, einschließlich der bekannten
mehrdeutigen Gegenprobe zum Teig. In der V11-Reihe wurde eine zusätzliche
Layoutfrage richtig erkannt. Die V9-Langdialoge blieben identisch.
606 Zustandsprüfungen, 118 Rückfrageaktionen, 67 Aktionen an
Sitzungsgrenzen und 24 Konfliktaktionen bestanden.

## Wiederholung

In einer isolierten Kopie der Forschungsdateien mit den lokalen
Bibliotheken gemäß [V7](../v7-checks/README.md), JAVA_HOME und
GODAI_INCLUDE im Routing-Verzeichnis ausführen.

```sh
python3 -B v19-checks/generate.py
bash v19-checks/run.sh
for test in fresh challenge final diagnostic benchmark
do
    python3 -B "v19-checks/$test.py"
done
```

Die Quellgenerierung lieferte identische Prüfsummen. Getestet wurden
Swift auf macOS ARM64 und Kotlin/JVM mit lokalem JNI. Die Prüfungen
betreffen Zuordnung und Bezüge. Die mobile Abnahme und die fachliche
Bewertung generierter Antworten bleiben offen.
