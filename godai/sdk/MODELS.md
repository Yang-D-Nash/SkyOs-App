# Lokale Modellanbindung · GODAI SDK 1.0.0-RC.1

30.12.2026 · main · lokale Arbeitskopie auf Basis 8a320e73. Interner GGUF-Laborpfad.
Kein Store- oder Verteilungsstand. [Mobile Basispakete](MOBILE.md) funktionieren
weiterhin ohne Modellbibliothek. Die Engine und die Gewichte werden weder mitgeliefert
noch heruntergeladen. Ausschließlich vertrauenswürdige lokale Dateien einsetzen.

| Swift | Kotlin | Datei | Bytes |
| --- | --- | --- | ---: |
| .chi | CHI | Qwen3-0.6B-Q4_K_M.gguf | 396705472 |
| .ka | KA | Qwen3-1.7B-Q4_K_M.gguf | 1107409472 |
| .ku | KU | Qwen3-4B-Q4_K_M.gguf | 2497280256 |

Die [festen Prüfsummen](mobile/profiles.inc) stammen aus dem
[lokalen Modellkatalog](NOTICES.md). Bei jeder Änderung der Modellstände auch
die native Bibliothek und die Übereinstimmung der Profile prüfen. Es gibt keine
automatische Herabstufung oder Auswahl eines anderen Dienstes.

## Swift

Das separate Testziel bindet das statische Archiv libgodai_native.a der passenden
Plattform ein. Die optionalen C-Symbole in der [Brücke](mobile/models.cpp) müssen aus
dem Archiv geladen werden. Dafür im finalen Ziel das passende lokale Archiv über
`-Xlinker -force_load -Xlinker "/absoluter/Pfad/libgodai_native.a"` in OTHER_LDFLAGS
einbinden und die bestehende C++-Verlinkung beibehalten. Geräte- und Simulatorarchive
sind verschieden. Für macOS ist ein eigenes kompatibles Archiv nötig. Ohne Symbole
bleibt die Modellfunktion nicht verfügbar.

Der Ordner muss auf einem lokalen Datenträger liegen, im Mobilbetrieb vorzugsweise
im App-Speicher ohne Backup. Keine iCloud-Platzhalter oder Netzlaufwerke übergeben.
Die Funktion akzeptiert eine Datei-URL und öffnet ausschließlich den festen Dateinamen.
Ein Dateipfad allein beweist keine lokale Datenträgerherkunft.

```swift
import Foundation
import GodaiSDK

func request(in directory: URL, model: Godai.Model,
             token: Godai.Cancellation) async -> Godai.Answer {
    await withTaskCancellationHandler(operation: {
        await Task.detached {
            Godai.ask("Was ist ein Storyboard?", model: model,
                      directory: directory, cancellation: token)
        }.value
    }, onCancel: { token.cancel() })
}
```

Die schnelle Vorprüfung ist `Godai.Model.chi.available(in: directory)`.
Für eine neue Anfrage einen neuen Token verwenden. `token.cancel()` kann auch von
einer Stopptaste aufgerufen werden. Der Aufrufer verwirft veraltete Antworten.

## Android

Das separate Hostprojekt stellt libgodai_native.so in seinen lokalen jniLibs-Ordnern
für arm64-v8a und x86_64 bereit. Die Bibliothek muss godai_filename und godai_answer
exportieren. Der SDK-Adapter öffnet ausschließlich diesen festen Bibliotheksnamen im
Linker-Namensraum der App. Keine Bibliothek aus dem Modellordner laden.
Der Ordner für bereitgestellte Gewichte ist `File(context.noBackupFilesDir, "godai")`.
Dateien nicht während des Aufrufs ändern. Es gibt keinen Import oder Netzwerkabruf.

```kotlin
import android.content.Context
import de.skydown.godai.sdk.Godai

// Auf einem Hintergrundthread aufrufen.
fun request(context: Context, model: Godai.Model, token: Godai.Cancellation): Godai.Answer =
    Godai.ask(context, "Was ist ein Storyboard?", model, token)
```

Die Vorprüfung ist `Godai.available(context, Godai.Model.CHI)`. Zum Abbrechen
`token.cancel()` aufrufen. Ein abgebrochener Kotlin-Job muss den Token ebenfalls
signalisieren, sofern der Thread nicht unterbrochen wird.

## Ablauf und Grenzen

1. Die Vorprüfung prüft Systembudget, Dateityp, Größe, Profilnamen und native Symbole.
   Sie berechnet keine Prüfsumme und garantiert keinen erfolgreichen Start.
2. Der explizite Aufruf ask läuft synchron außerhalb des UI-Threads. Der Kern validiert
   bis zu 2.048 UTF-8-Bytes und erhält genau eine Frage ohne Verlauf, Katalog oder Filmfelder.
3. Die Engine muss die Prüfung des geöffneten Deskriptors aufrufen. Die SDK-Brücke
   vergleicht den erwarteten SHA-256-Wert mit dem eigenen Katalog. CryptoKit bzw.
   MessageDigest prüfen die Datei blockweise. Vor dem Modellstart wird das Budget erneut geprüft.
4. Ein Abbruch wird bei den Prüfschritten und an den Abbruchpunkten der Engine ausgewertet.
   Es gibt keine harte Zeitgarantie. Ausschließlich die endgültige Antwort wird übergeben.
   Fehler liefern keinen Teiltext. Bei gleichzeitiger Nutzung kann die Engine busy melden.
5. Die Ausgabe trägt unverifiedEngine, die Quelle gguf/Dateiname und die SDK-Version.
   Die Engine kann intern Regeln anwenden. Das ist kein Beleg für reine Modellgenerierung.
   Die gesonderte Werkzeugauswahl für resolve steuert diese internen Regeln nicht.

Vorläufige Untergrenzen für verfügbaren Speicher sind 1,2 / 1,9 / 3,6 GB.
Ka benötigt zusätzlich 5 GB physischen Speicher und vier aktive Kerne, Kū mindestens
7 GB und sechs Kerne bei normaler Temperatur. Energiesparen beschränkt die Auswahl auf Chi.
Android sperrt Low-RAM-Geräte, Speicherdruck und Geräte unter 3,5 GB. Ohne thermische
Information vor API 29 bleibt Kū gesperrt. macOS verwendet freien plus inaktiven
Speicher als Schätzung, iOS das Prozessbudget. Die Werte sind konservative
Entwicklungsannahmen aus den bisherigen Profilen und noch nicht mobil kalibriert.
Auch nach einer erfolgreichen Prüfung kann der verfügbare Speicher sinken.

## Geräteprüfung in 0.7.0

Swift liefert über `Godai.Model.ku.budget` und Kotlin über
`Godai.budget(context, Godai.Model.KU)` die erste aktuell greifende Einschränkung
für Temperatur, Speicher, Stromsparmodus, Hardware oder fehlende Systeminformationen.
Ready beschreibt nur die Ressourcen. Die Prüfung von Bibliothek und Datei bleibt
Aufgabe von available. Den Zustand vor jedem Start neu ermitteln.

## Lokaler Nachweis und offene Abnahme

Am 30.12.2026 wurden alle drei vorhandenen GGUF-Dateien auf Yotta vollständig mit
`shasum -a 256` gelesen und mit den Katalogwerten verglichen. Alle drei stimmten
überein. Symbolprüfung mit nm für das lokale iOS-Gerätearchiv und llvm-nm für
beide Android-Bibliotheken ergab godai_filename und godai_answer. Die iOS- und Android-Bibliotheken wurden nicht auf Geräten ausgeführt.
[Prüfergebnisse mit der macOS-Laufzeit und offene Fälle](research/results-2026-12-30/README.md).
Keine privaten Inhalte für die Abnahme verwenden.
