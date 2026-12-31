# Gesprächsqualität V6 am 30.12.2026

[Einzelergebnisse](../quality-v6-results.json) aus zwei identischen lokalen Läufen
mit Swift auf macOS ARM64 und Kotlin/JVM mit JNI auf demselben Mac.
Je 5.344 Treiberaktionen einschließlich Aufbau und Zurücksetzen. Alle Entscheidungen,
Antwortmarken und Tiefen stimmen plattformübergreifend überein. Vektorkomponenten
weichen um weniger als 1e-12 ab. Fehlende Vektoren stimmen ebenfalls überein.
Die bestehenden 606 V6-Prüfungen liefen mit null Fehlern.

## Stichprobe

[160 Einstiege](questions.txt) und [32 Rückfragen](followups.txt) wurden vor
der Messung mit Sollthemen und SHA-256 festgelegt. Je zur Hälfte Deutsch und
Englisch. Das Skript prüft auf identische normalisierte Texte innerhalb der
Stichprobe und gegenüber den angegebenen früheren Fragensätzen und Korpora.
Die Fragen wurden mit Kenntnis der Regeln entworfen. Inhaltliche Ähnlichkeiten
sind möglich. Es gibt keine unabhängige externe Bewertung. Manche Sollthemen
sind mehrdeutig, etwa ein wackelnder Rand auf einer Scheibe oder einem Rad.
Keine Anpassung der Gewichte oder Regeln.

## Ergebnisse

Der unveränderte V5-Vektorraum wird gegen alle 32 Profile aus
[holdout-results.json](../holdout-results.json) geprüft. Für eine Zuordnung
gelten Kosinus mindestens 0,80 und Abstand mindestens 0,10.

| Fragen | Richtig | Keine Zuordnung | Anderes Thema |
|---|---:|---:|---:|
| Direkt DE | 25 | 7 | 0 |
| Direkt EN | 20 | 12 | 0 |
| Indirekt DE | 13 | 19 | 0 |
| Indirekt EN | 14 | 14 | 4 |

Bei fachfremden und gemischten Fragen blieb jeweils 15/16 Mal die
Einzelzuordnung aus. Der Reißverschluss wurde Nähen zugeordnet und die
Grammatik mit Schachzügen dem Sprachprofil.

Im Router stehen jeweils vier aufeinanderfolgende Profile zur Auswahl.
Der Start erfolgt in einem anderen Thema mit einer vorherigen Antwort P.
Für einen Treffer muss das Ziel aktiv sein und der Standardpfad erreicht werden.
Beide Versionen wechseln 69/128 Mal richtig, bleiben 58 Mal im Startthema und
wechseln einmal zu Fahrrad statt Keramik. Keine P-Marke wurde in die neue
Frage übernommen. Ein unverändertes Thema bedeutet keine explizite Rückfrage.

| V6 | Ziel erreicht | Zusätzlich Bezug A | Zusätzlich Bezug B |
|---|---:|---:|---:|
| Deutsch | 37/64 | 22/64 | 20/64 |
| Englisch | 32/64 | 18/64 | 14/64 |
| Gesamt | 69/128 | 40/128 | 34/128 |
| Ziel durch Profiltext vorgegeben | 128/128 | 80/128 | 64/128 |

Die erste Rückfrage muss auf die Antwort A zum Einstieg verweisen, die zweite
auf Antwort B zur ersten Rückfrage. Alle Schritte müssen im Zielthema bleiben.
V5 übergab auf diesen Rückfragen in beiden Versuchen 0/128 Mal die erste
erwartete Marke. V6 übergab nach verfehltem Einstieg keine A-Marke.
Je Sprache wurden acht Paare zyklisch verwendet, jedes achtmal. Die 128
Dialoge sind deshalb keine unabhängigen Tests von 128 Rückfrageformen.
Der vorgegebene Einstieg ersetzt die Frage durch die Profilbeschreibung.

Bei den 32 Kontrollfragen gab es zunächst keinen Wechsel. Ein ergänzender
Versuch nach der ersten Auswertung wiederholte jede Kontrolle in allen acht
Vierergruppen inklusive der ursprünglichen Gruppe. Ein Wechsel bei 256
Versuchen, erneut Grammatik mit Schachzügen zum Sprachprofil. Kein alter
Antwortbezug. Die Rotation prüft nur diese Gruppen und Startpositionen.

## Lokale Wiederholung

In einer isolierten Kopie der Routing-Testumgebung wie für v6-checks mit
lokalen Bibliotheken GodaiSDK, core, JNI und classes.jar im Arbeitsverzeichnis
JAVA_HOME auf die Android-Studio-JBR und GODAI_INCLUDE auf das lokale
mobile/include von RC.1 setzen. Dann im kopierten Routing-Verzeichnis
`shasum -a 256 -c quality-v6/sources.sha256` und `bash quality-v6/run.sh`
ausführen. Das Skript setzt den lokalen Android-37.0-Pfad voraus und schreibt
Treiber, Cache und Ergebnis in diese Kopie. T0 bis T31 folgen der Reihenfolge
der Profile. Die Antworten sind synthetische Marken. Inhaltliche Antwortqualität,
Latenz auf Mobilgeräten und reale Nutzungsraten bleiben offen.
