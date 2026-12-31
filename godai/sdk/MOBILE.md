# GODAI SDK 1.0.0-RC.1 für Swift und Kotlin

Interne Quellpakete vom 30.12.2026 auf main, lokale Basis 8a320e73. Die folgenden
Einbindungen gelten für ein separates lokales Beispielprojekt. Keine Änderung einer
SKYDOWN-App oder einer bestehenden GODAI-App ist erforderlich.

## Release Candidate

[Pakete und Werkzeugstände](RELEASE.md) · [Prüfprotokoll](research/results-rc1/README.md).
Bei der Integration das AAR oder das Quellmodul auswählen.

## Neu in 0.9.0

In beiden Sprachen liefert `Godai.ground("Wie heißt der rote Planet?")` die lokale
Antwort mit Quellenkennung. Ohne Beleg bleibt der Text leer. [Details](KNOWLEDGE.md).
Der Vergleich mehrerer eigener Tabellen ist derzeit nur in C++ verfügbar.

## Neu in 0.8.0

Nur ausdrücklich ausgewählte Werkzeuge werden bei resolve verwendet.
Swift: `Godai.resolve("Was ist 21 mal 4? Nur die Zahl.", tools: [.instructions])`.
Kotlin: `Godai.resolve("Was ist 21 mal 4? Nur die Zahl.", setOf(Godai.Tool.INSTRUCTIONS))`.
Für [strukturierte Felder](README.md) entsprechend .fields bzw. Godai.Tool.FIELDS
freigeben. Direkte Modellaufrufe mit ask führen diese neuen SDK-Regeln nicht aus.
Die C++-Messungen mit resolveWithEngine sind keine mobilen Messungen.

## Umfang

| Fähigkeit | Swift und Kotlin | C++ |
| --- | --- | --- |
| Vergleich, Klassenlogik, Mengenrechnung, Glossar | ja | ja |
| Status, Einordnung, Quelle und Revision | ja | ja |
| Untertitel und Laufzeit einzeln prüfen | ja | ja |
| Eigene Tabellen und direkte Werkzeugwahl über run | offen | ja |
| [Modellfrage, Verfügbarkeit und Abbruch](MODELS.md) | mit separater Laufzeit | mit separater Laufzeit |

Beide Pakete verwenden dieselben [C++-Quellen](src) und dieselbe [Brücke](mobile/bridge.cpp).
Kein Netzwerkcode, Modell, API-Key, Konto oder Berechtigungsdialog. Der interne
Modellwert Chi wird für die regelbasierte Sitzung benötigt und lädt keine Gewichte.
Die Adapterquellen liegen in godai/sdk. Gewichte und native Modellbibliothek bleiben separat. Den gesamten Ordner
zusammenhalten. Die Unterordner android und apple allein reichen nicht aus.

## Swift

Das lokale [Paket](Package.swift) mit dem Produkt GodaiSDK wird über seinen Ordner
eingebunden. Swift-Tools 5.9, iOS ab 15 und macOS ab 12 sind deklarierte Ziele.
Es gibt keine entfernten Paketabhängigkeiten. Die Version steht in Godai.version.
Beispiel für einen lokalen SwiftPM-Host mit dem SDK im Nachbarordner namens sdk

```swift
// In dependencies des Pakets
.package(path: "../sdk")
// In dependencies des aufrufenden Targets
.product(name: "GodaiSDK", package: "sdk")
```

```swift
import GodaiSDK

let answer = Godai.resolve("Alle Eulen sind Tiere. Sind alle Tiere Eulen?",
                           tools: [.categories])
// Erwartet werden .ok, .insufficient und "unbekannt".
let review = Godai.duration(confirmed: true, allowed: true,
                            targetSeconds: 120, actualSeconds: 124)
// Erwartet wird .durationMismatch.
```

## Android

Das [Bibliotheksmodul](android/build.gradle.kts) setzt ein lokal eingerichtetes
Gradle-Projekt mit com.android.library 9.1.1 und integriertem Kotlin voraus.
Android SDK 37, NDK 29.0.14206865 und CMake 3.31.6 müssen bereits lokal verfügbar
sein. Ziel ab API 26, arm64-v8a und x86_64. Gradle ausschließlich offline mit
lokaler Distribution verwenden und automatisches SDK-Nachladen abschalten.
Fehlende Komponenten führen zum Abbruch. Das Modul enthält keinen eigenen Wrapper,
keine Repository-Deklaration und keine Abhängigkeit von einem App-Modul.

```kotlin
// settings.gradle.kts des separaten Hosts
include(":godaiSdk")
project(":godaiSdk").projectDir = file("../sdk/android")
```

```kotlin
// Im aufrufenden Modul
dependencies { implementation(project(":godaiSdk")) }
```

```kotlin
import de.skydown.godai.sdk.Godai

val answer = Godai.resolve("Alle Eulen sind Tiere. Sind alle Tiere Eulen?",
    setOf(Godai.Tool.CATEGORIES))
// Erwartet werden OK, INSUFFICIENT und "unbekannt".
val review = Godai.duration(confirmed = true, allowed = true,
    targetSeconds = 120, actualSeconds = 124)
// Erwartet wird DURATION_MISMATCH.
```

Die JNI-Bibliothek heißt godai_sdk_mobile. Die mitgelieferten R8-Regeln schützen
die nativen Methodennamen. Ein späterer AAR-Build erfolgt über das Bibliotheksziel
:godaiSdk:assembleRelease in einem vorbereiteten Offline-Projekt.

## Vertrag und Grenzen

Jeder Aufruf ist synchron und verwendet eine neue Sitzung. Keine Speicherung,
kein Modellwechsel, keine Übernahme aus vorherigen Aufrufen. Ohne Werkzeugauswahl
wird eine gültige Anfrage über resolve abgelehnt. ask ist ein eigener expliziter Modellaufruf. Die Grenze beträgt 2.048 UTF-8-Bytes.
Kein stilles Kürzen. Ein Ergebnis mit Status ok kann einen Widerspruch oder
unzureichende Angaben melden. Die Einordnung vor der Anzeige auswerten.

Die beiden true-Werte in den Beispielen sind synthetisch. Der Host prüft in jedem
Vorgang Projektbestätigung, Berechtigung und explizite Auswahl beider Felder vor
dem Auslesen. Nicht ausgewählte Angaben als nil beziehungsweise null übergeben.
Die Wrapper verweigern solche Aufrufe vor Übergabe an C++. Unbekannte Untertitelwerte
als unknown bzw. UNKNOWN angeben. Laufzeiten sind positive ganze Sekunden bis
2.147.483.647. Jede Prüfung ergibt nur einen Hinweis für den Creative Director.

## Herkunft und Abnahme

Die vier Regelheader unter vendor/rules und vendor/godai.h sind lokale, bytegleiche
Kopien der Dateien aus godai/native bzw. godai/native/include vom 30.12.2026.
Sie machen die Pakete unabhängig vom Verzeichnisbaum des Hosts. Vor jeder neuen
Version gegen die gemeinsamen Quellen vergleichen und Änderungen koordinieren.
Keine automatischen Aktualisierungen. Modellgewichte und llama.cpp sind nicht enthalten.
Rechte an Quelltexten und Glossarinhalten vor externer Verteilung prüfen.
Die interne Bereitstellung enthält keine Freigabe zur Weitergabe.

Der RC wurde für iOS-Geräte und Simulator gelinkt und im Simulator ohne Gewichte
ausgeführt. Das Android-AAR wurde gebaut und auf der Host-JVM mit lokaler JNI-Brücke
geprüft. Die Abnahme auf physischen Geräten steht aus.
