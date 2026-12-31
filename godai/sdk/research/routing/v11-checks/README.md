# GODAI Embedding V11 · 31.12.2026

Lokale Forschungsvariante in Swift und Kotlin. Die V10-Gewichte und der
24-dimensionale Vektorraum bleiben unverändert. V11 prüft auch
Themenvorschläge aus den früheren Regeln vor einem automatischen Wechsel.

## Verwendung

Wie bei [V9](../v9-checks/README.md) pro privater Sitzung eine Instanz
von GodaiEmbeddingV11 anlegen. Die statische Methode `confidence(text)`
bewertet die Hinweise auf ein Thema ohne Dialogzustand. Die Stufen sind
keine Wahrscheinlichkeiten und sagen nichts über die Richtigkeit einer
Antwort aus. Für die Verarbeitung bleibt die Entscheidung von begin maßgeblich.

| Stufe | Bedeutung |
|---|---|
| unscored | Keine bewertbare Themenfrage, etwa eine Anschlussfrage |
| weak | Schwache oder widersprüchliche Hinweise auf den Vorschlag |
| ambiguous | Mehrdeutigkeit oder konkurrierende Themen |
| supported | Ausreichende Hinweise für die normale Themenwahl |
| strong | Zusätzliche Bestätigung durch den gelernten Klassifikator |

Bei einer freien Frage mit schwacher Evidenz liefert der aktive Dialog
needsContext mit dem neuen Grund uncertain. Die Rückfrage steht über
reason.prompt(language) auf Deutsch und Englisch bereit. Der Host
übergibt eine Präzisierung anschließend erneut an begin. Bei Mehrdeutigkeit
bleibt der Grund ambiguous. Beide Wege verwerfen den aktiven V9-Antwortbezug.
Befehle, strenge Faktenfragen und Rechenregeln behalten Vorrang.

## Verfahren

[generate.py](generate.py) liest die [V10-Ergebnisse](../v10-results.json).
Aus 416 historischen Fragen mit 291 Einzelzuordnungen wählt es drei
Grenzwerte. Jede verhinderte Fehlzuordnung zählt fünf Punkte, jeder
verlorene Treffer kostet einen Punkt. Die [Kalibrierung](fit.json)
ergab 11 verhinderte Fehler bei 3 verlorenen Treffern in diesen Daten.
Diese Fragen wurden für die Entwicklung verwendet.

V11 vergleicht den Vektor mit den 32 Themenprofilen. Erforderlich sind
mindestens 0,80 Kosinusähnlichkeit und 0,10 Vorsprung. Bei verbundenen
Begriffen zählt ein Konkurrenzwert ab 100, wenn der Vorsprung unter 50
liegt oder weniger als zwei Hinweise das Thema stützen. Ohne starken
Begriff, passende Wortgruppe oder drei passende Begriffe sind mindestens
350 gelernte Punkte und ein Vorsprung über die Summe aus stärkstem
Konkurrenten und Ablehnungsklasse erforderlich. Eine dominante
Ablehnungsklasse ab 100 sperrt die Zuordnung ebenfalls.

## Wiederholung

In einer isolierten Routing-Testumgebung gemäß [V7](../v7-checks/README.md)
mit den vorhandenen lokalen Bibliotheken, JAVA_HOME und GODAI_INCLUDE
im kopierten Routing-Verzeichnis `python3 -B v11-checks/generate.py`
und dann `bash v11-checks/run.sh` ausführen. Die Skripte nutzen die
vorhandenen Trainingsquellen und Testdaten bis V10. Der historische
Opcode v6 bezeichnet die Version des jeweiligen Testtreibers.

## Abschlusstest vom 31.12.2026

[112 neue Fragen](holdback.txt) mit 64 eindeutigen Zielen und je 24
fachfremden und gemischten Fällen. Deutsch und Englisch sind gleich
vertreten. Der normalisierte Dublettenabgleich führte vor der Messung
zum Austausch einer bereits bekannten Frage. Die Regeln standen vor dem
Erstellen des Tests fest. Die Fragen wurden mit Kenntnis der Regeln
synthetisch erstellt. Die Sollzuordnung kann im Einzelfall strittig sein.

| [Ergebnisse](../v11-results.json) | V10 | V11 |
|---|---:|---:|
| Richtige Zuordnung unter 32 Profilen | 58/64 | 56/64 |
| Keine Zuordnung bei bekanntem Ziel | 6/64 | 8/64 |
| Falsches Ziel bei bekanntem Thema | 0/64 | 0/64 |
| Unerwünschte Zuordnung fachfremder Fragen | 3/24 | 2/24 |
| Unerwünschte Einzelzuordnung bei Mischfragen | 10/24 | 2/24 |
| Richtiger Wechsel unter vier Profilen | 53/64 | 51/64 |
| Wechsel und beide erwarteten Antwortmarken | 45/64 | 44/64 |
| Unerwünschter Wechsel in acht Profilgruppen | 8/384 | 4/384 |
| Rückfragen bei denselben Kontrollversuchen | 88/384 | 160/384 |

V11 unterdrückte neun Fehlzuordnungen und zwei richtige Treffer. Die
gewählten Einzelthemen waren in 56/60 Fällen korrekt, gegenüber 58/71
bei V10. Die Stufe strong lag zweimal falsch, darunter die Zuordnung
einer Frage zu Bettwäsche zum Garten. V11 verlor die korrekten Treffer
für das Verlängern eines Clips auf der Zeitleiste und ein Mikrofon für
Sprache und Gesang. Bei vorgegebenem Thema blieben die langen Gespräche
bei 22/32 erfolgreichen Folgen mit vier Rückfragen.

Swift auf macOS ARM64 und Kotlin/JVM mit JNI stimmten bei den geprüften
Stufen, Entscheidungen und Antwortmarken überein. Vektoren wurden mit
Toleranz 1e-12 verglichen. Die 606 Zustandsprüfungen, 118 Aktionen zu
Rückfragen und 24 Konfliktaktionen bestanden. Die 33 Werte des V10-Modells
wurden für 1.888 Eingaben mit Python abgeglichen. Die wiederholte
Kalibrierung und Quellgenerierung ergab dieselben SHA-256-Prüfsummen.
Die Tests bewerten die Themenwahl und Übergabe synthetischer Antworten.
Antwortqualität, Geräteabnahme und Praxishäufigkeiten bleiben offen.
