# GODAI Embedding V10 · 31.12.2026

Lokale Forschungsvariante für Swift und Kotlin. Die öffentliche Bedienung
von GodaiEmbeddingV10 folgt [V9](../v9-checks/README.md). Pro privater
Sitzung eine eigene Instanz verwenden. Konflikte, Befehle, erkannte
Rückfragen und vorhandene Themenentscheidungen bleiben vorrangig.
Für offene Einzelfragen mit mindestens vier verschiedenen Wörtern
ohne die gesperrten Verbindungen darf der gelernte Klassifikator eine
fehlende Zuordnung ergänzen. Ein Treffer liefert den bestehenden
24-dimensionalen Profilvektor. Die V5-Vektoren bleiben unverändert.
Es gibt kein Training während einer Unterhaltung und keine Modellabfrage
über das Netz.

## Methode und Daten

[train.py](train.py) lernt aus 1.472 lokal beschrifteten synthetischen
Beispielen. Pro Thema gibt es 41 Beispiele. Weitere 160 gehören zur
Ablehnungsklasse für gemischte und fachfremde Anfragen. Die Eingaben
stammen aus embedding-checks/corpus.txt, v5-checks/paraphrases.txt,
den Fragen von holdout-, generalization- und indirect-checks sowie den
V7- und V8-Fragen. Frühere Testdaten sind damit für V10 Entwicklungsdaten.
Private Chats und Nutzerdaten werden nicht eingelesen.

Die 8.654 Merkmale sind Wörter und Folgen von vier Buchstaben.
Das Training zählt das Auftreten je Dokument und Klasse. Es gewichtet
die positive logarithmische Abweichung vom Klassenanteil mit Glättung
und einer Abschwächung seltener Beobachtungen. Merkmale in mehr als
acht Klassen entfallen. Ganzzahlige Gewichte sind direkt in beiden
Quellen eingebettet. Ganze Wörter zählen doppelt. Wortteile sind
je Wort und Klasse auf 170 Punkte begrenzt.

Die [Kalibrierung](fit.json) nutzt separat 320 Fragen aus v5-checks
und quality-v6 nach normalisiertem Dublettenabgleich. Für die Suche
zählt ein Treffer +1 und eine Fehlzuordnung −5. Die Siegerklasse
benötigt 370 Punkte und 290 Punkte Vorsprung. Auch eine zweite Klasse
ab 370 Punkten oder die Ablehnungsklasse als Sieger verhindert die
Zuordnung. Die Punktwerte sind keine Wahrscheinlichkeiten.

## Abschlusstest

[96 neue Fragen](novel.txt) wurden nach Festschreiben der Gewichte
und Grenzwerte erstellt. Deutsch und Englisch sind gleich vertreten.
Je zwei Fragen pro Thema sowie 16 fachfremde und 16 gemischte Fragen.
Keine normalisierten Textduplikate mit Training oder Kalibrierung.
Die Fragen wurden mit Kenntnis der Themen erzeugt. Die Stichprobe
erlaubt keine Schätzung für reale Nutzung.

| [Ergebnisse](../v10-results.json) | V9 | V10 |
|---|---:|---:|
| Richtige Zuordnung unter 32 Profilen | 50/64 | 54/64 |
| Keine Zuordnung bei bekanntem Ziel | 14/64 | 10/64 |
| Falsches Ziel bei bekanntem Thema | 0/64 | 0/64 |
| Richtiger Wechsel unter vier Profilen | 47/64 | 51/64 |
| Wechsel und beide erwarteten Antwortmarken | 41/64 | 44/64 |
| Unerwünschte Zuordnung bei Kontrollfragen | 8/32 | 8/32 |

Die vier neuen Treffer betreffen Meer, Licht, Drehort und Wandern.
Die 8 unerwünschten Einzelzuordnungen verteilen sich auf 3 fachfremde
und 5 gemischte Fragen. Die Dialoge nutzen bekannte V7-Anschlussfragen.
Bei vier aufeinanderfolgenden Rückfragen im bisherigen V9-Test bleiben
beide Versionen bei 22/32. Gemessen wird die Referenzübergabe mit
synthetischen Markierungen. Die Qualität generierter Antworten ist offen.

Der gelernte Klassifikator allein lieferte über die 96 Fragen
42 richtige Zuordnungen, 3 falsche und 51 Enthaltungen. Der Vergleich
mit V9 misst den kombinierten Router. Swift auf macOS ARM64 und
Kotlin/JVM über JNI stimmten mit Python bei allen 33 Ganzzahlwerten
und der Klassenauswahl für 1.888 Eingaben überein. Beide bestanden die
606 Zustandsprüfungen, 24 Konfliktaktionen und 110 Aktionen zu Rückfragen.
Keine mobile Abnahme und keine Messung des Speicherbedarfs auf Geräten.

## Wiederholung

In einer isolierten Routing-Testumgebung gemäß [V7](../v7-checks/README.md)
mit den vorhandenen lokalen Bibliotheken, JAVA_HOME und GODAI_INCLUDE
zuerst `python3 -B v10-checks/train.py` ausführen. Dies erzeugt beide
V10-Quellen und fit.json neu. Anschließend `bash v10-checks/run.sh`
für Vergleich, Zustandsprüfungen und Score-Abgleich verwenden. Der
historische Treiber-Opcode v6 bezeichnet die jeweils geprüfte Version.
Erneutes Training und die Wiederholung der Messungen lieferten identische
Prüfsummen für Quellen, Kalibrierung und Ergebnisdatei.
