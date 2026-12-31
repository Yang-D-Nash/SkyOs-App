# GODAI Embedding V12 · 31.12.2026

Separate lokale Forschungsvariante in Swift und Kotlin, erzeugt aus
[V11](../v11-checks/README.md) mit [generate.py](generate.py).
Die Gewichte von V10 und die Konfidenzeinstufung von V11 bleiben unverändert.

## Verwendung und Grenzen

Eine Instanz von GodaiEmbeddingV12 pro privater Sitzung. Die öffentliche
Verwendung folgt V11. Das zusätzliche Feld `Request.resolvedByContext`
zeigt, ob die neue Regel bei begin den Bezug hergestellt hat. Bestehende
Rückfragemuster können weiterhin reference liefern, ohne das Feld zu setzen.
Die statischen Methoden encode und confidence verwenden keinen Verlauf.
Bei needsContext wie bisher eine Präzisierung über begin verarbeiten.

Nur eine mit finish bestätigte Antwort aus dem unmittelbar vorigen
Schritt kann die neue Regel auslösen. Sie verwendet den vorhandenen
Themenvektor und das Profil. Antworttext wird nicht analysiert. Bei
genau einer gemeinsamen Domäne mit jeweils mindestens 0,80 Kosinusähnlichkeit
prüft V12 die Frage gegen [Themenbegriffe](cues.txt) und [erlaubte
Begleitwörter](fillers.txt). Die Eingabe muss aus drei bis 16 Wörtern
bestehen, mit einem Fragezeichen enden und höchstens 160 UTF-8-Bytes
umfassen. Explizite Anschlüsse wie „Und bei …?“ brauchen einen Hinweis.
Sonst braucht V12 mindestens zwei verschiedene Hinweise und eine offene,
schwache oder mehrdeutige Zuordnung. Bei verbundenen Begriffen müssen
beide Seiten zum Thema passen. Konflikte der ursprünglichen Themenwahl,
fremde starke Begriffe und unbekannte Inhaltswörter sperren diese Regel.

Die neue Entscheidung nutzt höchstens die ersten zwei Anschlussstufen.
Die separaten V9-Regeln bleiben für konkrete Rückfragen bis Stufe vier
erhalten. Ohne passende Evidenz gilt der V11-Pfad. Der neue Bezug erlischt
bei Themenwechsel, Abbruch, Profiländerung oder Löschen. V11 kann bei
expliziter Rückkehr unabhängig davon frühere Themen wieder aufgreifen.

## Lokale Wiederholung

Wie bei [V7](../v7-checks/README.md) in der isolierten Testumgebung mit
vorhandenen lokalen Bibliotheken, JAVA_HOME und GODAI_INCLUDE zunächst
`python3 -B v12-checks/generate.py`, dann `bash v12-checks/run.sh` ausführen.
Die Treiber verwenden den historischen Opcode v6 für die jeweilige Version
und trace für die neue Kennzeichnung. Die erneute Quellgenerierung
ergab identische Prüfsummen.

## Ergebnisse

[64 neue Anschlussfragen](context.txt) und [32 Kontrollfragen](negative.txt)
in Deutsch und Englisch wurden nach dem Festschreiben der Regeln erstellt.
Die Fälle sind synthetisch und wurden mit Kenntnis der Regeln formuliert.
Als Treffer gilt nur das richtige Thema einschließlich der unmittelbar
vorigen Antwortmarke bei Tiefe eins. Die erwarteten Antworten sind
synthetische Kennungen. Inhaltliche Antwortqualität und mobile Abnahme
sind offen.

| [Messung](../v12-results.json) | V11 | V12 |
|---|---:|---:|
| Passendes Profil mit bestätigter Antwort | 3/64 | 44/64 |
| Richtiger Einstieg über eine V11-Frage | 54/64 | 54/64 |
| Richtiger Einstieg und anschließender Bezug | 3/64 | 38/64 |
| Unpassender Vorverlauf mit altem Bezug | 0/64 | 0/64 |
| Fehlender Vorverlauf mit altem Bezug | 0/64 | 0/64 |
| Irreführende Kontrollfragen mit altem Bezug | 0/32 | 0/32 |

41 zusätzliche Treffer bei vorgegebenem Thema sind durch resolvedByContext
gekennzeichnet. Bei 20 Fragen fehlte der erwartete Bezug, etwa bei „Und bei
den Setzlingen?“. Ein Grund ist die enge Auswahl grammatischer Wortformen.
Die zwei bekannten Entwicklungsfälle zu Zeitleiste und Mikrofon wurden mit
passendem vorherigem Thema aufgelöst. Die zweite Messung kombiniert
dieselben 64 Fragen mit bereits vorhandenen Einstiegen und vier Profilen.
Sie ist kein unabhängiger zweiter Fragensatz.

Swift auf macOS ARM64 und Kotlin/JVM mit lokalem JNI lieferten gleiche
Entscheidungen, Antwortmarken und Tiefen. Die bestehenden 606
Zustandsprüfungen, 118 Aktionen zu Rückfragen, 24 Konfliktaktionen
und 67 zusätzliche Aktionen zu Sitzungsgrenzen bestanden. Die 33
Klassenwerte für 1.888 Eingaben stimmten mit Python überein. Alle
protokollierten Ergebnisse des V11-Vergleichs mit 112 Fragen und
des V9-Langdialogs blieben erhalten. Damit bleiben auch vier
unerwünschte Zuordnungen auf den 48 V11-Kontrollfragen bestehen.
