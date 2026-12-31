# GODAI Embedding V8 · 30.12.2026

Separater lokaler Forschungsstand. Pro privater Sitzung eine Instanz
von GodaiEmbeddingV8 mit derselben Bedienung wie V7 verwenden.
Bei needsContext bzw. NeedsContext nachfragen und die präzisierte Frage
über begin neu starten. Es gibt keinen offenen Auswahlprompt für reply.
Die bisherigen Befehle und die Grenze von zwei Anschlussbezügen bleiben erhalten.

## Verfahren

[Generator](generate.py) übernimmt den Sitzungsablauf aus V7. Er kombiniert
[Begriffe und Wortgruppen](evidence.txt) mit [mehrdeutigen Verwendungen](ambiguity.txt)
und den V7-Domänen. Die unveränderten V5-Vektoren haben 24 Dimensionen.
Starke Wörter oder passende Gruppen liefern mindestens drei Punkte,
einzelne schwache Wörter einen. Gruppen prüfen gemeinsames Auftreten ohne
Wortreihenfolge. Zwei Kandidaten mit mindestens drei Punkten oder ein Vorsprung
unter zwei Punkten bei mindestens drei Spitzenpunkten führen zum Konflikt.
Weitere Regeln betreffen konkurrierende schwache Hinweise und andere Wortsinne.
Bei einem Konflikt unterbindet V8 die automatische Themenwahl, verwirft bei
einer freien Standardfrage den aktiven Antwortbezug und bittet um Kontext.
Fehlende Evidenz allein erzwingt keine Rückfrage.

Im ersten Versuch erkannten die Vektoren alle 32 Zielthemen auch mit
wiederholten Schlusszeichen. Der gemeinsame Router wechselte dann 0/32 Mal.
V8 prüft daher solche freien Fragen zusätzlich mit normalisiertem Satzende
in einer kurzlebigen Instanz anhand der Profilnamen und Vektoren ohne
Dialogverlauf. Nur bei eindeutiger Auswahl wechselt das reale Gespräch vor
der Verarbeitung des Originaltexts. Die Testtreiber prüfen dessen Erhalt.
Diese zusätzliche Arbeit ist bisher auf Mobilgeräten nicht vermessen.

## Lokaler Vergleich

[Einzelergebnisse](../v8-results.json) aus zwei bytegleichen Durchläufen
auf macOS ARM64 mit Swift und Kotlin/JVM über JNI. 606 bestehende
Zustandsprüfungen und vier zusätzliche Konfliktfolgen mit je sechs Aktionen
bestanden auf beiden Plattformen. Vektoren mit Toleranz 1e-12 und
Routingentscheidungen stimmten überein.

| Stichprobe | V7 | V8 |
|---|---:|---:|
| Neue Zielthemen im Vergleich mit allen 32 Profilen | 24/32 | 32/32 |
| Richtiger Wechsel im Router mit vier Profilen | 22/32 | 29/32 |
| Wechsel und beide erwarteten Antwortmarken | 13/32 | 18/32 |
| Fachfremde Fragen ohne Einzelzuordnung | 10/16 | 14/16 |
| Mischfragen ohne Einzelzuordnung | 11/16 | 13/16 |
| Ungewollte Wechsel bei 32 Kontrollen in je acht Gruppen | 9/256 | 3/256 |
| Veränderte Vorhersagen bei anderer Schreibweise | 29/64 | 0/64 |

[64 neue Fragen](blind.txt) wurden nach Festlegen der semantischen Regeln
mit Kenntnis dieser Regeln erstellt. Der Test der Schreibweise kombiniert
Großbuchstaben, mehr Leerraum, Unicode-NFD und wiederholte Satzzeichen.
Nach dem ersten Lauf wurde die Übergabe bei mehrfachen Satzzeichen korrigiert.
Der Wiederholungstest ist damit kein unabhängiger Blindtest. Bei V8 waren
alle 64 protokollierten Routingverläufe zwischen beiden Schreibweisen gleich.
Der Router blieb bei Musik, Casting und Kochen im Startthema. Unter anderem
wurden Licht und Ton gemeinsam allein der Beleuchtung zugeordnet.
Die Kontrollfragen messen ausbleibende Einzelzuordnung, keine Garantie
einer Rückfrage. V8 fragte in 144 der 256 Kontrollversuche nach.

Die Prüfung nutzt dieselben V7-Anschlussfragen in beiden Versionen.
Beide erreichten bei vorgegebenem Thema 20/32 vollständige Anschlussfolgen.
Die Verbesserung im gesamten Dialog liegt vor allem an der Themenwahl.
Synthetische Antwortmarken messen Kontextübergabe. Aussagen über generierte
Antwortqualität oder allgemeine Genauigkeit sind daraus nicht ableitbar.

## Wiederholung

In einer isolierten Testumgebung gemäß [V7](../v7-checks/README.md) mit
vorhandenen lokalen Bibliotheken, JAVA_HOME und GODAI_INCLUDE im kopierten
Routing-Verzeichnis `bash v8-checks/run.sh` ausführen. Die Datei verify.py
verwendet den bestehenden Testtreiber-Opcode v6 für die jeweilige Version.
`python3 v8-checks/generate.py` erzeugt optional beide V8-Quellen neu.
Die SHA-256-Manifeste prüfen Eingaben, Generator und Quellen.
