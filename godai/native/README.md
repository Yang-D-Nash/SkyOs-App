# Godai · gemeinsame lokale GGUF-Laufzeit

**Lokaler Buildpfad · 30.12.2026 · keine Storefreigabe.** Die gemeinsame C-Schnittstelle ist für
SKYDOWN und die Einzel-App vorgesehen. Die aktuellen App-Targets bleiben bei
[Systemmodell bzw. ONNX](../README.md). Der neue Kern wird nicht automatisch in
diese Targets gelinkt. Es gibt keinen HTTP-Client und keinen Download im Modellpfad.

| Godai-Variante | Geräteprofil | Basis und Herkunft | Dateigröße |
| --- | --- | --- | ---: |
| Godai Chi 地 | Lite | [Qwen3-0.6B, Unsloth](https://huggingface.co/unsloth/Qwen3-0.6B-GGUF/tree/50968a4468ef4233ed78cd7c3de230dd1d61a56b) | 396.705.472 B |
| Godai Ka 火 | Standard | [Qwen3-1.7B, Unsloth](https://huggingface.co/unsloth/Qwen3-1.7B-GGUF/tree/d7f544eead698dbd1f15126ef60b45a1e1933222) | 1.107.409.472 B |
| Godai Kū 空 | Advanced | [Qwen3-4B, Qwen](https://huggingface.co/Qwen/Qwen3-4B-GGUF/tree/bc640142c66e1fdd12af0bd68f40445458f3869b) | 2.497.280.256 B |

Alle drei: GGUF v3 / Q4_K_M. Die Namen beschreiben Varianten der Godai-Anwendung,
keine selbst trainierten Basismodelle und keine Änderung bestehender Tarifrechte.
Die Stufe folgt bei jedem Aufruf dem lokalen Geräteprofil des Hosts. Für die größeren
Modelle sind die bisherigen Schwellen vor einer Aktivierung auf Hardware neu zu messen.
Ohne passendes Paket keine Generierung; kein automatischer Wechsel zu einem Server.

## Reproduzierbarer Labor-Build

Voraussetzungen: [Android SDK / NDK und CMake](https://developer.android.com/studio/projects/install-ndk)
(NDK 29.0.14206865, CMake 3.31.6, Ninja im PATH), Node.js, für Apple Xcode.
Aus dem Repo-Stamm. OUT ist ein neuer absoluter Pfad außerhalb von Git, ARCHIVE und
MODELS sind absolute lokale Quellpfade. ANDROID_NDK_HOME zeigt auf das NDK.
Keine Installer, Downloads oder Modellaufrufe im Vorbereitungsskript.

```sh
node scripts/prepare_godai_native.mjs iphoneos "$OUT" "$ARCHIVE" "$MODELS"
node scripts/prepare_godai_native.mjs android "$OUT" "$ARCHIVE" "$MODELS"
scripts/gradle_local_ssd.sh --offline -PgodaiNativeRoot="$OUT" -PallowDebugReleaseSigning=true :godaiAndroid:compileReleaseJavaWithJavac :androidApp:compileReleaseJavaWithJavac
xcodebuild -project godai/ios/Godai.xcodeproj -scheme Godai -configuration Release -destination 'generic/platform=iOS' -derivedDataPath "$OUT/dd" -disableAutomaticPackageResolution -skipPackageUpdates -xcconfig godai/native/apple/GodaiNative.xcconfig GODAI_REPO="$PWD" GODAI_NATIVE_ROOT="$OUT" CODE_SIGNING_ALLOWED=NO build
```

SKYDOWN verwendet dieselben Modellparameter mit eigenem Projekt, Scheme und DerivedData.
Für Apple-Silicon-Simulatoren statt iphoneos separat iphonesimulator vorbereiten.
Android: lokale APK-Konfiguration, keine Play-Bundles. Teile von höchstens 512 MiB;
pro App zusätzlich bis zu 4.001.395.200 Bytes bei Verwendung aller Stufen im Lauf der Zeit.
Einzelne Abbrüche stoppen das Staging; nach Prozessabbruch können temporäre Dateien verbleiben.
Die Verteilung aller Gewichte in einem Paket ist ein Laboraufbau, kein Store-Konzept.
Lokale Aufgabe → Katalog/Tools → nur bei freiem Prompt Geräteprofil → Modell. Keine
Auswertung privater Nutzereingaben für die [Academy](../../docs/academy/verantwortung.md).

## Offline-Vorbereitung

1. [Manifest](../model-candidates.json) fixiert Revisionen, Bytegrößen und Prüfsummen.
   Modellgewichte und Quellarchiv getrennt vom Git-Repository halten.
   Vom Projektstamm aus mit Node.js prüfen:
   `node scripts/check_godai_model_candidates.mjs "/Pfad/zum/Modellordner"`.
   Die Option `--manifest-only` prüft nur Zuordnung und Metadaten.
2. Exaktes [llama.cpp-Quellarchiv](https://github.com/ggml-org/llama.cpp/tree/6f307ed553de21f8b0164268d3d32fafea76cef9)
   lokal als `GODAI_ARCHIVE` an CMake übergeben, SHA-256 siehe [CMakeLists.txt](CMakeLists.txt).
   Nur lokale Dateien, kein FetchContent und kein Server. Die Profil-Tabelle erzeugt
   `scripts/godai_native_profiles.mjs` im Buildverzeichnis. Neuaufbau mit isoliertem
   Buildordner je Architektur. CMake ab 3.22 und Node.js erforderlich.
3. Android: NDK-Toolchain ab API 26, arm64-v8a und x86_64 getrennt bauen.
   `godai_native`, Java-/Kotlin-Brücke, vorhandenes GodaiProfile und
   [JNI-Regeln](android/consumer-rules.pro) gemeinsam integrieren.
   Nur geprüfte Einzeldateien in `noBackupFilesDir/godai-gguf` zulassen.
4. Apple: statische Bibliothek samt transitiven llama-/ggml-Bibliotheken für Gerät
   und Simulator getrennt linken. C-Modul über `include/module.modulemap`.
   [Swift-Brücke](apple/GodaiGGUF.swift) nur auf einem Worker mit privatem
   App-Verzeichnis ohne Backup aufrufen. Kein freier Dateipfad aus Nutzereingaben.
5. Die beiden Hosts müssen Vorschauen auf dem UI-Thread nur für die aktuelle Sitzung
   übernehmen. Abbruch beim Verlassen, Kontowechsel oder Sperren. Bei Fehlern Entwurf
   erhalten, keine Teilantwort als fertig darstellen. Kein automatischer zweiter Versuch.

## Abnahme vor Aktivierung

Stand 30.12.2026: [Messungen und Grenzen](../../docs/academy/godai-optimierung-2026-12-30.md).
Nur Modellgewichte und der konstante Systempräfix bleiben bei Erfolg bis zu 45 Sekunden
nach einer Antwort zur Wiederverwendung vorgesehen. Bei jeder Anfrage erneut vollständiger
Dateiabgleich. Kein Sampler oder Gesprächskontext im Modellcache. Die Hosts dürfen
für die nächste Frage bis zu acht flüchtige Runden mitgeben, die neu tokenisiert
werden. [Grenzen und Prüfung](../../docs/academy/godai-dialog-2026-12-30.md).
Java- und JNI-Brücke zusammen neu bauen: `answerDialogue` erwartet paarweise
UTF-8-Felder von der ältesten zur jüngsten Runde, die C-Schnittstelle `godai_dialogue`
leiht sich die Felder nur synchron aus. Keine Mischung aus alten und neuen Brücken.

- Lizenz- und Redistributionsprüfung für jeden Export, Tokenizer und die Laufzeit,
  mit vollständigen Lizenztexten und Hinweisen. Kein Verteilen allein aufgrund der Hashprüfung.
- Pro Gerät gezielt ausliefern; die drei Dateien zusammen wiegen mehr als 4 GB.
  Wechsel des Gerätezustands und fehlendes Profil kontrolliert abfangen.
- Vollständige Verlinkung, ABI, R8, 16-KiB-Seiten, erste Offline-Antwort,
  Speicher- und Temperaturlimits, fehlerhafte Dateien, Groß-/Kleinschreibung,
  Unicode-Streaming, Abbruch und Sitzungswechsel separat abnehmen.
- Der Kern prüft einen bereits geöffneten Dateideskriptor und lädt per mmap.
  Dateien während der Nutzung niemals überschreiben. Ein neues Paket nur geprüft
  und atomar ersetzen. Keine Garantie für sicheres Überschreiben des Arbeitsspeichers.
  Modellinitialisierung, Prüfsummenzeit und tatsächliche Antwortlatenz messen.
