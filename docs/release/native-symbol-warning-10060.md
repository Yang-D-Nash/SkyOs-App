# Native Debug-Symbole: Build 10060

Stand 05.11.2026. Ergebnis: Ursache untersucht, Zukunftskonfiguration ergänzt;
**bestehende Google-Play-Warnung nicht entfernt**. Kein Rollout/Review/Actions.

## Tatsächliche Ursache

Die hochgeladene AAB enthält acht native ELF-Dateien: je vier Architekturen für
`libandroidx.graphics.path.so` aus AndroidX graphics-path 1.0.1 und
`libdatastore_shared_counter.so` aus datastore-core-android 1.1.7.

Sämtliche vor dem Release-Stripping vorhandenen Merge-Dateien stimmen bytegenau mit
den entsprechenden Dateien der hochgeladenen AAB überein. `file` meldet stripped;
`llvm-objdump --section-headers` zeigt bei allen acht Dateien weder `.symtab` noch
`.debug_*`. `.dynsym` für Laufzeitverknüpfung ist kein Ersatz für entfernte Debugdaten.
Die vorhandenen Hersteller-AARs enthalten die kleinen vorgebauten SO-Dateien, keine
passenden separaten DBG-/SYM-Dateien. Es gibt keinen eigenen C/C++-Build und aktuell
kein lokales Android-NDK im SDKverzeichnis. Kein SDK dafür installiert.

Belege: `/Volumes/SkyOS-Workspace/IDE/Release-1.0.8-10060/native-symbol-audit/elf-audit.log`.
Google beschreibt ausdrücklich die fehlende Extraktionsmöglichkeit bei bereits entfernten
Herstellerdebugdaten: [Native symbols](https://developer.android.com/build/include-native-symbols).
Diese Daten können nicht durch Umbenennen oder Verpacken der gestrippten Dateien wiederhergestellt
werden. Kein leeres/falsches Symbolpaket erstellt oder hochgeladen, keine fremden Buildsymbole benutzt.

## Lokale Änderung für künftige Releases

`androidApp/build.gradle.kts`: release.ndk.debugSymbolLevel auf FULL gesetzt. Damit sollen
vorhandene Debugdaten künftig in der Buildpipeline erhalten/als Metadaten bereitgestellt werden.
Das restauriert keine entfernten Herstellerdaten und garantiert allein keine Symbolausgabe.
Gradle `:androidApp:tasks --all --offline --no-daemon` erfolgreich: DSL-Konfiguration und
Taskregistrierung geprüft, keine native Symbolextraktion oder vollständiger neuer Build behauptet.
Log im selben Belegverzeichnis: gradle-config.log. Keine Dependency-/NDKinstallation,
kein Ersatz-AAB unter bereits verbrauchtem Versionscode10060 gebaut oder hochgeladen.
Ein künftiger neuer Binaryupload benötigt einen neuen Versionscode; passende Symbole für
10060 müssten hingegen exakt dessen Hersteller-Builds entsprechen.

## Google Play erneut geprüft

Gespeicherter Alphaentwurf Release5 enthält weiterhin 10060 (1.0.8), minAPI26/targetSDK37.
„Weiter“ öffnet nur die Vorschau. Erneut **1 Warnung**, fehlende native Debug-Symbole,
keine angezeigte blockierende Fehlermeldung, keine verlorenen unterstützten Geräte.
Warnung erweitert und konkreten Text gelesen. Kein abschließendes Speichern/Einreichen/
Ausrollen; aktiver10058 und Tester unverändert. Die AAB behält Hash
`9b238f34e5ecfffde438d26b90fa1274afc93a8f4a70025c491e21fec8a0cca5`.

Die spätere Vorschau zeigt zwei Sprachen für Versionshinweise. Das korrigiert die frühere
Momentaufnahme mit nur einer Sprache unmittelbar nach Reload; kein behaupteter Verlust
englischer Notizen allein aus der anfänglichen Ladelage. Keine Sprachdaten neu verändert.

## Konsequenz für den Owner

10060 kann nicht seriös als warnungsfrei bezeichnet werden. Die Warnung betrifft reduzierte
Diagnosetiefe bei nativen Abstürzen, nicht einen in diesem Pass festgestellten Funktionsfehler.
Um sie fachlich zu beheben, braucht es passende ungestrippte Herstellerdateien/Symbole mit
identischen Build-IDs oder einen separat geplanten neuen Bibliotheks-/Appbuild. Kein riskanter
AndroidX-Austausch oder Bibliotheksentfernen lediglich zum Unterdrücken einer Warnung.
