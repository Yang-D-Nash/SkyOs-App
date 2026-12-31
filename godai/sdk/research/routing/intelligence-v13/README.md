# GODAI Intelligence Benchmark · Embedding V13

31.12.2026 · Lokaler Forschungsstand auf main, HEAD 8a320e73 mit lokalen
SDK-Dateien. Die [Prüfsummen](frozen.sha256) und die darin referenzierten
Manifeste identifizieren die verwendeten Quellen.

**Empfehlung** — V13 vor einer Ausweitung des SKYDOWN-Piloten weiter prüfen.
Die größte beobachtete Lücke liegt bei frei formulierten Anschlussfragen.
Die reproduzierten V13-Kontrollen zeigen, dass der Mechanismus bei bekannten
Formulierungen funktioniert. Die neuen Fragen verlangen häufig zusätzliche
Attribute, Synonyme oder einen Wechsel des Teilaspekts innerhalb des Themas.

## Ergebnisse auf 512 unterschiedlichen Fragen

| Messung | Deutsch | Englisch | Gesamt |
|---|---:|---:|---:|
| Direkte Fragen, Thema richtig | 56/64 | 54/64 | 110/128 (85,9 %) |
| Indirekte Fragen, Thema richtig | 23/64 | 21/64 | 44/128 (34,4 %) |
| Mischfragen, kein Einzelthema | 31/32 | 28/32 | 59/64 (92,2 %) |
| Fachfremde Fragen, kein Einzelthema | 31/32 | 31/32 | 62/64 (96,9 %) |
| Einzelne Rückfragen mit erwartetem Antwortbezug | 10/64 | 6/64 | 16/128 (12,5 %) |

Bei 256 Fragen mit Sollthema traf der Encoder 154 richtige und 4 falsche
Zuordnungen. Er enthielt sich 98-mal. Einschließlich der Kontrollen
waren 154 von 165 vorgenommenen Zuordnungen korrekt (93,3 %).
Das ist die Präzision der getroffenen Entscheidungen. Sie beschreibt
nicht, wie häufig überhaupt eine passende Zuordnung gelang. Selbst
die höchste Konfidenzstufe lag in 5 von 88 Fällen falsch.

Der Router mit vier konkurrierenden Profilen wechselte bei 105/128
direkten und 38/128 indirekten Fragen korrekt. Bei 112 Fragen blieb
das Startthema aktiv. Eine Keramikfrage wechselte fälschlich zu Meer.
Weitere Fehler auf Ebene des Encoders betrafen etwa das Klavierpedal
(Fahrrad) und die Schrittlänge beim Laufen (Filmschnitt).

## Gesprächsverläufe und Kontrollen

Bei 64 Dialogen gelang der Einstieg 52-mal. Davon erreichten vier
auch den ersten korrekten Antwortbezug und keiner beide Bezüge.
Auch mit vorgegebenem Thema gelangen 0/64 vollständige Folgen.
Nur fünf der 64 ersten Rückfragen bekamen im vorgegebenen Kontext
den erwarteten Bezug. Damit ist die Basis für die Beurteilung des
zweiten Anschlusses klein. Der Befund allein lässt keinen Schluss
auf einen Defekt der Speicherdauer zu.

Bei Einzelprüfung mit vorgegebenem Kontext wurden 16/128 Bezüge
korrekt übergeben. 89 Rückfragen gingen ohne Bezug an den Standardpfad,
23 lösten eine Rückfrage aus. Weder bei 128 leeren noch bei 128
unpassenden Kontexten wurde ein früherer Antworttext übergeben.
Die 128 Misch- und Fremdfragen führten in acht Vierergruppen zu 5
unerwünschten Wechseln in 1.024 Versuchen. Es gab dabei keine
Übernahme einer vorherigen Antwortmarke. Ein Verbleib im Startthema
ist keine explizite Rückfrage.

Beispiel aus dem Lichtbereich, IDs 213 und 214. „Und mit einem zweiten
Reflektor?“ bekam den korrekten Bezug. Bei „Was ist mit der Helligkeit
hinten?“ ging er verloren. Die Abfolge wechselt dabei den Teilaspekt.
In einem echten Gespräch kann eine unabhängige Antwort auf eine solche
Frage sinnvoll sein. Der Test verlangt bewusst die letzte Antwortmarke.

**Gesonderte Positivkontrolle nach der Hauptmessung** — In beiden Laufzeiten
wurden die bekannten 55/64 V13-Treffer wieder erreicht. Mit zwei einfachen,
bekannten Anschlussmustern gelangen 64/64 vollständige Folgen.
Diese Kontrollen gehen nicht in die 512 Fragen ein. Der Unterschied
zur früheren Stichprobe zeigt die Abhängigkeit von der Formulierung.
Die Softwareversion blieb gleich.

## Methode und Grenzen

- [Fragen und Sollwerte](questions.txt) wurden vor dem ersten Lauf fixiert.
  Je Thema steht erst eine deutsche, dann eine englische Zeile.
  Nach dem Label folgen zwei direkte, zwei indirekte, zwei anschließende,
  eine gemischte und eine fachfremde Frage. Die beiden Kontrollfragen
  haben kein Sollthema. Die Zeilenzuordnung dient dort nur der Gruppierung.
- 32 Themen, 256 deutsche und 256 englische Texte. Normalisierte Prüfung
  mit Unicode-NFC, Kleinschreibung per casefold und Wortvergleich.
  Keine exakten Duplikate im neuen Satz oder gegenüber den geprüften
  älteren Fragen, Korpora und 41 JSON-Dateien des Routing-Verzeichnisses.
  Inhaltliche Ähnlichkeiten bleiben möglich. Die Beispiele wurden mit
  Kenntnis des Modells formuliert. Es handelt sich um eine synthetische
  Stichprobe ohne unabhängige Annotation. Grenzfälle wie „Wieso wirkt
  ein Daumenkino lebendig?“ sind auch anders einzuordnen.
- Encoder gegen alle 32 Profile aus holdout-results.json, Kosinus ab
  0,80 und Abstand mindestens 0,10. Die 384 eigenständigen Fragen
  blieben bei Großschreibung, Unicode-NFD, zusätzlichem Leerraum und
  mehrfacher Endinterpunktion in 382 Fällen gleich. Stabilität kann
  auch eine wiederholte Fehlentscheidung bedeuten.
- Router mit vier Profilen und Start in einem anderen Thema. Bei
  Kontrollfragen rotieren acht Vierergruppen. Pro Thema und Sprache
  beginnt die Dreierfolge mit der ersten direkten Frage. Anschließend
  zählen nur richtiges Thema, exakt vorherige synthetische Antwortmarke
  und Tiefe eins beziehungsweise zwei. Die Einzelprüfung startet für
  jede Rückfrage neu. Die Marker enthalten keine inhaltliche Antwort.
- Swift auf macOS ARM64 und Kotlin/JVM mit lokalem JNI. Je 12.128
  Treiberaktionen einschließlich Einrichtung und Zusatzvarianten pro
  Hauptlauf. Gleiche Entscheidungen, Tiefen und Antwortmarken. Die
  maximale gemessene Vektorabweichung betrug null. Keine Messung der
  generierten Antwortqualität, der allgemeinen Intelligenz eines
  Sprachmodells oder der Leistung auf iOS- und Android-Geräten.
- [Einzelwerte als CSV](questions.csv) und [vollständige Messdaten](results.json).
  Leerfelder stehen je nach Kategorie für nicht anwendbare Werte oder
  fehlende Zuordnung. score bezeichnet beim Encoder auch eine erwartete
  Enthaltung als correct. Die Kennungen T0 bis T31 folgen der Profilreihenfolge.
  [Kontrolldaten](controls.json) sind separat abgelegt.

## Lokale Wiederholung

In einer isolierten Routing-Testumgebung gemäß
[V13](../v13-checks/README.md) mit vorhandenen Bibliotheken, JAVA_HOME
und GODAI_INCLUDE im kopierten Routing-Verzeichnis
`bash intelligence-v13/run.sh` ausführen. Die Skripte kompilieren die
V13-Testtreiber und erzeugen JSON und CSV lokal. Die Hauptmessung
wurde zweimal mit bytegleichen Ergebnisdateien ausgeführt.

