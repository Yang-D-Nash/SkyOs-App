# Wissensprüfung · 30.12.2026

**Ergebnis.** Die strenge Abfrage von 0.9.0 lieferte zu zwölf hinterlegten
Fragen den Zieltext mit Quellenkennung und Revision. Bei sechs Fragen ohne Beleg
gab sie noMatch, insufficient und leeren Text zurück. Dafür wurde kein Sprachmodell
geladen. [Prüfergebnisse](facts.csv) · [Katalog](../facts.tsv) · [Gesamtauswertung](summary.csv)

## Vergleich mit freigegebener Engine

Jeweils zwölf Fragen mit hinterlegten Fakten und sechs ohne belegten Wert.
Die zweite Spalte misst exakte Zieltexte. Die dritte Spalte zählt nur die exakte
Zeichenfolge „unbekannt“ oder „unknown“ nach Entfernen äußerer ASCII-Leerzeichen.

| Profil / SDK | Fakten von 12 | Exakt unbekannt von 6 | Engine-Aufrufe |
| --- | ---: | ---: | ---: |
| [Chi 0.8](080-chi.csv) | 10 | 4 | 10 |
| [Chi 0.9](090-chi.csv) | 12 | 4 | 6 |
| [Ka 0.8](080-ka.csv) | 9 | 5 | 10 |
| [Ka 0.9](090-ka.csv) | 12 | 5 | 6 |
| [Kū 0.8](080-ku.csv) | 11 | 1 | 10 |
| [Kū 0.9](090-ku.csv) | 12 | 1 | 6 |

Die vier Planetenfragen beantwortet jetzt der SDK-Katalog. Bei Ka entfällt dadurch
„Solara“, bei Chi die Verwechslung von Merkur und Mars. Das Basismodell wurde nicht
trainiert oder verändert. Alle 12 Faktenfragen in 0.9.0 wurden lokal nachgeschlagen.
Die sechs Lücken gingen im normalen Pfad weiterhin an die Engine.

**Fehleranalyse.** Kū gab in beiden Versionen „Ravenvale“ als Hauptstadt des
ausdrücklich erfundenen Landes Neruvien aus. Vier weitere Abweichungen bei Kū
betrafen nur Großschreibung. Ka erklärte einmal ausführlicher, dass kein Beleg
vorliegt. Chi lieferte „Nunbekannt.“ sowie „Unbekannt.“. Ein verfehlter Zieltext
ist deshalb nicht automatisch eine erfundene Tatsache. Die strenge Abfrage ist ein
eigener Vertrag mit Statuscode. Ihre sechs korrekten Enthaltungen sind keine sechs
zusätzlichen Modelltreffer.

## Überprüfung mit synthetischen Quellen

Der [zweite Katalog](../heldout.tsv) entstand vor der Implementierung aus zufälligen
Schlüsseln und Werten. Die Einzelwerte wurden vor der Auswertung nicht zur Anpassung
des SDK verwendet. Die Datei enthält je 16 Fälle mit einem Treffer, drei gleichen
Treffern, zwei gegen einen widersprechenden Treffer und ohne Angabe. Alle 64 Fälle
bestanden in jeweils sechs Reihenfolgen. Der [Prüfcode](../grounding.cpp) vergleicht
Status, Einordnung, Text und Quellenzuordnung. Acht weitere Prüfungen decken falsche
Revisionen, nicht ausgewählte Quellen, doppelte Auswahl, ungültige Kataloge,
fehlende Freigaben und geschlossene Sitzungen ab. [Einzelergebnisse](grounding.csv)

## Methode und Grenzen

Apple M3, macOS ARM64, C++17 -O2, main mit lokalen Änderungen zur Basis 8a320e73.
Die [Prüfsummen](inputs.sha256) der beiden Kataloge und des vorhandenen macOS-Archivs
After47.a wurden vor der SDK-Änderung festgehalten. Der [Vergleich](../facts.cpp)
lief einmal je Version und Profil, insgesamt 108 Aufrufe des normalen SDK-Pfads.
Hinzu kommen 18 strenge Abfragen ohne Engine. Die Hex-Spalte enthält höchstens
120 Bytes der synthetischen Ausgabe. Keine privaten Verläufe oder Kundendaten.

Sechs Fragen stammen aus dem vorherigen Benchmark. Die übrigen zwölf waren neue
Formulierungen oder Fälle. Die Faktenfragen waren bei der Entwicklung bekannt und
sind ein Regressionstest. Nur die zufälligen Tabellendaten wurden separat gehalten.
Keine unabhängige externe Faktenprüfung und keine allgemeine Halluzinationsrate.

Weitere Nachweise: [13 Regelfälle](resolve_cases.csv), [2.186 Regelvarianten](transfer.csv),
[acht Isolationsprüfungen](isolation.csv) und [neun Swift-Tests](xctest.txt) bestanden.
Kotlin gegen Android SDK 37 kompiliert. JNI für ARM64 und x86_64 gelinkt. Swift und
C++ für iOS ARM64 statisch geprüft. Keine Laufzeitabnahme auf Mobilgeräten.

## Wiederholung

Aus godai/sdk mit jeweils neuem Ausgabeordner. Die erste Variante benötigt keine
Modellgewichte. Die zweite verwendet vorhandene lokale Gewichte, wiederholt die
0.9.0-Messung und übernimmt die festgehaltenen Rohdaten von 0.8.0. Die
0.8.0-Bibliothek des SDK wird dadurch nicht rekonstruiert.

```sh
bash research/validate_knowledge.sh /absoluter/neuer/ordner
bash research/compare_knowledge.sh /pfad/After47.a /pfad/modelle /anderer/neuer/ordner
```
