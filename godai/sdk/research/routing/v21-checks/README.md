# GODAI Embedding V21 · 31.12.2026

Lokale Forschung zur Auflösung von Rückfragen auf Deutsch und Englisch. Swift auf macOS ARM64 und Kotlin/JVM mit lokalem JNI. Die öffentlichen Gesprächsmethoden und die Themenvektoren von V20 bleiben erhalten. Die Erweiterung arbeitet regelbasiert und verwendet keine neuen Modellgewichte.

## Verfahren und Grenzen

Nach einer erfolgreich abgeschlossenen kontextbezogenen Frage kann der Router die Objektklasse und die grammatischen Merkmale der vorherigen Frage übernehmen. Die neue Antwort dient als Referenz. Beispiel aus der Prüfung mit vorgegebenem Thema Studium und Lernkarten.

1. Und mit den anderen Lernkarten heute?
2. Kann ich sie zwischendurch einzeln sortieren?
3. Und soll ich sie täglich wiederholen?
4. Kann ich sie anschließend einzeln ordnen?

Ab der dritten Rückfrage erlaubt der erweiterte Sprachpfad nur noch passende Pronomen und bekannte Handlungen zur vorherigen Objektklasse. Zeitangaben und einleitendes „und“ sind in ausgewählten Formen möglich. Die bisherige Obergrenze von vier Bezügen bleibt bestehen. Profil, letzter bestätigter Gesprächsschritt und aktuelles Thema müssen zusammenpassen. Die Weitergabe erfolgt innerhalb der Sitzung über die bestehende Bestätigung mit finish und einer Antwort. Die Erweiterung speichert keine Dialoge auf dem Gerät.

Gleichartige Gegenstände werden als Klasse behandelt. Bei mehreren möglichen Objekten, ungewohnten Wortfolgen und unbekannten Verben kann der Bezug verloren gehen. Die Prüfung misst, ob die erwartete vorige Antwort als Referenz gewählt wurde. Die Testtreiber verwenden dafür eindeutige Markierungen. Sie bewerten keine generierten Antworten.

## Vergleich

| Prüfung | V20 | V21 |
| --- | ---: | ---: |
| V18, vollständige Dialoge mit freiem Einstieg | 38/128 | 44/128 |
| V18, vollständige Dialoge mit vorgegebenem Einstieg | 40/128 | 46/128 |
| V16, vollständige Dialoge | 47/64 | 48/64 |
| V15, vollständige Dialoge | 52/64 | 52/64 |
| 16 gezielte Ketten, vier richtige Bezüge | 0/16 | 11/16 |
| 12 zusätzliche Ketten, vier richtige Bezüge | 0/12 | 5/12 |

Im [V18-Durchlauf](replay/results.json) mit 1.024 Fragen änderten sich sechs zweite Rückfragen zum Vorteil von V21. Die 42 verfehlten ersten Rückfragen und acht verfehlten Einstiege blieben bestehen. Die Entwicklung nutzte bekannte V18-Fehler, einschließlich der Wendung „every morning“. Auch die V20-Gewichte beruhen teilweise auf diesem Korpus. Der Vergleich dient der Regression. Die beiden bekannten unerwünschten Verknüpfungen in den V15-Kontrollgruppen bestehen fort.

Die [16 gezielten](replay/chains.json) und [12 zusätzlichen](replay/extra.json) synthetischen Dialoge beginnen mit einem vorgegebenen Themenprofil. Einige Einstiege stammen aus früheren Prüfungen. Die zusätzlichen Formulierungen wurden nach Festlegung der Quellen erstellt. Die 28 Dialoge erreichten nacheinander 27, 22, 19 und 16 richtige Bezüge mit V21 gegenüber 27, 17, 0 und 0 mit V20. Die Stichproben sind klein und auf die unterstützte Grammatik zugeschnitten.

In den 22 bis zur zweiten Rückfrage erfolgreichen V21-Ketten gab es in je vier Gegenproben keine falsche Übernahme bei unpassendem Pronomen, fachfremder Handlung, Löschen oder Themenwechsel. Auch 28 Starts ohne Vorgeschichte und 16 weitere Fragen nach Erreichen der Tiefengrenze übernahmen keinen Bezug. Ein früher Abbruch wird bei der Tiefengrenze nicht als Erfolg gezählt. Swift und Kotlin lieferten dieselben Abläufe. Der V18-Durchlauf ergab keine Vektordifferenzen bei den Originalfragen.

Die [bestehenden Prüfungen](../v21-results.json) umfassen 606 Zustandsfälle, 118 Begründungen, 67 Grenzfälle und 24 Schutzprüfungen. Die allgemeine Regression mit 3.920 Aktionen und die bisherigen langen Verläufe blieben gegenüber V20 unverändert.

## Reproduktion

In einer isolierten Kopie des Routing-Verzeichnisses mit den lokalen SDK-Bibliotheken, Headern, JAVA_HOME und GODAI_INCLUDE wie bei V20 ausführen. Die Skripte schreiben die beiden V21-Quellen, Testprogramme und Ergebnisse in diese Kopie.

```bash
set -e
python3 -B v21-checks/generate.py
shasum -a 256 -c v21-checks/frozen.sha256
bash v21-checks/run.sh
```

Die Quellen ließen sich mit gleichen Prüfsummen erneut erzeugen. Geräteabnahme, Integration und Freigabe bleiben offen.
