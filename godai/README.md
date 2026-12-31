# Godai · eigenständige Apps und gemeinsamer Kern

**Lokaler Entwicklungsstand, nicht veröffentlicht.** Godai startet ohne SKYDOWN-Konto, API-Schlüssel, Proxy oder Firebase. Die eigenständigen Apps lesen weder SKYDOWN-Chats noch Konten oder Aufträge. Sie zeigen nur den aktuellen Austausch und den laufenden Entwurf. Beim Verlassen der Sitzung bzw. beim Inaktivwerden wird der Sitzungszustand verworfen. Ein späterer Start holt nichts nach.

| | iOS | Android |
| --- | --- | --- |
| Projekt | [Godai.xcodeproj](ios/Godai.xcodeproj), Schema `Godai` | [Gradle-Modul](android/build.gradle.kts) `:godaiAndroid` |
| Mindestplattform | iOS 18.5, iPhone und iPad | Android 8 (API 26) |
| Gerätemodell | Nur bei lokaler Verfügbarkeit ab iOS 26 | Qwen3-0.6B CPU INT4 im lokalen Release und in vorbereiteten Debug-Builds |
| Ohne Gerätemodell | SKYDOWN-Guide, Textzähler und Rechner | SKYDOWN-Guide, Textzähler und Rechner |

`de.skydown.godai`, Version 1.0 (1), ist die lokale Entwicklungskennung beider Apps. Sie ist keine Bestätigung einer Store-Registrierung. SKYDOWN bleibt eine separate App mit eigener Identität und eigenen Diensten.

## Was schon funktioniert und wo die Grenzen liegen

- **Themen:** SKYDOWN, Musikvideo, Filme, Pakete, Leistungen. Vier Filmbeispiele, öffentliches Markenwissen und 15 Leistungspakete liegen in der App. Die Beträge gelten für den mitgelieferten Katalogstand, nicht als Live-Angebot. Keine Anfrage oder Buchung wird ausgelöst.
- **Berechnen:** Antippen setzt `18 * (42 + 8)` ein. Vor dem Abschicken kannst du den Ausdruck ändern. Dezimalpunkt und Komma, Klammern und Grundrechenarten werden lokal interpretiert. Ein vorangestelltes `#calc` erzwingt die Berechnung. Keine Ausführung von Skripten. Auf zehn Nachkommastellen gerundete Ergebnisse sind mit ≈ markiert. Nicht für Abrechnungen.
- **Text zählen:** Nach `#count ` eigenen Text tippen. Godai zählt durch Leerraum getrennte Wörter, Unicode-Codepunkte und Zeilen. Äußere Leerzeichen und Leerzeilen werden entfernt. Wortzählung ist keine sprachspezifische Segmentierung.
- **Eingabe:** Das eigene Tastenfeld nutzt keine externe Tastatur-App. 2.048 UTF-8-Bytes pro Eingabe, nicht 2.048 Buchstaben. Kein Einfügen aus der Zwischenablage, Mikrofon oder Dateiimport. Kein gespeicherter Gesprächskontext.
- **Sprachen:** Die 32 Bedienelemente und Zustandsmeldungen sowie die Pakettexte liegen in Deutsch, Englisch, Spanisch, Französisch, Italienisch, Japanisch, Niederländisch, Polnisch, Portugiesisch und Türkisch vor. Die redaktionellen SKYDOWN-Fakten und Credits sind deutsch. Das ist keine Zusage gleicher Sprachabdeckung eines Gerätemodells.

## Wie der Kern geteilt wird

SKYDOWN und die Einzel-App kompilieren **je Plattform** dieselbe Implementierung. Swift und Kotlin sind zwei native Implementierungen mit gemeinsamem Datenvertrag, kein eigenes trainiertes Basismodell.

1. [Swift](../Skydown%20App/GodaiCore/GodaiLocalEngine.swift) und [Kotlin](../androidApp/src/main/java/godai/local/GodaiLocalEngine.kt) begrenzen den Entwurf und bearbeiten zuerst deterministische Werkzeuge. Danach folgt der lokale Suchindex. Bei einer offenen freien Frage kann Android das mitgelieferte Modell und iOS das verfügbare [Gerätemodell](https://developer.apple.com/documentation/foundationmodels/systemlanguagemodel) ohne Tools und ohne bisherige Antworten verwenden. Keine alternative Online-Route bei Fehler oder Nichtverfügbarkeit.
2. [Öffentliche Werke](../shared/contracts/godai-public-works.json), Katalog und Übersetzungen sind die einzigen drei Inhaltsdateien. Das Xcode-Projekt referenziert die nativen Quelldateien direkt. Gradle übernimmt nur explizit aufgeführte Kotlin- und Datendateien in das Buildverzeichnis. Generierte Kopien niemals von Hand bearbeiten.
3. Das Android-Manifest fordert keine Berechtigungen an. [ML Kit](https://developers.google.com/ml-kit/terms) ist nicht eingebunden: Neben lokaler Verarbeitung dokumentiert Google auch die Übertragung von Nutzungs- und Leistungsdaten. Die verwendete GenAI-Bibliothek ist fest auf 0.14.0 begrenzt; der Kern deaktiviert ONNX-Telemetrie vor dem Laden des Modells. Die allgemeine SKYDOWN-App nutzt außerhalb von Godai weiterhin eigene Netzwerkdienste.
4. Keine Cloud-Verläufe, Remote-Agenten, Bildgeneratoren, Werbe-SDKs, Abos oder Analysebibliotheken in den Einzel-Apps. Keine Übernahme von Nutzereingaben für Training, Research oder Akademie. Die Grenzen des eingebetteten Einstiegs und der Altdaten stehen in [Godai lokal](../docs/godai-local.md).

## Lokale Generation

Für drei unterschiedlich große Modellvarianten ist ein [gemeinsamer GGUF-Kern](native/README.md)
als eigener lokaler Buildpfad in beiden Apps eingerichtet (Chi, Ka, Kū). Kein Wechsel
zur Cloud. Die nachfolgenden Angaben zu Systemmodell und ONNX beschreiben nur die
Standard-Builds ohne GGUF. [Praxis und Quellen](../docs/academy/verantwortung.md).

Auf iOS und Android erscheinen Antworten schrittweise. **Stoppen** verwirft die Ausgabe
und legt die eingegebene Frage wieder in den leeren Entwurf. Leeren oder Verlassen schließt
die Sitzung. Chi, Ka und Kū können im GGUF-Modus bis zu acht vollständige
Runden als [flüchtigen Kontext](../docs/godai-local.md) nutzen. Vor einem unabhängigen Thema
die Ansicht leeren. Keine früheren Sitzungen. Auch Apple-Systemmodell und Android-ONNX
nutzen nur vollständige Runden des aktiven Dialogs, soweit ihr Eingabebudget reicht.
Die beiden Plattformen verwenden unterschiedliche Modelle; gleiche Formulierungen und
Antwortqualität sind nicht zugesichert. Es handelt sich nicht um ein eigenes Basismodell.

Für Android siehe [Modellpaket und Einrichtung](android/MODEL.md). SKYDOWN und Godai
verwenden denselben Adapter. Er setzt einen 64-Bit-Prozess
(arm64-v8a oder x86_64), mindestens 3,5 GB gemeldetes RAM und vor dem Laden 1,2 GB
verfügbares RAM voraus. Die Ausgabe richtet sich nach dem Profil, der formatierte
Eingang auf 768. Die Zeitgrenze von 120 Sekunden greift zwischen nativen Decodierschritten,
nicht während einzelner blockierender Aufrufe. Stopp unterbindet verspätete UI-Ausgaben.

### Automatische Leistungsprofile

Für jede freie Antwort wählt Godai lokal ein Profil. Die Anzeige bei der Antwort gehört
zu diesem Vorgang. Es sind weder Abos noch drei verschiedene Modellgewichte. Android
verwendet dasselbe Qwen-Paket, iOS das verfügbare lokale Systemmodell. Die Plattformen
zählen Tokens unterschiedlich. Die Länge ist ein Maximum, keine Zusage.

| Profil | Neue Tokens bis | Android CPU-Threads | Vorschau frühestens alle |
| --- | ---: | ---: | ---: |
| Lite | 192 | 2 | 100 ms |
| Standard | 384 | 3 | 50 ms |
| Advanced | 768 | 4 | 40 ms |

Lite bei Energiesparen, stärkerer Wärme, unter 5 GB Gesamt-RAM oder weniger als vier
verfügbaren Prozessorkernen. Advanced ab 7 GB und sechs Kernen bei normaler Temperatur,
sonst Standard. Android berücksichtigt zusätzlich freien RAM: unter 1,8 GB Lite, Advanced
erst ab 3 GB und mit Temperatursignal (Android 10+). Die Mindestanforderungen oben gelten
auch für Lite. iOS verwaltet seine Modellressourcen selbst. Bei kritischer Hitze startet
keine Generierung. Kein automatischer Neuversuch und keine Cloud bei Abbruch oder Fehler.
Die Auswahl ist eine Startentscheidung und kein fortlaufendes Temperaturmonitoring.

Im Android App Bundle liegt das Modell einmalig in einem Installationspaket. Es kommt mit
der jeweiligen App. Eine einzelne QA-APK enthält dieselben Daten direkt. Zum ersten
Modellstart benötigt jede App zusätzlich rund 511 MiB für verifizierte Modell-Dateien
im privaten Ordner ohne Backup. Keine Eingaben in dieser Ablage. Nur ein Debug-Build ohne
vorbereiteten Cache darf ohne Modell erstellt werden. Ein unvollständiges Paket stoppt den Build.
Nur die Inferenzbibliotheken benötigen ARM64 oder x86-64. Der Guide und die übrigen
SKYDOWN-Funktionen brauchen das Sprachmodell nicht.

## Lokal bauen und prüfen

Vom Repository-Stamm. Xcode mit iOS-26-SDK, Android SDK 37, JDK 21 und bereits vorhandene Gradle-Abhängigkeiten verwenden. Beispiel für ein separates Buildverzeichnis auf dem Arbeitsvolume:

```sh
xcodebuild -project godai/ios/Godai.xcodeproj -scheme Godai -configuration Debug \
  -destination 'generic/platform=iOS Simulator' -disableAutomaticPackageResolution \
  -derivedDataPath /Volumes/SkyOS-Workspace/BuildCache/GodaiLocal CODE_SIGNING_ALLOWED=NO build

scripts/gradle_local_ssd.sh :godaiAndroid:assembleDebug :androidApp:compileDebugKotlin --offline -x test
node scripts/check_godai_local.mjs
node scripts/check_godai_standalone.mjs
node scripts/check_godai_artifacts.mjs \
  /Volumes/SkyOS-Workspace/BuildCache/GodaiLocal/Build/Products/Debug-iphonesimulator/Godai.app \
  godai/android/build/outputs/apk/debug/godaiAndroid-debug.apk \
  /Pfad/zum/Android-SDK/build-tools/36.0.0/aapt2
```

Der Paketcheck erwartet das vollständige Modell. Für einen absichtlich ohne Modell
gebauten Debug-Stand als letztes Argument nach dem aapt2-Pfad `guide` angeben.

Der letzte Befehl inspiziert bereits gebaute Debug-Produkte auf macOS. Er vergleicht Inhalte, Frameworks, Sprachressourcen, APK-Manifest und DEX-Verweise, ohne die Apps zu starten. Vor Freigabe bleiben die [Geräteprüfungen](../docs/godai-local.md#abnahme-vor-einer-veröffentlichung) einschließlich Netzwerkverkehr, Sitzungswechsel, Bedienung und Modellverfügbarkeit notwendig. Keine der hier genannten Prüfungen ist ein Beweis für das Verhalten von Betriebssystemdiensten oder eine sichere Speicherlöschung.
