# GODAI SDK 1.0.0-RC.1

Interner Release Candidate vom 30.12.2026. [Abnahmebericht](research/results-rc1/README.md)
und [Komponentenprüfung](NOTICES.md). Keine Freigabe zur externen Verteilung.

## Einstieg

- Das Quellarchiv enthält das lokale [Swift-Paket](Package.swift), das Android-Modul
  und die C++-Quellen samt Beispielen. Das entpackte Verzeichnis direkt als lokales
  Swift-Paket auswählen. Produkt GodaiSDK. [API und Beispiele](README.md).
- Android: Das AAR in einem separaten Kotlin-Projekt mit minSdk 26 als lokale
  Datei einbinden, etwa mit `implementation(files("libs/GodaiSDK-1.0.0-RC.1.aar"))`.
  Der Host benötigt die Kotlin-Standardbibliothek. ARM64 und x86_64 sind enthalten.
  Keine zusätzliche Einbindung des Quellmoduls im selben Ziel.
- macOS ARM64: Im Binärarchiv liegen die öffentlichen C++17-Header in include und
  die statische Bibliothek in lib. Gegen libc++ linken. Für iOS das Swift-Paket verwenden.
- Die optionalen GGUF-Gewichte und die zugehörige Engine sind nicht enthalten.
  Eingebaute Regeln, Wissensabfragen und Filmprüfungen benötigen beides nicht.
  [Modelle](MODELS.md) · [Swift und Android](MOBILE.md) · [Quellen](KNOWLEDGE.md).

## Schnittstellenstand

Stabilisiert für die RC-Prüfung sind die öffentlichen C++-Header sowie die
Swift- und Kotlin-Aufrufe resolve, ground, ask, die Geräteprüfung und die beiden
Filmprüfungen. Numerische Statuswerte 0–13, Einordnung, Profile und mobile
Freigabemasken werden [geprüft](checks/rc_contract.cpp). C-Brücke und JNI sind
interne Implementierungsdetails. Keine binäre Kompatibilitätszusage über verschiedene
Compiler oder SDK-Versionen hinweg. CMake führt den numerischen Projektwert 1.0.0,
die vollständige Kennung steht in GODAI_SDK_VERSION und den Laufzeit-APIs.

ground bleibt strikt lokal und modellfrei. Bei fehlendem Beleg keine automatische
Weiterleitung an ask. Private Anfragen und einmalige Filmprüfungen bleiben getrennt.
Der Host kontrolliert Herkunft und Freigabe der Angaben, verwirft veraltete Ergebnisse
und entscheidet über jede Übernahme. Kein automatischer Modellwechsel oder Cloudzugang.

## Lokale Wiederholung

Alle Befehle im SDK-Verzeichnis mit bereits vorhandenen Werkzeugen ausführen.
Die Skripte erwarten neue Zielordner. Die Platzhalter stehen für lokale absolute
Pfade. Keine Installationen, Gradle-Wrapper oder Projektziele der App verwenden.

1. Apple clang 21, CMake 3.31.6 und Ninja im PATH. Mit
   `bash release/macos.sh "$MAC"` das statische Archiv und die Regelfälle bauen.
   Für Gerät und Simulator `bash release/apple.sh "$IOS"` verwenden. Der reine
   Testprozess iphonesimulator/smoke kann über simctl spawn in einem bereits
   gestarteten eigenen Simulator ausgeführt werden.
2. JDK 21, lokales Gradle 9.3.1, AGP 9.1.1, Kotlin 2.3.20 mit API- und Sprachstand
   2.2, Android SDK 37, Build-Tools 36.0.0 und NDK 29.0.14206865 verwenden.
   JAVA_HOME, ANDROID_HOME und einen vollständigen lokalen Gradle-Cache angeben.
   Beim RC lag der Cache über GRADLE_RO_DEP_CACHE vor, GRADLE_USER_HOME war
   ein separates Arbeitsverzeichnis. `bash release/android.sh "$GRADLE" "$ANDROID"`
   baut ausschließlich das SDK. Das Ergebnis liegt unter
   `$ANDROID/android/build/outputs/aar/android-release.aar`. Diese Datei als
   AAR setzen. Mit `bash release/check_android.sh "$AAR"` prüfen. KOTLINC kann
   auf den lokalen Kotlin-Compiler aus Android Studio verweisen.
3. `bash release/validate.sh "$RESULTS" "$ARCHIVE" "$MODELS"` prüft Regeln,
   Datenschutz, Wissen, mobile Statuswerte und das Swift-Paket. Die letzten zwei
   Parameter sind optional und aktivieren den zusätzlichen Isolationstest mit
   dem lokalen macOS-Archiv und Modellordner. Die vollständige Engine-Messung mit
   `bash research/validate_mac.sh "$ARCHIVE" "$MODELS" "$ENGINE_RESULTS"` ist separat.
4. `python3 release/package.py "$AAR" "$MAC/libgodai_sdk.a" "$DIST"` erzeugt alle
   drei Pakete aus der expliziten Dateiliste mit festen Archivzeitstempeln.
   Im Ausgabeordner mit `shasum -a 256 -c SHA256SUMS` prüfen. Die Prüfsummen sind
   keine Signatur. Für einen bytegleichen Vergleich identische Quellen, eingefrorene
   Prüfprotokolle, Werkzeugversionen, Architektur und Kompressionsbibliothek verwenden.
