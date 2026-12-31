# Godai · lokale Leistungsmessung vom 30.12.2026

**Versuchsfrage:** Wie lange dauert es bei einer einzelnen fest vorgegebenen deutschsprachigen Frage, bis die native Modellbrücke den ersten nicht leeren Text und das Endergebnis liefert?

Arbeitsbaum auf main über 8a320e73, nicht identisch mit diesem Commit. Kein Store-Build.
[Modellrevisionen und Hashes](../../godai/model-candidates.json) · [Laboraufbau](../../godai/native/README.md)
· [Swift-Messprogramm](../../scripts/godai-bench/GodaiBench.swift) · [Android-Messprogramm](../../scripts/godai-bench/GodaiBench.java)

## Vollständiger SKYDOWN-Build

30.12.2026 · Xcode Release, generic/platform=iOS, arm64, Deployment Target 18.5, SDK 27.3,
unsigniert, Exit 0. Konfiguration aus [GodaiNative.xcconfig](../../godai/native/apple/GodaiNative.xcconfig).
Lokaler Paketcache, automatische Paketauflösung und Aktualisierung abgeschaltet.
Keine Installation, keine Modell-API und kein Upload. Erster Versuch mit falscher
Xcode-Option, zweiter mit inkompatibler verschachtelter Sandbox, danach erfolgreicher Build.

- Info.plist gültig, **1.1.0 (10062)** laut Projektvorgabe; nicht mit dem
  [historischen Archiv 1.1.1 (10063)](../release/store-build-admission.md) verwechseln.
  Keine Rückschlüsse auf den aktuellen Store- oder Freigabestatus.
- App ca. 3,9 GiB auf dem Datenträger, kein Downloadmaß. Alle drei GGUF-Dateien inklusive
  Header und SHA-256 im Produkt geprüft. Beide Symbole `_godai_answer` und `_godai_filename`
  im Programm nachgewiesen. SHA-256 nur der ausführbaren Mach-O-Datei:
  `6454ad672002be644d43ca62aa0957f4fd821039010994e76a63e59de19f2d67`.
- Kein signiertes Archiv. Die folgenden Laufzeiten stammen aus den separaten
  Simulator-/Emulatorprogrammen mit der jeweiligen nativen Brücke, nicht aus dieser .app.

## Verfahren

Testfrage: „Nenne nur die Hauptstadt von Frankreich. Antworte mit einem Wort.“
Pro Profil ein eigener Prozess mit drei seriellen Aufrufen. Die Modellwahl ist bewusst fest
vorgegeben, nicht über die automatische Geräteauswahl. Der Timer umfasst Öffnen, SHA-256,
Initialisierung, Promptverarbeitung und Generierung; kein App-Start, keine Ersteinrichtung,
kein Rendering. Erste Ausgabe bedeutet erster nicht leerer Text im Callback, nicht erster
sichtbarer Frame. Kein künstliches Leeren des OS-Caches. Weitere Durchläufe öffnen die
Modelldatei erneut. Speicherwerte sind bisherige **Prozesshöchststände** einschließlich
eingeblendeter Dateiseiten und nicht der zusätzliche RAM-Verbrauch einzelner Antworten.

Host: Mac, 8 CPU-Kerne, 16 GiB RAM. Paralleler Xcode-Release-Build und andere Programme.
Zeitweise mehr als 14 GB Swap belegt. Keine kontrollierte Vergleichsumgebung.
Kein Nutzerdialog, kein externes Sprachmodell, keine Appinstallation.

## iOS 27.0 · Simulator iPhone 18 Pro, ARM64

Profil | erster Text in ms (1 / 2 / 3) | vollständig in ms | höchster RSS in KiB | Einwortvorgabe
--- | --- | --- | ---: | ---
Chi | 28506 / 4994 / 3056 | 31391 / 5512 / 3396 | 879440 | 0/3
Ka | 28258 / 23749 / 18450 | 29527 / 24245 / 20035 | 1835584 | 3/3
Kū | 44646 / 33297 / 27000 | 46068 / 34606 / 28999 | 3214096 | 3/3

Chi gab in einer zusätzlichen Kontrollserie mit Diagnoseausgabe dreimal „Frankreich: Paris“
zurück. Inhalt richtig, Format falsch. Die ursprüngliche Serie speicherte nur das Prüfergebnis.
Kontrollserie nicht mit der ersten zusammengefasst. Ein zu früher Startversuch vor Abschluss
der CLI-Kompilierung startete keinen Modellprozess und zählt nicht als Anfrage.


## Android · Skydown_Check API 37.2 ARM64, 4096 MiB, 2 virtuelle CPU-Kerne

Die AVD-Vorgabe von 2048 MiB unterschreitet die Schwelle für die automatische Freigabe.
Die temporäre Sitzung lief mit 4096 MiB. Selbst damit läge die automatische Wahl bei
höchstens Chi. Ka und Kū sind hier erzwungene Belastungsproben. Das erste Chi-Experiment
überlappte mit dem Android-Start. Kein Play-Paket oder Test der Fragmentextraktion.

Profil | erster Text in ms (1 / 2 / 3) | vollständig in ms | höchster RSS in KiB | Einwortvorgabe
--- | --- | --- | ---: | ---
Chi | 63585 / 46246 / 14010 | 109240 / 57538 / 15182 | 644784 | 0/3
Ka | 17266 / 27503 / 23764 | 21930 / 38424 / 31112 | 1307280 | 3/3
Kū | 85143 / 37292 / 15006 | 108805 / 42107 / 19826 | 2709552 | 3/3

Auch Android-Chi lieferte dreimal „Frankreich: Paris“. **18/18** Hauptmessungen
mit nicht leerer Ausgabe, **12/18** exakt im geforderten Format (abschließende
Satzzeichen toleriert). Keine Aussage zur allgemeinen Modellqualität. Android
startete in einer temporären, nicht gespeicherten Sitzung. Beide Simulatoren beendet.

## Ableitung

Selbst der schnellste erste Text ließ über drei Sekunden auf sich warten.
Keine Freigabe auf Basis dieser Latenzen. Der wichtigste nächste Versuch trennt
Prüfsumme, Modellaufbau, Prefill und Ausgabe unter stabilen Bedingungen.
Erst danach entscheiden, ob ein kurzlebiger lokaler Gewichts-Cache sinnvoll ist.
Prüfung der Gewichte, Sitzungsisolation und Abbruch nicht für Durchsatz opfern.
Die Ausgaben enthalten keine Nutzerinhalte; die Modellnamen sind Produktbezeichnungen,
keine Behauptung eigenen Basistrainings.

## Reproduktion (nur lokale Laborprogramme)

- [Xcode und NDK vorbereiten](../../godai/native/README.md); ios-Simulatorziel mit
  `prepare_godai_native.mjs iphonesimulator` getrennt vom Gerätearchiv bauen.
- `xcrun --sdk iphonesimulator swiftc -O -parse-as-library -target arm64-apple-ios18.5-simulator -D GODAI_GGUF -I godai/native/include 'Skydown App/Services/AI/GodaiDeviceModel.swift' godai/native/apple/GodaiGGUF.swift scripts/godai-bench/GodaiBench.swift "$OUT/iphonesimulator/libgodai_native.a" -lc++ -o "$OUT/GodaiBench"`
- Mit gebootetem Simulator je Stufe 0, 1, 2: `xcrun simctl spawn "$SIM" "$OUT/GodaiBench" "$OUT/iphonesimulator/GodaiModels" "$TIER"`.
- Android: JDK 21, javac --release 11, Klassenpfad android-37.0/android.jar;
  GodaiBench.java und GodaiGGUF.java gemeinsam übersetzen. Mit d8 36.0.0
  (--min-api 26) als DEX-JAR verpacken. Auf schreibgeschütztem Test-AVD
  (keine Sitzungsübernahme, keine Snapshots) temporäres Verzeichnis unter
  /data/local/tmp, DEX-JAR nur lesbar, ARM64-libgodai_native.so und entsprechende
  GGUF-Datei bereitstellen. Aufruf innerhalb der Emulator-Shell:
  `LD_LIBRARY_PATH="$DIR" CLASSPATH="$DIR/benchInspect.jar" app_process /system/bin godai.local.GodaiBench "$DIR" "$TIER"`.
  Die Anwendung selbst wird nicht installiert. Nach Test Emulator ohne Speichern beenden.
- Beide Messprogramme geben ausschließlich zur fest eingebauten Aufgabe Diagnosen aus.
  Nie produktive Eingaben zur Diagnose einsetzen. Die drei Messungen reichen nicht für
  belastbare Perzentile. Vor einem Release je Geräteklasse separat mit stabiler Last,
  gemessener Temperatur und mindestens 20 Wiederholungen prüfen.
