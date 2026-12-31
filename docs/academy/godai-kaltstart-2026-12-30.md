# Godai Chi · Kaltstart und Vorbereitung

30.12.2026 · Lokal über main 8a320e73. [Ausgangsstand](godai-optimierung-2026-12-30.md) · [Modellherkunft](../../godai/native/README.md).

## Was beim Tippen geschieht

SKYDOWN und die separate Godai-App starten im GGUF-Modus einen optionalen
Vorbereitungsschritt 350 ms nach Wechsel zu einer Eingabe mit Buchstaben am Anfang.
Das ist keine Wartezeit nach jedem Tastendruck. Auf Geräten mit Chi-Profil, bei
ausgeschaltetem Energiesparmodus und nominaler Temperatur (soweit messbar) lädt
ein Worker das lokale Modell und berechnet ausschließlich den festen Systemtext.
Die [native Schnittstelle](../../godai/native/include/godai.h) nimmt dafür weder
einen Entwurf noch ein Ausgabeziel entgegen. Unter Android kann das die lokale
Bereitstellung der 396.705.472 Byte großen Modelldatei vorziehen.

[Swift](../../godai/native/apple/GodaiGGUF.swift) wartet auf einen bereits gestarteten
Worker, [Kotlin](../../godai/native/android/GodaiDeviceModel.kt) serialisiert über
dieselbe Sperre wie die Ausgabe. Bei frühem Senden zählt die verbleibende Zeit mit.
Der [Kern](../../godai/native/godai.cpp) prüft vor jeder echten Antwort wieder die
gesamte Datei (SHA-256), auch nach erfolgreicher Vorbereitung. Neue Kontexte pro
Frage; der 45-Sekunden-Cache enthält weder Nutzertokens noch Antworten. Eine erneute
Vorbereitung bei vorhandenem Präfix verlängert die Frist nicht. Keine Cloud oder
neuen Berechtigungen. Die Vorbereitung kostet auch dann Energie, wenn nicht gesendet wird.

## Lokale Messung

[Swift-CLI](../../scripts/godai-bench/GodaiBench.swift) im ARM64-Simulator iOS 27.0,
[Java-CLI](../../scripts/godai-bench/GodaiBench.java) über app_process auf Android 37.2
ARM64, zwei virtuelle Kerne, 4 GiB, temporäres AVD ohne externen Netzzugriff.
Je Prozess: Modellordner und Profilindex 0, optional --prepare-chi, drei identische
synthetische Einwortfragen zur Hauptstadt Frankreichs. Kalt = neuer Prozess ohne
Modell im Anwendungscache, kein Zurücksetzen des OS-Dateicaches. Vorbereitet =
erst nach Ende der getrennt gemessenen Vorbereitung senden. Ohne UI, Profilwahl,
350-ms-Auslöser, Asset-Entpacken und Prozessstart. Keine App-Installation.
Wechselnde Mac-Last einschließlich parallelem Videoexport; keine Hochrechnung auf
Kundengeräte. Reihenfolge je Plattform ohne Phasenausgabe: vorbereitet, kalt, kalt,
vorbereitet. Millisekunden je Aufruf: erster nichtleerer Text / vollständige Antwort.

Plattform / Modus | Vorbereitung | Frage 1 | Frage 2 | Frage 3
---|---:|---:|---:|---:
iOS Chi vorbereitet | 18072 | 6083/8649 | 23579/25757 | 2860/4719
iOS Chi kalt | – | 5640/5804 | 1386/1777 | 1067/1458
iOS Chi kalt | – | 2837/2958 | 647/783 | 809/908
iOS Chi vorbereitet | 1719 | 562/634 | 433/508 | 419/476
Android Chi vorbereitet | 1719 | 869/1036 | 849/970 | 620/734
Android Chi kalt | – | 1400/1504 | 612/721 | 589/694
Android Chi kalt | – | 1365/1472 | 613/718 | 594/699
Android Chi vorbereitet | 1042 | 587/691 | 585/690 | 603/712
iOS Ka kalt | – | 5318/5398 | 1333/1361 | 927/954
iOS Kū kalt | – | 19669/19854 | 5844/6169 | 6238/6359
iOS Chi kalt Diagnose | – | 2730/2787 | 415/499 | 407/464
iOS Chi vorbereitet Diagnose | 1200 | 434/525 | 446/513 | 384/437
Android Chi kalt Diagnose | – | 2057/2164 | 1098/1269 | 1524/1726
Android Chi vorbereitet Diagnose | 2574 | 1002/1179 | 1315/1571 | 1193/1464

**Entscheidung:** Kein Chi-Kaltstart unter 1 s. Vorbereitet in drei von vier
Serien ohne Diagnose unter 1 s ab Anfrage, aber nicht verlässlich. Erste iOS-Serie
direkt nach Simulatorstart mit hoher Systemlast. Ka unter 2 s nur bei Folgefragen,
Kū nie unter 4 s. Beide größeren Profile bestanden die Einwortprobe auf iOS.
Android Ka und Kū nicht erneut gemessen. Nächste Messung: zeitlich getrennt vom
Simulatorstart, mit früher und später Eingabe, realer Verfügbarkeit des Modells
und Speicherlast. Keine Abnahme anhand der Bestwerte.

## Diagnose und verworfene Versuche

Separater Lauf mit GODAI_BENCH_TIMING=ON, nur Zeitintervalle, keine Eingabeprotokolle
im Kern. iOS Chi kalt: 1.645 ms Prüfung, 644 Laden, 9 Kontext, 204 Systemtext,
202 Eingabe. Android: 334, 106, 22, 969, 619 ms. Das sind Einzelmessungen,
keine konstanten Plattformkosten. Nach Vorbereitung blieb die volle Prüfung
bei 268 bzw. 298 ms. Der zusätzliche Hash ist beabsichtigt.
Das Abschalten der optimierten Gewichtsaufbereitung verlängerte einzelne Folgezeiten.
Ein kürzerer Systemtext und eine zusätzliche Formatvorgabe überzeugten in den
Gegenproben nicht. Alle drei Experimente verworfen.

Chi antwortete trotz verlangtem Einwortformat „Frankreich: Paris“. Inhaltlich richtig,
strenger Formattest nicht bestanden. Kein Wegschneiden und keine Sonderregel für
die Testfrage. Die [negative Kontrolle](../../scripts/godai-bench/GodaiIsolation.swift)
bestand mit dem beibehaltenen Systemtext: nach Frankreich Italien ohne Paris,
dann verweigerte Prüfung mit Status unavailable und ohne Ausgabe. Keine allgemeine
Datenschutz- oder Antwortqualitätsfreigabe daraus ableiten.

## Prüfstand

Native Bibliotheken für iOS-Geräte und Simulator (ARM64) und Android (ARM64 und
x86_64) gebaut, Messschalter im finalen Paket überall OFF. Neun Android-Teile
gegen die drei Modellhashes geprüft, 16-KiB-Ausrichtung und JNI-Namen kontrolliert.
Offline-Release-Kompilierung beider Android-Hosts, Swift-Typprüfung des Einzel-Hosts
mit gemeinsamem Kern und Syntaxprüfung der SKYDOWN-Ansicht. Kein neuer iOS-Gesamtbuild.
Statische Checks: check_godai_local, check_godai_standalone, check_shop_boundaries
und git diff --check. Keine Messung des automatischen UI-Auslösers oder echter Geräte.
