# Technischer Unterbau: Modernisierung mit Ziel 2027

Stand: 14. Oktober 2026. Lokale Quelltextarbeit, keine Veröffentlichung. Auf Nutzerwunsch in dieser Etappe keine Tests, Builds oder CI-Läufe.

## Kleine Änderungen dieser Etappe

- Firestore-Persistenz bleibt auf iOS und Android aktiv, nutzt aber statt unbegrenztem Cache einen Bereinigungs-Zielwert von 128 MiB. Dies ist kein harter Speicherdeckel, kein Gesamtbudget für Mediencaches und kein Löschen produktiver Daten. Alte, nicht mehr verwendete gecachte Dokumente können bereinigt werden und müssen für spätere Offline-Nutzung erneut geladen werden. Pending Writes/aktive Daten behandelt das SDK; Offline-Geräteprüfung steht aus. [Firebase Offline-Dokumentation](https://firebase.google.com/docs/firestore/manage-data/enable-offline).
- `functions/.nvmrc` legt die lokale Ziel-Majorversion 22 passend zu `functions/package.json` und vorhandener CI fest. Kein automatischer Wechsel des laufenden Terminals, keine Runtimeinstallation; zuvor verwendete Node-24-Emulatorläufe werden dadurch nicht nachträglich Node-22-verifiziert.
- Die bestehende CI-Pfaderkennung berücksichtigt jetzt auch iOS-Unit-Testdateien, Firestore-/Storage-Regeln, Indexkonfiguration und Emulator-Konfigurationen. Keine CI-Ausführung oder Veröffentlichung. Das fügt noch keine fehlenden nativen Unit-Testjobs hinzu.

## Gezielte Migrationen, nicht ungetestet umschalten

### Android / KMP

Repository: AGP 9.1.1, Gradle 9.3.1, Kotlin 2.3.20, Android API 36. `gradle.properties` deaktiviert noch Built-in Kotlin und neue DSL. `shared/build.gradle.kts` nutzt `com.android.library` mit `androidTarget`. Das ist ein konkreter Migrationspunkt trotz bereits relativ aktueller Versionen.

Reihenfolge: Shared-Modul auf das Android-KMP-Library-Plugin umstellen, dann Kotlin-/DSL-Brücken im App-Modul entfernen; jede Stufe später kompilieren und Plattformtests durchführen. Nicht jetzt die Opt-out-Flags entfernen. [Android Built-in Kotlin](https://developer.android.com/build/migrate-to-built-in-kotlin), [Android-KMP-Plugin](https://developer.android.com/kotlin/multiplatform/plugin), [AGP-Kompatibilität](https://developer.android.com/build/releases/agp-9-1-0-release-notes).

### Server-Runtime

Node 22 bleibt vorerst kompatible Zielversion. `functions/index.js` enthält neben v2-Callables einen v1-Auth-Trigger (`enforceRegistrationLockdown`). Google führt Node 22 mit Deprecation am 30. April 2027 und Decommission am 31. Oktober 2027; Node 24 ist dort für Run functions gelistet, nicht für First Generation. Deshalb zuerst die Auth-Trigger-/Codebase-Strategie klären, danach passende Runtimewechsel verifizieren. Der tatsächlich deployte Runtime-Stand wurde nicht aus der Cloud gelesen. [Offizieller Runtime-Zeitplan](https://docs.cloud.google.com/functions/docs/runtime-support).

### Native Firebase / Swift

Repository: iOS Firebase 12.12.0, Swift-5-Sprachmodus; Android Firebase BOM 34.11.0. Die vorbereiteten Streamingadapter kompilieren nach früheren Läufen, nutzen aber weiterhin nicht den aktiven Chat. Vor Aktivierung sind gepinnte Implementierung, aktuelle SDK-Mindestversionen und native Verbindung gemeinsam zu prüfen; Dokumentationsstände allein ersetzen keinen Kompatibilitätsnachweis. Swift-Concurrency-Diagnostik schrittweise aktivieren, nicht alle Targets ungeprüft auf Swift 6 setzen. [Firebase Callable-Dokumentation](https://firebase.google.com/docs/functions/callable), [Swift-Migration](https://developer.apple.com/documentation/swift/adoptingswift6).

## Produkt- und Architekturarbeit

- Sichtbare Designreferenz: gemeinsame Destination-Kacheln und medienorientierte Startseiten-Hierarchie auf beiden Plattformen. Große Schrift und reduzierte Bewegung berücksichtigen. Neue Etappe noch nicht visuell oder per Build geprüft.
- Große Functions-Datei in kohärente AI-/Commerce-/Security-Module aufteilen, jeweils ein Verhalten pro Schritt; keine vollständige ungetestete Neuschreibung.
- Aktiven KI-Chat erst nach Security-/Kostenbasisprüfung an den kontrollierten Serverpfad anbinden. Das 15-EUR-Limit schützt den derzeitigen direkten Chat weiterhin nicht.
- Reale Stripe-Testmodus-Bestellung, Wiederaufnahme/Idempotenz, Benachrichtigungen und direkte PODpartner-Anbindung bleiben eigene offene Arbeitspakete.

Kein Nachweis, dass die gesamte App bereits technisch oder visuell releasebereit ist. Ausstehend: Gerätetests, Offline-/Cache-Verhalten, vollständige Accessibility-/Sprach-/Light-Dark-Matrix und reproduzierbare Builds.
