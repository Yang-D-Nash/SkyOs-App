# GODAI Embedding V7 · 30.12.2026

Optionaler lokaler Forschungsstand für Swift und Kotlin. Eine Instanz
`GodaiEmbeddingV7()` pro privater Sitzung. Profile mit `setEmbeddedProfile`
registrieren, Anfragen über `begin` oder `reply` verarbeiten. Bei fehlendem
Kontext nachfragen. Eine fertige Anfrage mit `finish` oder `cancel` abschließen.
`forget`, `clear` und `close` aus V6 bleiben erhalten. Keine Hostintegration.

## Verfahren

[Generator](generate.py) übernimmt die Zustandsmaschine aus V6 für beide
Sprachen. [Fachbegriffe](domains.txt) und [Satzmuster](links.txt) sind gemeinsame
Quellen. Der Encoder verwendet die vorhandenen 24-dimensionalen V5-Vektoren.
Keine neuen trainierten Gewichte. Für vollständige Einzelfragen ab vier
verschiedenen Wörtern zählen starke Hinweise drei Punkte, ergänzende einen.
Ein Thema benötigt mindestens drei Punkte und zwei Punkte Vorsprung.
Bei zwei Themen mit jeweils mindestens drei Punkten entfällt die Zuordnung.
Weitere Ausschlüsse stehen im Generator. Bei schwacher Evidenz bleibt der
bestehende Encoder verfügbar. Das Verfahren kann mehrdeutige Wörter weiterhin
falsch auflösen. Vollständige Rückfragemuster ergänzen die feste V6-Liste.
Pro Thema sind maximal zwei Anschlussbezüge auf bestätigte Antworten möglich.

## Vergleich

[Ergebnisse je Frage](../v7-results.json) aus zwei bytegleichen Läufen.
Swift auf macOS ARM64 und Kotlin/JVM mit lokaler JNI-Bibliothek.
Entscheidungen und Referenzmarken stimmten überein, Vektoren mit Toleranz
1e-12. Alle 606 Zustandsprüfungen aus v6-checks bestanden auf beiden Seiten.

| Satz | Themen V6 → V7 | Router V6 → V7 | Beide Bezüge bei vorgegebenem Thema | Vollständiger Dialog |
|---|---:|---:|---:|---:|
| Bekannte V6-Fragen, 128 | 72 → 122 | 69 → 116 | 64 → 126 | 34 → 114 |
| Pilot, 32 | 16 → 27 | 15 → 26 | 0 → 20 | 0 → 15 |
| Abschluss, 32 | 17 → 24 | 15 → 21 | 0 → 20 | 0 → 13 |

Die V6-Fragen und der Pilot dienten zur Entwicklung. Nach dem Pilot wurden
unter anderem mehrdeutige Einzelwörter abgewertet. [Abschlussfragen](final.txt)
und [Rückfragen](final-links.txt) entstanden nach Festschreiben der Regeln.
Sie sind synthetisch und wurden mit Kenntnis der Regeln erstellt.
Ein Einstieg pro Thema, je 16 auf Deutsch und Englisch. Acht Rückfragepaare
je Sprache wurden zweimal verwendet. Kein unabhängiger Praxistest.

Die Themenmessung vergleicht alle 32 Profile aus holdout-results.json
(Kosinus mindestens 0,80, Vorsprung mindestens 0,10). V7 enthielt sich
sechsmal und verfehlte zweimal das Sollthema, bei Tonsynchronisation
und einer blinzelnden Figur. Unter 16 Zusatzkontrollen ordnete V7 zwei
Fragen einem Einzelthema zu, V6 eine. Die Frage zur Bedeutung von Bank
ist auch als Sprachfrage plausibel. Der Vergleich von Schach und
Programmierung wurde von V7 einseitig als Schach gewertet.

Der Router startet mit vier Profilen in einem anderen Thema. V7 blieb
elfmal im Startthema. Eine vollständige Folge verlangt den Wechsel ins
Ziel und die unmittelbar vorherige synthetische Antwortmarke in beiden
Rückfragen mit Tiefe eins und zwei. Keine alte Einstiegsmarke wurde
übertragen. Kontrollen laufen über acht Vierergruppen. Pro Version gab
es einen Wechsel bei 128 Kontrollversuchen. Antwortinhalte, Laufzeit
auf Mobilgeräten und allgemeine Modellgenauigkeit bleiben offen.

## Lokale Wiederholung

In einer isolierten Routing-Testumgebung wie bei quality-v6 mit lokalen
Bibliotheken GodaiSDK, core, JNI und classes.jar im Arbeitsverzeichnis
JAVA_HOME auf die Android-Studio-JBR und GODAI_INCLUDE auf das lokale
mobile/include von RC.1 setzen. Im kopierten Routing-Verzeichnis
`bash v7-checks/run.sh` ausführen. Die Treiber verwenden das bestehende
V6-Protokoll. Das V7-Binary wertet den Opcode v6 mit GodaiEmbeddingV7 aus.
Der Lauf benötigt das lokal vorhandene Android-37.0-SDK und schreibt nur
lokale Testartefakte. Optional erzeugt `python3 v7-checks/generate.py`
die beiden V7-Dateien erneut. Danach Prüfsummen mit
`shasum -a 256 -c v7-checks/frozen.sha256` vergleichen.
