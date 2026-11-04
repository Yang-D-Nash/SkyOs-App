# Skydown Home: interaktiver Rive-Pilot

Stand 04.11.2026, lokal auf Yotta/`main`. Folgt auf
[den Technikvergleich](skydown-motion-engine-evaluation-2026-11-04.md).
Ursprüngliche Pilotphase ohne Abo, Rive-Login/Upload, Geräteinstallation, Commit/Push
oder Store-/Server-/Rulesänderung.

**Nachtrag auf ausdrücklichen Gerätewunsch, 04.11.2026:** Der aktuelle iOS-Debugstand
1.0.7 (10059) ist inzwischen vollständig signiert gebaut und auf Yangs iPhone
installiert; strikte Signaturprüfung und alle 60 Quellguards bestanden. Der zuvor
beobachtete iOS-Compileblocker und die fehlende awaited Rename-UI sind korrigiert.
Cloudtitel bleiben funktional teilweise WIP, Android dort weiterhin unvollständig.
Keine App gestartet, kein Datenreset, Push, Server-/Store-Update oder Abo.
[Nachweis und verbleibende Grenzen](../yang-iphone-installation-2026-10-16.md).
Die ursprünglichen Build-/Nichtinstallationsangaben unten dokumentieren den
Pilotzeitpunkt vor diesem gesonderten Installationsauftrag.

## Für Nutzer: das sichtbare Verhalten

Home behält sein echtes Foto, das transparente Skydown-Logo, Typografie und vorhandene
Navigation. Dazwischen liegt eine eigenständige Lichtschicht: silbrig-kühler Horizont,
wärmere Lichtquelle und tiefer liegende Reflexion. Sie erscheint hinter dem unveränderten
Leseschutz, nicht als zusätzliche Karte oder wartendes Intro.

| Echtes Signal | Darstellung |
| --- | --- |
| Native Home-Posterfläche drücken | Licht öffnet sich, wird kräftiger und hebt sich leicht; 180 ms Zustandsübergang |
| Loslassen/Touch abbrechen | Rückkehr zur Ruhepose in 240 ms; keine dauerhafte Auswahl oder zusätzliche Navigation |
| Helle/dunkle App-Palette | Andere Balance zwischen warmem Licht und kühler Tiefe |
| Hintergrund, offscreen, reduzierte Bewegung oder Energiesparen | Rive pausiert/verschwindet; Foto und native Lichtdarstellung bleiben |
| Fehlendes/beschädigtes Asset oder Rendererfehler | Native Darstellung bleibt bedienbar, ohne Ladeblocker oder Wiederholungsschleife |

Keine zusätzlichen Gesten, interaktiven Rive-Hitflächen, neuen Buttons oder fingierten
Erfolgs-, Präsenz-, Zahlungs- oder Fortschrittsanzeigen. „Auswahl“ ist kein neuer Modus:
aktuell wird nur der tatsächlich vorhandene native Press-Zustand angebunden.

## Für Entwickler: Architektur und Grenzen

- Eigenes editierbares `tools/motion/rive-home/scene.rml`, lokale CLI-Konfiguration und
  Source-/Assetmanifest. Identische **1.519 Bytes** pro Plattform, sechs Vektorformen,
  drei Bool-Eigenschaften: `pressed`, `lightTheme`, `active`.
- Ein Artboard `SkydownLightWorld`, eine State Machine `LightWorld`, View Model
  `LightWorldState` / Instanz `Default`. Sechs endliche Halteposen in drei Ebenen;
  nur die Übergänge bewegen sich. Keine Scripts, Medien, Schriften, URLs oder Pointerlistener.
- Neue native Rive-APIs mit exakt gepinnten Versionen: Apple **6.29.0**, Android **11.16.0**.
  Data Binding statt der veralteten Legacy-StateMachine-Input-API.
- iOS: SDK-freie Policy, fokussierter `HomeRiveLightWorldStore` und SwiftUI-Leaf. Typisierte
  Propertyprüfung vor Anzeige, Generation-/Cancellation-Gates nach jedem asynchronen Schritt,
  Delta-Updates statt neuer Player pro Änderung. Abgebrochene Lifecycle-Tasks dürfen keine
  neue Vorbereitung überschreiben. Native `.paused`, 30-FPS-Cap und explizite Clipgrenzen.
- Android: reiner Gate-/Inputvertrag, faul initialisierter Runtimeadapter außerhalb der UI,
  eigener Debughost und fokussierter Runtimeinhalt. Erste Worker-Montage erst bei tatsächlicher
  Sichtbarkeit/Freigabe; spätes JNI-Ergebnis erzeugt keinen ersten unsichtbaren Player.
  Danach bleibt derselbe Player bei Pausen erhalten. `playing`, Worker-`autoPoll`, Layer-
  Sichtbarkeit und reduzierte Bewegung werden zusammen gegatet.
- Native Hit-Tests/Fokus/Screenreader bleiben zuständig. Rive-Pointer-Passthrough,
  Semantik/Fokus aus, iOS-Hit-Testing aus. Licht bleibt vor dem Foto und unter dem Textscrim;
  beide Flächen ausdrücklich begrenzt. Keine Geometrie-/Callbackänderung an den Home-Aktionen.
- Die bestehende kleine Horizon-Lottie läuft nicht zusätzlich über dem aktiven Pilot.
  Im normalen Releasepfad bleibt die bisherige native/Lottie-Home-Darstellung vorhanden.

### Debug ist nicht Veröffentlichung

Pilot nur in Debug aktiv. Android nutzt `debugImplementation` und eine Release-No-op:
Rive ist aus `releaseRuntimeClasspath` und den gemergten Release-Nativbibliotheken ausgeschlossen.
Die kleine Rohressource liegt aktuell im gemeinsamen Ressourcenbaum.

Auf iOS ist der Pilot per DEBUG deaktiviert, **das Paket bleibt aber im Targetgraph**.
Ein vollständiger Ausschluss des SDK aus einer künftigen Release-IPA oder eine konkrete
Downloadgrößenänderung wurde nicht bewiesen. Keine Aussage „Release kostet null Bytes“.

Die neuen SDKs nutzen eigene Settling-Optimierungen. Eine Renderobergrenze und ruhende
Halteposen sind **kein** Nachweis für null DisplayLink-/Worker-Ticks, gemessene FPS oder
Batterieverbrauch. Keine zusätzlichen Timer, Pollingjobs oder Settle-Observer ergänzt.

## Für Owner: kostenloser Pilot und Betrieb

Der offizielle Rive-CLI-Befehl `--once` erzeugt lokal eine unsigned Entwicklungsdatei und
benötigt keinen Login. Verwendet wurde eine geprüfte portable CLI 1.8.0 auf der SSD, ohne
globalen Installer oder Änderung des Shellprofils; Analytics in dieser isolierten Konfiguration aus.
Kein `--publish`, `rive push`, Rive-Hosting, Editorabo oder neues Konto verwendet.
[Offizielle CLI-Anleitung](https://github.com/rive-app/rive-docs/blob/main/cli/getting-started.mdx),
[Befehlsvertrag](https://github.com/rive-app/rive-docs/blob/main/cli/reference/commands.mdx).

Native Runtime und gebündelte Originalgrafik benötigen keine zusätzlichen Firebase-/KI-
Aufrufe. Bestehende Foto-/Home-Datenquellen bleiben unverändert; die Grafik lädt keine
Medien oder Fonts nach. Tool-/SDKdownloads und lokale Buildcaches beanspruchen SSD-Speicher.
1.519 Bytes bezeichnen nur die Grafik, **nicht** die Größe der nativen Runtime.

Editor-/Publikationsbedingungen und kostenloser Export mit Rive-Vorspann sind davon getrennt.
Dieser Schritt entscheidet keine künftige öffentliche Rive-/Storeveröffentlichung und schafft
keinen Gesamtkostendeckel für Firebase. Runtime-Lizenztexte werden auf beiden Seiten mitgeliefert.
[Rive-Preis-/Exportbedingungen](https://rive.app/docs/account-admin/pricing).

## Tatsächliche Nachweise

- Rive CLI 1.8.0: Source build und Inspect ohne Fehler/Warnungen; acht tatsächliche
  Daten-/Bildzustände unterscheiden sich, Press-/Theme-Rückkehr kehren bytegleich zum
  gerenderten Ausgangsbild zurück. Keine native Geräteaufnahme.
- Reales **Apple-Rive-SDK 6.29.0 unter macOS** lädt unsere Originaldatei, findet Artboard,
  ViewModel/Defaultinstanz und State Machine und verarbeitet acht typisierte Bindungszustände.
  Keine nachgebaute Rive-API und kein bloßer Platzhalter. Das ist dennoch kein iOS-Renderingtest.
- Die drei neuen iOS-Produktionsdateien gegen das echte SDK typgeprüft: Simulator und Gerät,
  jeweils Debug und Release. Der einzige Shim stellt den bereits vorhandenen nativen Home-
  EnvironmentKey bereit, keine Rive-Typen. Keine gesamte App gelinkt oder installiert.
- Ein anschließender unsigned Gesamt-iOS-Buildversuch kopierte die neue `.riv` bytegleich
  und den MIT-Hinweis in das lokale Buildprodukt, scheiterte dann im Cloudtitel-WIP:
  `AIChatViewModel.swift:305`, fehlender Typ `AnyCancellable`. Das ist kein gültiges fertiges
  App-Artefakt. Zusätzlich bekannte alte Rename-UI-Aufrufe bleiben weiterhin anzupassen.
- Swift-Produktionspolicy: **64** Flagkombinationen plus Input-/Lifecyclefolgen bestanden.
- Android: **4/4** gezielte JVM-Tests ohne Fehler/Skips, einschließlich **32** Gatekombinationen,
  drei initialen Boolproperties und Delta-/Pausenfolgen. Debug-/Release-Kotlin sowie Debug-
  Ressourcen-/Asset-Merge erfolgreich. Nativbibliotheken separat erfolgreich gemergt;
  Rive in Debug für vier ABIs vorhanden, in Release nicht vorhanden.
- Pilot-/Home-/Cinema-/Lottie-/Komponentengrenzen erfolgreich. Gesamter Quellrunner enthält
  nun **60** Prüfungen; ein bestehender Conversation-Navigation-Guard bleibt wegen des
  eingefrorenen Cloudtitel-WIP rot. Nicht als grüne Gesamtstrecke ausgegeben.
- `detektAll` bleibt an `FirestoreAiConversationTitleWriter.rename` im begonnenen
  Cloudtitel-WIP (`ThrowsCount`) blockiert. Bestehender Release-Hinweis in
  `SettingsAccountSaveGate` zur zukünftigen Kotlin-Copy-Sichtbarkeit bleibt ebenfalls offen.
  Diese fachfremden Stellen wurden im Rive-Pilot weder unterdrückt noch umgebaut.
- Unabhängiger Quellreview ohne weiteren bestätigten P1/P2. Zwei vermutete SDK-Risiken
  anhand gepinnter Quellen widerlegt; späte Android-Erstmontage zusätzlich abgesichert.

Belege: `/Volumes/SkyOS-Workspace/IDE/CI-2026-11-04/rive-home/`, insbesondere
`artwork-tests.log`, `artwork/report.json`, `apple-asset/compile.log`,
`apple-asset/runtime.log`, `ios-policy.log`, `ios-typecheck.log`,
`android-pilot-build-tests-final.log`, `android-native-packaging.log`,
`android-release-classpath.log`, `source-all-final.log`, `ios-whole-app-attempt.log`
und `build-repro.log` (wiederholbarer Offline-Build mit identischen Assethashes).

## Weiter offen

Tatsächliche Touch-/Scroll-/VoiceOver-/TalkBack-/Querformat-/Appresume-/GPU-Loss-Abnahme
auf iOS und Android; vollständiges Linking/fertige Appverpackung, Größe, Framepacing, Speicher/Energie
und native visuelle Gleichheit. Keine Vergleichsbenchmarks gegen denselben nativen/Lottie-
Aufbau und keine gemessene „massive“ Wert-/Performanceverbesserung behauptet.

Der [Cloudtitel-Umbau](skydown-ai-title-cloud-wip-2026-11-04.md) bleibt unverändert
unfertig; insbesondere sind die alten iOS-Rename-UI-Aufrufe noch nicht an die neue API
angepasst. Die gesamte App ist damit weiterhin nicht als neuer Releasebuild freigegeben.
