# Interne Abnahme · 1.0.0-RC.1

30.12.2026 · Apple M3, Mac15,12, 16 GiB, macOS 27.2.1 ARM64 · main, lokale Dateien
auf Basis 8a320e73. Dieser Commit allein enthält die lokalen SDK-Dateien nicht.
Nur synthetische Eingaben. Keine Installation oder Änderung der SKYDOWN-App.

## Prüfergebnisse

| Prüfpunkt | Ergebnis | Nachweis |
| --- | --- | --- |
| C++ und mobile Schnittstelle | 262/262, AddressSanitizer und UndefinedBehaviorSanitizer ohne Befund | [Ergebnis](contract.csv) · [Prüfcode](../../checks/rc_contract.cpp) |
| Berechtigungen und Sitzungstrennung | 8/8 einschließlich Konkurrenz, Ablehnung, Widerruf und Abbruch | [Protokoll](isolation.csv) |
| Klassische Regeln und Varianten | 13/13 und 2.186/2.186 | [Fälle](resolve_cases.csv) · [Varianten](transfer.csv) |
| Strikte Wissensabfrage | 12 belegte Antworten, 6 korrekte Enthaltungen | [Protokoll](facts.csv) |
| Quellenvergleich | 64 Fälle in je sechs Reihenfolgen und 8 Randfälle | [Protokoll](grounding.csv) |
| Swift auf macOS ohne Modellbibliothek | 9 XCTest-Methoden bestanden | [XCTest](xctest.txt) |
| Swift mit lokalem macOS-Archiv | Chi, Ka, Kū je eine exakte Antwort und Abbruch ohne Teiltext | [Protokoll](swift.txt) |
| iOS | ARM64-Build für Gerät und Simulator. 7/7 im temporären iPhone-18-Pro-Simulator mit iOS 27.0, ohne Gewichte | [Protokoll](ios-simulator.txt) |
| Android | Offline-Release-AAR für arm64-v8a und x86_64, 7/7 auf der Host-JVM mit AAR-Klassen und lokal übersetztem JNI, D8 und R8 API 26 | [Protokoll](android.txt) |
| Reproduzierbarkeit | Zwei separate Android-Builds und zwei CMake-Builds erzeugten jeweils bytegleiche Artefakte | [Bauanleitung](../../RELEASE.md) |

Die Android-Prüfung prüfte JNI-Namen nach R8, keine Ausführung optimierter DEX-Dateien.
Das Android-Manifest enthält keine Berechtigungen. Die Abbruchprüfung mit echtem
Prüfer bestätigt das Ergebnis. Der genaue Abbruchpunkt ist nur beim kontrollierten
Test mit blockierendem Prüfer bekannt.

## Modellmessung

[Messdaten](summary.csv) · [Prüfcode](../engine_mac.cpp) · [Methode](../README.md)

| Profil | Exakte Treffer je Runde | Erster Aufruf | Median Runden 2–3 | Spitzen-RSS |
| --- | --- | ---: | ---: | ---: |
| [Chi](chi.csv) | 3, 3, 3 von 6 | 1,24 s | 258 ms | 881 MiB |
| [Ka](ka.csv) | 6, 6, 6 von 6 | 2,95 s | 618 ms | 2.264 MiB |
| [Kū](ku.csv) | 6, 6, 6 von 6 | 10,61 s | 1.348 ms | 3.973 MiB |

Alle 54 Engineaufrufe liefen erfolgreich. Die sechs historischen Aufgaben nutzen
die Werkzeugfreigaben von 0.7.0. Die späteren Listen- und Kalenderregeln bleiben für
diesen isolierten Vergleich aus. Der Messlauf mit Chi ist damit kein Rückgang der
0.8.0-Regeltreffer. Zeitangaben enthalten die Modellprüfung. Der Spitzenwert umfasst
den gesamten Prozess. Weder unabhängige Genauigkeit noch Telefonleistung lässt sich
hieraus ableiten. Archiv After47.a wie im [Vergleich](../results-080/README.md).

## Freigabegrenzen

Offen bleiben insbesondere reale iPhones, iPads und Android-Geräte, Android-Laufzeit
nach R8, Temperatur und Speicher bei längerer Nutzung, Prozesswechsel, erneuter
Modellstart nach Abbruch, vollständige Lizenzprüfung und externe Freigabe. Kein
Store-Build, keine Veröffentlichung und keine automatische Bereitstellung von Modellen.
