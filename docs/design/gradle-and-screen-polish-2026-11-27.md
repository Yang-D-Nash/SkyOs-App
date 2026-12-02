# Gradle-Reparatur und nächste Screenpolitur · 27.11.2026

Lokaler Folgeauftrag: Android-Werkzeugbasis wiederherstellen und weitere native Screens
polieren. Keine Appinstallation, kein Push, kein Deployment, keine Storeänderung und keine
echten Nachrichten, Zahlungen oder Modellaufrufe. Originalartefakte von Build 10060 bleiben
außerhalb der Buildziele. Keine Versions- oder SDK-Anhebung.

## Ursache und reparierter Arbeitsweg

Der letzte Versuch verwendete den normalen Mac-Gradle-User-Home. Sein Cache zeigt zwar auf
Yotta, enthält die benötigten SkyOS-Abhängigkeiten aber nicht vollständig. Zusätzlich war sein
Configuration-Cache-Keystore nicht verwendbar. Ein vorhandenes Gradle-9.3.1-Programm allein
behebt fehlende Plugin-/Bibliotheksdateien nicht.

`scripts/gradle_local_ssd.sh` bietet jetzt einen expliziten SSD-Einstieg:

```bash
bash scripts/gradle_local_ssd.sh :androidApp:compileDebugKotlin \
  --no-daemon --max-workers=2 --console=plain
```

- Eigener Gradle-User-Home: `../BuildCache/SkyOSGradleHome` neben dem Repository auf dem
  gemounteten Workspace. Projektcache und temporäre Dateien ebenfalls dort, nicht im Mac-Cache.
- Der Launcher prüft den externen Pfad, den vorhandenen JDK und die bereits installierte API 37.
  Beide vorhandenen SDK-Verzeichnisformen `android-37` und `android-37.0` werden erkannt.
- Ohne vorgegebenen `JAVA_HOME` wird die vorhandene JetBrains-JDK-21-Installation über den
  bisherigen SSD-Link gesucht. Der projektseitige Vendor-/Versionsvertrag bleibt unverändert.
- Keine automatische JDK-Nachinstallation. Gradle-Cachepfade werden explizit gesetzt;
  Aufrufargumente dürfen die vorgesehene Cacheisolation nicht versehentlich überschreiben.
- Bestehende öffentliche Abhängigkeiten und Metadaten wurden bei nicht laufenden Gradle-Builds
  in den eigenen Cache geklont. Keine Übernahme fremder Sperrdateien, Daemonzustände oder
  Configuration-Cache-Schlüssel. Quellcache und alte Keystoredateien nicht gelöscht.
- Der neue Configuration Cache ist aktiviert und konnte gespeichert werden. Kein
  `--no-configuration-cache`, keine Warnmodus-Ausnahme und kein entfernter Foojay-/AGP-Pluginvertrag.
- Foojay 1.0.0 konnte aus der vorhandenen Kopie aufgelöst werden. Die fehlenden, bereits im
  Projekt festgelegten Android-Abhängigkeiten werden aus den konfigurierten öffentlichen
  Repositories ergänzt. Das ist ein lokaler Dependencydownload, kein Firebase-/Storewrite.

Die vorhandene Wrapperdistribution auf Yotta wird wiederverwendet. Globale IDE-Einstellungen,
andere Projektkonfigurationen, Cache-Schlüssel und SDK-Dateien werden nicht umgestellt.
Für diesen reparierten CLI-Arbeitsweg den neuen Launcher verwenden; ein direkter `./gradlew`
ohne denselben User-Home kann weiterhin den alten Standardcache verwenden. Keine Reparatur
sämtlicher anderer Projekte oder Android-Studio-Profile behauptet.

Grundlagen: Gradles [Cachekopierverfahren](https://docs.gradle.org/current/userguide/dependency_caching.html)
und [Configuration-Cache-Verschlüsselung](https://docs.gradle.org/current/userguide/configuration_cache_requirements.html).
Der aktive Cache eines anderen Builds wird nicht als gemeinsam beschreibbarer Cache verwendet.

## Native Politur in diesem Durchgang

| Fläche | Konkrete Änderung | Unverändert |
| --- | --- | --- |
| Chatübersicht | Kürzere Leer-/Such-/Fehlerhinweise; erklärt exakten Chatnamen und Annahme einer Anfrage | Nur geladene Chats durchsuchen; vorhandene Aktionssperren und Rückwege |
| Chatzeilen | Gestern, Entwurf, Blockierung, Anfrage und Aktivitätsansage in DE/EN | Tatsächlicher Zeitstempel und Kontakt-Handle; kein erfundener Online-/Lesestatus |
| Support | Klarere Kunden-/Teamüberschrift und nächste Schritte in DE/EN | Letzte 30 Anfragen, manuelle Aktualisierung, keine sofortige Livezusage |
| Studio | Kein großer reservierter Fotoraum ohne Bild; leere Tagline ausgeblendet | Vorhandene Bildquelle, Credits, Biografie und Kontakt-/Angebotswege |
| Studio Android | Vorhandener Cinema-Titelstil und auslaufende Lichtlinie wie auf iOS | Native Bedienung und vorhandene Lottie-/Lichtwelt, kein neuer Renderer |
| Gemeinsame Statuskarten | Dekorative Symbolgröße 42, Symbolinhalt 20 und Textabstände angeglichen | Interaktive Mindestflächen, Loading-Sperren, Ton-/Fehlersemantik |

24 Textressourcen sind zwischen iOS und Android für Deutsch und Englisch abgeglichen. Andere
Sprachen sind damit nicht vollständig übersetzt; dort bleiben die vorhandenen Fallbacks.
`check_chat_support_copy.mjs` prüft diese Zuordnung und den Bildraumvertrag nur statisch.
Keine neuen Bilddateien, zufälligen Ersatzporträts oder Änderungen laufender Kataloguploads.

## Prüfung und offene Abnahme

- Zwölf gezielte Quellguards erfolgreich: Chat-/Supportcopy, Gesprächsnavigation,
  Supporteditoren, verbundene Welten, Plattformdesign, Editorial, Cinema, Chatgrenzen,
  Komponentenbudgets, Aktionsinteraktionen, Feedback und Shopgrenzen.
- Anschließend vollständiger vorhandener Quellrunner erfolgreich: **102 eindeutige
  Quellprüfungen**, alle zehn Apple-Stringdateien und `PrivacyInfo.xcprivacy` syntaktisch gültig.
  Der neue Textabgleich ist im Runner registriert. Lokales Log:
  `/Volumes/SkyOS-Workspace/BuildCache/SkyOSGradleHome/static-quality-20261127.log`.
- 17 Layouttokens und 20 Hell-/Dunkel-Farbrollen abgeglichen. Das sind Quellwerte, kein
  Nachweis pixelidentischer Darstellung, gemessener Kontraste oder Geräteperformance.
- Syntax der sechs bearbeiteten Swiftdateien, DE/EN-Stringdateien, Android-XML und Bashlauncher
  geprüft. Ressourcenparser meldet keine doppelten Android-Ressourcennamen.
- Android `:androidApp:compileDebugKotlin` erfolgreich: erster vollständiger Lauf **5 min 25 s**,
  12 Tasks ausgeführt, Configuration Cache gespeichert. Anschließender echter Offline-Lauf
  **40 s**, drei Tasks ausgeführt/neun unverändert. Dritter identischer Offline-Lauf **13 s**,
  zwei Tasks ausgeführt/zehn unverändert, ausdrücklich `Configuration cache entry reused`.
  Keine Prüfungen, Pluginverträge oder Compilerfehler unterdrückt. Das ist Debug-Kompilierung,
  keine Installation, Release-Signierung oder Abnahme tatsächlicher Zahlungen.
- Die SDK-XML-v3/v4-Kompatibilitätswarnung ist weiterhin sichtbar. Kein pauschal
  warnungsfreier Toolchainstand und keine SDK-Neuinstallation behauptet.
- Keine funktionalen Testsuiten, Emulator-/Geräteläufe, echten Nachrichten, Modell- oder
  Zahlungsanbieteraufrufe. Öffentliche Buildabhängigkeiten wurden lokal heruntergeladen.
  iOS-Syntaxparsing ist kein vollständiger iOS-Appbuild. Native Sichtprüfung bleibt offen.

Originale erneut per SHA-256 unverändert bestätigt:

- IPA 10060: `73c5fee84da7a8c4006f97a64f90d23bbf2e4f226a53d72b200ec1890636afb9`
- AAB 10060: `9b238f34e5ecfffde438d26b90fa1274afc93a8f4a70025c491e21fec8a0cca5`

Git bleibt auf `main`, HEAD `78b2a292`, mit vorhandener umfangreicher lokaler Arbeit.
Kein Commit, Push, Actions-Lauf oder Cloudwrite in diesem Auftrag. Ein grüner lokaler Runner
ist kein neuer GitHub-CI-Nachweis und schließt die offenen Anbieter-/Releasegates nicht.

Weitere Screen- und Storearbeit bleibt in der
[Gesamtmatrix](app-polish-content-refresh-2026-11-27.md) getrennt von der
[Anbieter-/Zahlungsabnahme](../release/local-payment-flows-2026-11-22.md).
