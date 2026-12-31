# GODAI Embedding V15 · 31.12.2026

Lokale Forschungsvariante für Swift und Kotlin. Pro Sitzung eine neue
Instanz von `GodaiEmbeddingV15` mit der [V14-Schnittstelle](../v14-checks/README.md)
verwenden. Der Aufrufer registriert Themenprofile, verarbeitet `begin` und
bestätigt die Antwort mit `finish` oder bricht mit `cancel` ab.
`resolvedByContext` umfasst die neue Auflösung. Keine Änderung am Host.

## Wie V15 zwei Rückfragen verbindet

Die [34 handgeschriebenen Gruppen](relations.txt) ordnen 32 Themen
mögliche Objekte und dazu passende Vorgänge zu. Für Garten und Drehbuch
gibt es je zwei Gruppen. Alle übrigen Themen haben je eine. Der Generator
übernimmt V14, die Gesprächseinstiege und die bisherigen Gewichte.
Die neue Regel arbeitet innerhalb der bestehenden Kontextprüfung.

1. Nur ein aktuelles, bestätigtes Gespräch mit passendem Profil und
   passendem Vektor kommt infrage. Die Ähnlichkeit muss jeweils mindestens
   0,80 erreichen. Die Regel greift nur bei Tiefe null oder eins.
2. Die erste Rückfrage muss eine bekannte Einleitung und einen passenden
   Gegenstand enthalten. Unbekannte Inhaltswörter oder mehrere Gruppen
   verhindern die neue Zuordnung. Die bisherigen Wege aus V14 bleiben aktiv.
3. Bei erfolgreichem Abschluss einer kontextbezogenen Frage speichert der
   Router zusätzlich höchstens eine Gruppenkennung im flüchtigen Frame.
   Dafür speichert er keinen zusätzlichen Fragetext. Eine folgende Frage
   ohne Gegenstand benötigt ein Verweiswort und ein passendes Prädikat.
   Sie soll sich auf die direkt zuvor bestätigte Antwort beziehen.
4. Eine neue Antwort ersetzt den Frame. Löschen und Profilwechsel nutzen
   die bestehenden Sitzungsgrenzen. Es erfolgt kein Lernen aus privaten Chats.

Das Verfahren erkennt ausgewählte Wortbeziehungen. Es prüft keine freien
logischen Schlussfolgerungen, grammatischen Kongruenzen oder Fakten.
Wortgleichheit, unbekannte Formen und mehrere mögliche Gegenstände bleiben
Fehlerquellen. Der Encoder für einzelne Fragen bleibt unverändert.

## Vergleich

[64 synthetische Dialoge](dialogs.txt) mit je zwei neuen Rückfragen,
ein deutscher und ein englischer Dialog je Thema. Die Regeln standen vor
dem Schreiben der Dialoge fest. Der [Abgleich](check_inputs.py) prüft
normalisierte Textgleichheit gegen ältere Fragenlisten. Die Fragen wurden
in Kenntnis der Regeln erstellt und stellen keine unabhängige Feldstudie dar.
Gemessen wird die richtige Antwortmarke mit der richtigen Tiefe. Für einen
vollständigen Dialog müssen beide Bezüge nacheinander stimmen.

| Je 64 Versuche | V14 | V15 |
|---|---:|---:|
| Erste Rückfrage nach festem Profil | 22 | 50 |
| Beide Rückfragen nach festem Profil | 0 | 39 |
| Frei formulierter Einstieg aus V11 richtig erkannt | 51 | 51 |
| Einstieg und erste Rückfrage richtig | 20 | 39 |
| Einstieg und beide Rückfragen richtig | 0 | 29 |

Die [Zusatzprüfung](transfer.json) verwendet vier registrierte Profile
und dieselben Rückfragen mit anderen Einstiegen. In vier gezielten Paaren
innerhalb von Garten und Drehbuch verknüpfte V15 zwei von vier passenden
und keine der vier unpassenden Folgefragen. Die beiden passenden
Drehbuchfälle blieben ohne Bezug.

[Protokoll](../v15-results.json) mit allen Gesprächsschritten. Nach
Themenwechsel, nach Löschen und beim Einsetzen einer Folgefrage aus
einem anderen Thema gab es jeweils in 64 Versuchen keinen übernommenen
Bezug. Bei den themenfremden Folgen war die erste Frage nicht immer
erfolgreich. Ohne vorgeschalteten Teilaspekt verknüpften beide Versionen
einmal die Frage „Kann ich dabei langsamer laufen?“ direkt mit dem
Laufprofil. Die übrigen 63 Versuche blieben ohne Bezug.

Die bekannten 64 V14-Anschlussfragen dienten zur Entwicklung. Dort gelangen
55 Bezüge nach Profilvorgabe und 44 nach frei formuliertem Einstieg.
Alle 96 älteren Negativfälle blieben ohne Antwortmarke.

## Wiederholung

In einer isolierten Kopie der Forschungsdateien mit den vorhandenen lokalen
Bibliotheken gemäß [V7](../v7-checks/README.md), JAVA_HOME und GODAI_INCLUDE
im Routing-Verzeichnis ausführen.

```sh
python3 -B v15-checks/generate.py
bash v15-checks/run.sh
python3 -B v15-checks/transfer.py
```

Der Generator lieferte bei Wiederholung identische Prüfsummen. Getestet
wurden Swift auf macOS ARM64 und Kotlin/JVM mit lokalem JNI. Die
Testtreiber vergleichen beide Implementierungen. Der Hauptlauf verwendet
zusätzlich die V14-Ergebnisse für die 112 V11-Fälle und V9-Langdialoge
als Regressionsreferenz. Die mobile Abnahme und die Bewertung generierter
Antworten bleiben offen.

### Sprachvergleich

Mit Profilvorgabe gelang die vollständige Folge auf Deutsch 23 von 32 Mal,
auf Englisch 16 von 32 Mal. Mit frei formuliertem Einstieg waren es 20
und 9 von jeweils 32. Die Fragen unterscheiden sich zwischen den Sprachen
auch in Inhalt und Schwierigkeit. Die Differenz lässt sich daher nicht
allein auf die Sprache zurückführen.
