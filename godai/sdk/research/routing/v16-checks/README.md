# GODAI Embedding V16 · 31.12.2026

Lokale Forschungsvariante für Swift und Kotlin. Sie verwendet die
[V15-Schnittstelle](../v15-checks/README.md) mit einer eigenen Instanz von
`GodaiEmbeddingV16` pro Sitzung. Ein Aufrufer setzt Themenprofile, verarbeitet
`begin` und schließt eine Anfrage über `finish` oder `cancel` ab. Die
Kennzeichnung `resolvedByContext` gilt auch für den neuen Pfad.

## Wie die Zuordnung funktioniert

Der [Generator](generate.py) verbindet [37 Gruppen von Handlungen und
Zuständen](concepts.txt) mit [43 Gegenstandsgruppen](roles.txt) aus 32 Themen.
Die Zuordnungen sind redaktionell festgelegt. Beide Plattformen verwenden
dieselben Tabellen. Der Encoder und die numerischen Gewichte bleiben erhalten.

* Eine Handlung kann in mehreren Themen vorkommen. Eine Verlängerung
  kann etwa zu einer Genehmigung oder einer Lizenz passen. Das bestätigte
  Thema grenzt mehrdeutige Wörter wie „notes“ ein.
* Bei einer bestätigten kontextbezogenen Antwort speichert V16 zusätzlich
  höchstens eine Gruppenkennung im flüchtigen Gesprächszustand. Dafür
  braucht es eine eindeutige Gruppe im zum Vektor passenden Thema.
  Die Kennung enthält keinen Fragetext. Es gibt kein Training mit Nutzerdaten.
* Eine weitere Rückfrage ohne Gegenstand braucht innerhalb der neuen Regel
  einen Verweis, eine passende Handlung und eine gespeicherte Kennung.
  Die [zusätzlichen Wörter](extra.txt) erlauben unter anderem Zeitangaben,
  Hilfswörter und Mengen. Die bestehenden Grenzen für Thema, Ähnlichkeit,
  Länge, Konflikte und Tiefe gelten weiterhin.
* Wenn die neue Regel keinen Bezug erkennt, bleiben die älteren Wege
  verfügbar. Die Gruppen prüfen keine vollständige Grammatik. Fehler
  durch mehrdeutige Begriffe, ungewohnte Wortformen und zu breite
  Zuordnungen sind möglich. Eine erkannte Beziehung belegt weder
  faktische Richtigkeit noch allgemeines logisches Schließen.

## Prüfverfahren

[64 synthetische Dialoge](dialogs.txt) mit je zwei Rückfragen, einer pro
Sprache und Thema. Die Fragen wurden nach Festlegung der Regeln in
Kenntnis der Wortlisten geschrieben. Der [Abgleich](check_inputs.py)
prüft 128 unterschiedliche Fragen gegen normalisierte ältere Testlisten.
Dies ist eine gezielte Prüfung mit neuen Formulierungen innerhalb bekannter
Themen. Die Stichprobe ist kein unabhängiger Test mit echten Nutzern.

Ein Dialog zählt als vollständig, wenn beide Rückfragen auf dem richtigen
Thema die unmittelbar vorhergehende Antwortmarke mit Tiefe eins und zwei
erhalten. Die [Zusatzprüfung](transfer.json) ersetzt das vorgegebene Profil
als Einstieg durch eine V11-Frage bei vier registrierten Profilen. Sie
prüft außerdem [zwölf gleichlautende Rückfragen](pairs.txt) mit jeweils
zwei vorgesehenen und einer fachfremden Zuordnung. Einige Gegenbeispiele
können in anderen Situationen sinnvoll sein. Die Erwartungen beziehen
sich auf die beschriebene Verwendung im Router.

## Ergebnisse

| Messung | V15 | V16 |
|---|---:|---:|
| Erste Rückfrage nach festem Profil | 40/64 | 53/64 |
| Beide Rückfragen nach festem Profil | 2/64 | 43/64 |
| Freier Einstieg richtig erkannt | 51/64 | 51/64 |
| Freier Einstieg und erste Rückfrage richtig | 31/64 | 41/64 |
| Freier Einstieg und beide Rückfragen richtig | 1/64 | 34/64 |
| Passender Bezug bei wiederverwendeter Rückfrage | 3/24 | 18/24 |
| Unerwünschter Bezug im dritten Kontext | 0/12 | 0/12 |
| Alle drei Kontexte samt Einstieg korrekt | 0/12 | 9/12 |

Im Test mit derselben Rückfrage gelangen V16 22 von 24 positiven und
alle zwölf negativen Einstiege. V15 erreichte 21 und neun. Die vollständigen
Dreiergruppen setzen alle drei erfolgreichen Einstiege voraus.

Im [Hauptlauf](../v16-results.json) blieben je 64 Proben nach Themenwechsel,
Löschen und ohne vorangegangene Teilfrage in beiden Versionen ohne Bezug.
Bei zyklisch um sieben Themen versetzten zweiten Rückfragen gab es in V16
einen unerwünschten Bezug von 64, in V15 keinen. Auf „these clips“ folgte
„Can I reposition it now?“. Die Aktion passt, der Numerus stimmt nicht.
Bei den 64 älteren V15-Dialogen gelangen V16 52 vollständige Folgen
gegenüber 39 in V15. Zwei versetzte Fragen erhielten dabei neu eine Marke,
einmal „them“ nach „bishop“ und einmal „Und wenn er zunimmt?“ nach Teig.
Letzteres ist auch im neuen Kontext plausibel. Beide Fälle zählen im
Protokoll als unerwünschter Bezug. Die Kontrollzahlen schließen Fälle ein,
bei denen schon die erste Rückfrage nicht erkannt wurde.

Die 112 V11-Fälle und der V9-Langdialogvergleich blieben gegenüber der
V14-Referenz unverändert. 606 Zustandsprüfungen, 118 Rückfrageaktionen,
67 Aktionen an Sitzungsgrenzen und 24 Konfliktaktionen bestanden.
Swift auf macOS ARM64 und Kotlin/JVM mit lokalem JNI stimmten bei den
geprüften Entscheidungen überein. Mobile Geräte und generierte Antworten
wurden nicht bewertet.

## Wiederholung

In einer isolierten Kopie der Forschungsdateien mit den vorhandenen lokalen
Bibliotheken gemäß [V7](../v7-checks/README.md), JAVA_HOME und GODAI_INCLUDE
im Routing-Verzeichnis ausführen.

```sh
python3 -B v16-checks/generate.py
bash v16-checks/run.sh
python3 -B v16-checks/transfer.py
```

Die erneute Quellgenerierung lieferte identische SHA-256-Prüfsummen.
