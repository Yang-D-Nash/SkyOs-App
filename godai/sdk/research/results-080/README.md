# GODAI SDK 0.8.0 · Vergleich mit 0.7.0

30.12.2026 · Mac15,12, Apple M3, 16 GiB, macOS 27.2.1 ARM64 · main, lokale
Arbeitskopie zur Basis 8a320e73. [Aufgaben und Messcode](../paired.cpp) ·
[Auswertung](../paired_summary.py) · [Kennzahlen](summary.csv)

## Was sich geändert hat

Die lokale Verarbeitung übernimmt 20 zusätzliche Fälle je Profil. Für die übrigen
sechs Enginefragen blieben alle Trefferkennzeichen gegenüber 0.7.0 gleich. Der Gewinn
kommt aus der Auswahl des Lösungswegs. Gewichte und native Engine blieben unverändert.

| Profil | Exakt 0.7 → 0.8 | Neue Fälle von 34 | Summe der 40 Aufrufe | Spitzen-RSS in MiB |
| --- | ---: | ---: | ---: | ---: |
| [Chi vorher](070-chi.csv) · [nachher](080-chi.csv) | 25 → 36 | 22 → 30 | 8,43 → 2,80 s | 881 → 881 |
| [Ka vorher](070-ka.csv) · [nachher](080-ka.csv) | 29 → 37 | 23 → 31 | 19,93 → 7,00 s | 2.243 → 2.264 |
| [Kū vorher](070-ku.csv) · [nachher](080-ku.csv) | 36 → 39 | 30 → 33 | 83,18 → 28,35 s | 4.491 → 3.599 |

Die Engine wurde je Profil 26-mal bzw. 6-mal benötigt. Ihre gemessenen Medianzeiten
lagen bei 285 → 287 ms, 669 → 704 ms und 3.068 → 3.103 ms. Die Aufgabenmischung
unterscheidet sich. Weder eine schnellere Generierung noch eine verlässliche
Speicherersparnis ist damit nachgewiesen. RSS ist der bisherige Spitzenwert des
gesamten Prozesses. Die Daten rechtfertigen keine Lockerung der Gerätegrenzen.

## Treffer in 0.8.0

| Aufgabengruppe | Anzahl | Chi | Ka | Kū |
| --- | ---: | ---: | ---: | ---: |
| Bisherige sechs Aufgaben | 6 | 6 | 6 | 6 |
| Neue Sprachanweisungen | 6 | 4 | 4 | 5 |
| Faktenwissen | 6 | 5 | 5 | 6 |
| Rechnen | 6 | 6 | 6 | 6 |
| Logik | 6 | 6 | 6 | 6 |
| Fehlende Angaben | 6 | 5 | 6 | 6 |
| Vorhandene Felder | 4 | 4 | 4 | 4 |
| Deutsch über alle Gruppen | 20 | 18 | 18 | 19 |
| Englisch über alle Gruppen | 20 | 18 | 19 | 20 |

Die Sprachen enthalten unterschiedliche Fragen. Ein direkter Sprachvergleich ist
daher nur beschreibend. Alle sechs bisherigen Aufgaben werden jetzt durch Regeln gelöst.

## Fehleranalyse

- Chi gab für die Schneefarbe „Blau“, für das Gegenteil von cold „cold“ und für
  den sonnennächsten Planeten „Mars“ aus. „Unbekannt.“ war inhaltlich angemessen,
  entsprach aber nicht dem geforderten Wortlaut.
- Ka erfand „Solara“ als roten Planeten. „warm“ statt „hot“ ist als Gegensatz
  vertretbar. „Weiß“ statt „weiß“ war eine Abweichung in der Großschreibung.
- Bei Kū scheiterte nur „Weiß“ am exakten Vergleich. Die Frage verlangte keine
  Kleinschreibung. Der formale Abzug ist deshalb kein Sachfehler.
- Bei den sechs Aufgaben mit fehlenden Angaben erfand keines der Profile eine
  konkrete Angabe. Vier dieser Fragen folgen einer festen Grammatik. Nur zwei
  gehen an die Engine. Daraus lässt sich keine allgemeine Halluzinationsrate ableiten.

## Methode und Grenzen

Der feste Katalog wurde vor den Änderungen erstellt und zuerst mit dem lokalen
0.7.0-Stand kompiliert. Gleicher C++17-Messcode für 0.8.0 mit GODAI_EXTENDED, Apple
clang 21, -O2. Die Änderungen wurden in Kenntnis der Aufgaben entwickelt. Dies ist
ein gezielter Regressionstest und keine unabhängige Prüfung allgemeiner Modellgüte.
Jeder Fall lief einmal je Version und Profil, insgesamt 240 Aufrufe mit Status ok.
Exakter Vergleich nach Entfernen äußerer ASCII-Leerzeichen, Tabulatoren und
Zeilenumbrüche. Das Feld preview_hex enthält die ersten 120 Bytes der synthetischen
Antwort als Hexadezimaltext. Kein Import privater Dialoge.

Ein Prozess pro Profil, erst 0.7.0, dann 0.8.0, jeweils Chi, Ka, Kū. Zeitmessung um
resolveWithEngine einschließlich SHA-256 bei Engineaufrufen, ohne Öffnen und Schließen
der Datei. Mikrosekunden werden abgerundet. Null bedeutet unter einer Mikrosekunde.
Weder Temperatur noch Dateicache, Hintergrundlast oder parallel laufende Übersetzung
waren kontrolliert. Keine Aussage über den Stromverbrauch oder mobile Laufzeiten.

SHA-256 von paired.cpp: `0a9407282986efe744a5e22f3920460fe89921e76c46b4072d402ca844c5de1a`.
Lokales After47.a: `64fb2f2f04d74c7509090e2600385a863d4f118ae671682a3464470db3419280`.
[Modellstände](../../mobile/profiles.inc). Das [Skript](../benchmark_mac.sh) wiederholt
0.8.0 mit lokalem Archiv, lokalem Modellordner und neuem Zielordner und übernimmt
die hier gespeicherten 0.7.0-Rohdaten. Es rekonstruiert keine ältere SDK-Version.

## Weitere Prüfungen

[2.186 generierte Regelprüfungen](transfer.csv) einschließlich 2.048 Varianten von
Multiplikation und Division bestanden. [Testcode](../transfer.cpp). Dazu bestanden
[13 frühere Fälle](resolve_cases.csv), [acht Isolationsprüfungen](isolation.csv) und
[sieben Swift-Tests](xctest.txt). Kotlin gegen SDK 37 kompiliert, JNI für arm64-v8a
und x86_64 gelinkt. Swift und C++ für iOS ARM64 statisch geprüft. Keine Ausführung
auf Mobilgeräten. Die vorher offene Swift-Abnahme für Kū bleibt offen.
