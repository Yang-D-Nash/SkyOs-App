# GODAI SDK 0.7.0 · Validierung am 30.12.2026

**Befund.** In diesem kleinen Wortlautvergleich erzielte Ka dieselben sechs exakten
Treffer wie Kū. Der Median für Ka lag bei rund einem Viertel der Zeit für Kū.
Chi war am schnellsten, verfehlte aber drei Zieltexte. Die Auswahl des Modells
bleibt explizit. Die Messung rechtfertigt keinen Wechsel des Standardmodells.

## Engine auf macOS

| Profil | Exakt je Runde | Erster Aufruf | Median Runden 2–3 | Maximum Runden 2–3 | Spitzen-RSS |
| --- | --- | ---: | ---: | ---: | ---: |
| [Chi](chi.csv) | 3, 3, 3 von 6 | 1,290 s | 272,4 ms | 416,5 ms | 881,0 MiB |
| [Ka](ka.csv) | 6, 6, 6 von 6 | 3,156 s | 770,8 ms | 1.220,5 ms | 2.262,6 MiB |
| [Kū](ku.csv) | 6, 6, 6 von 6 | 13,206 s | 3.004,9 ms | 3.218,4 ms | 3.522,9 MiB |

[Messprogramm und Zieltexte](../engine_mac.cpp) · [Auswertung](../summary.py) · [Kennzahlen](summary.csv)

Alle 54 C++-Aufrufe lieferten Status ok über den Enginepfad. Die Trefferkennzeichen
jeder Aufgabe waren über drei Durchgänge gleich. Daraus folgt keine Textgleichheit
der Fehlantworten. Eine ergänzende Sichtprüfung der drei Abweichungen in einem
separaten Chi-Durchlauf ergab folgende Antworten. Dieser Durchlauf floss nicht
in die Kennzahlen ein.

| Fall ab 0 | Soll | Gesehen | Einordnung |
| --- | --- | --- | --- |
| 2 | Regen | Glas | Erstes statt letztes Wort |
| 4 | Mai | A: Mai | Richtiger Monat mit zusätzlichem Präfix |
| 5 | Wednesday | Tuesday | Genannter statt nachfolgender Wochentag |

Der frühere Dialogtest mit Regeln hatte andere Aufgaben. Hier wurden sechs kurze,
synthetische Aufgaben je Profil wiederholt. Keine allgemeine Genauigkeitsmessung.
Der native Kern kann interne Regeln anwenden. Zeitmessung um resolveWithEngine
einschließlich SHA-256 und lokaler Verarbeitung. Erster Aufruf je Prozess, kein
garantiert leerer Dateicache. Median über zwölf Folgewerte, ohne die gesamte erste
Runde. RSS ist der bisherige Spitzenwert des Prozesses, kein Speicherbedarf eines
einzelnen Aufrufs. Temperatur, Hintergrundlast und Caches waren nicht kontrolliert.
Die Profile liefen nacheinander in fester Reihenfolge. Keine Hochrechnung auf Mobilgeräte.

## SDK und Plattformen

- [13 Regelfälle](rules.csv) und anschließende Sperre einer geschlossenen Sitzung
  bestanden. [Acht Zusatzprüfungen](isolation.csv) bestanden, darunter zeitgleiche
  Anfragen, Abbruch während der Verifikation, verweigerte Prüfung, getrennte Kataloge,
  fehlerhaftes UTF-8 und einmalige Filmfreigabe. Der simulierte Prüfer lehnt immer ab.
- Das Swift-Paket ließ sich zunächst ohne GGUF-Archiv nicht linken. Schwache
  Ersatzdefinitionen liefern ohne Engine unavailable. Nach der Korrektur bestanden
  [fünf XCTest-Methoden](xctest.txt). Das mit dem echten Archiv verlinkte Programm
  lieferte für Chi und Ka jeweils den erwarteten Text Meadow. Die Abbruchanforderung
  lieferte cancelled und keinen Text. Der genaue Abbruchzeitpunkt wurde hier nicht gemessen.
- [Erster Swift-Lauf](swift-first.txt) mit Kū zuletzt und [Wiederholung](swift.txt)
  mit Kū zuerst blieben für Kū unvollständig. Beim zweiten Versuch meldete die neue
  Geräteprüfung thermal. Der Prozess gab deshalb korrekt Exitcode 1 zurück. Der
  separate C++-Versuch misst die Engine ohne die mobile Ressourcenprüfung.
- Kotlin gegen Android SDK 37 kompiliert. JNI für arm64-v8a und x86_64 mit NDK
  29.0.14206865, API 26, jeweils als Bibliothek gelinkt, fünf JNI-Einstiege exportiert.
  Swift für iOS ARM64 typgeprüft, C++ für iOS syntaktisch geprüft. Keine Ausführung
  auf Mobilgeräten, kein Gradle-/AAR- oder Store-Build, keine Prüfung nach R8.

## Reproduktion

Apple M3, Mac15,12, 16 GiB, macOS 27.2.1 ARM64, Apple clang 21.0.0, C++17 -O2.
main, Basis 8a320e73 mit lokalen Änderungen. Lokales macOS-Archiv After47.a,
SHA-256 `64fb2f2f04d74c7509090e2600385a863d4f118ae671682a3464470db3419280`.
[Gewichte und Prüfsummen](../../mobile/profiles.inc). Keine privaten Daten.
Die einzeln ausgeführten Schritte sind im [lokalen Ablauf](../validate_mac.sh)
zusammengefasst. Diesen aus dem SDK-Verzeichnis mit absolutem Archivpfad, absolutem
Modellordner und neuem Ergebnisordner aufrufen. Das Skript benötigt weder einen
Download noch einen App-Build. Die ergänzende Fehlersichtung und Android-Prüfung
sind separat. Das [Messprotokoll](../README.md) beschreibt die Grenzen.
