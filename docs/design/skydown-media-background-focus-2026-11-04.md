# Medien: Vordergrund und Audio-Unterbrechungen — 04.11.2026

Später am 04.11.2026 auf gesonderten Nutzerwunsch gerätebezogen signiert gebaut und
auf Nash installiert; [Installationsbeleg](../yang-iphone-installation-2026-10-16.md).
Kein Appstart oder funktionale Geräteabnahme, kein Commit/Push oder Cloudrollout.
Die folgenden Angaben „keine Installation“ beschreiben den ursprünglichen lokalen Pass.

Lokale Fortsetzung der [nativen Medienübernahme](skydown-native-media-takeover-2026-11-04.md).
Yotta/main, Basiscommit 4e619d36 plus vorhandener uncommitteter Arbeitsstand.
Keine Installation, Commit/Push, Live-/Rules-/Storeänderung oder echte Wiedergabe.

## Nutzervertrag

Musik und hörbare App-Videos verlieren bei Inaktivität oder einer tatsächlichen
Audio-Unterbrechung ihre Wiedergabeabsicht. Die aktuelle bestätigbare Stelle bleibt
im vorhandenen RAM-/Playerkontext erhalten. Rückkehr, Fokusgewinn und das bloße
Wiedererscheinen einer Ansicht sind keine neuen Play-Aufträge. Ausstehende alte
Seek-/Lade-/Fokusantworten dürfen eine neue Auswahl nicht verändern oder erneut starten.

Weiterhören erfolgt über ausdrückliches Play. Ein bewusst neu geöffnetes Reel/
Original und ein bewusster Clipwechsel behalten ihren bisherigen ersten Start.
Das Intro ist einmalig pro ausdrücklichem Intro-/Replay-Vorgang; nach Unterbrechung
bleiben Schließen/Überspringen verfügbar, statt ungefragt erneut zu beginnen.

Keine neue dauerhafte Wiedergabehistorie, keine geräteübergreifende Position und
keine Zusage nach Prozessende. Die bekannten Unterschiede bleiben: Musik hält
ihre Session; Katalog-Inline/Reel/Original teilen einen einzelnen nativen Checkpoint;
Home/Agent halten das konkrete native Item während ihrer lokalen Lebensdauer.
Ein anderes Werk, eine andere URL oder Kontositzung übernimmt nicht blind alte Zeit.

## Erfasste native Wege

| Bereich | Android | iOS |
| --- | --- | --- |
| Musikvorschau | unmittelbarer Vordergrundobserver, quell-/versuchsgebundener Transportlistener | gemeinsamer Vordergrundgrant, nativer Audioadapter und Controller |
| Katalog-Inline, Reels, Original | account-/quellgebundene Ownership/Interruption, ON_PAUSE | gemeinsamer nativer Owner, AVKit-Aktivitätsmonitor und Audio-Unterbrechungen |
| Home-Inline/-Vollbild | Inline nutzt die gleichen Fokusbausteine; Original nutzt bestehende Dialogroute | Home-Wrapper und Vollbild nutzen den gemeinsamen nativen Owner |
| Expliziter Künstlerfilm | nur hörbarer, bewusst gestarteter Hero nimmt am Arbiter teil | expliziter Hero verwendet den gemeinsamen nativen Owner |
| Agent-Audio/-Video | extrahierter Player mit Fokus-/Lifecycle-/Kontofences | extrahierte Views und dauerhaft kontogebundene Medien-Session |
| Intro | einmalige Absicht, RESUMED, Pause/Fokusverlust entwaffnet | lokaler Bundleplayer mit einmaligem Ownership-/Audio-Vertrag |

Stumme Artist-Ambientvideos bleiben dekorative, getrennte Pfade. Generische externe
Browser-/Spotifyinhalte sind nicht automatisch native Player dieses Vertrags.
Der dedizierte Android-YouTube-Host nutzt ergänzend RESUMED und unmittelbare
Pausebenachrichtigung; sein alter Capture-Abschluss darf eine inzwischen sichtbare,
neuere Wiedergabe nicht durch ein nachträgliches WebView.onPause überfahren.

## Technischer Vertrag

### Vordergrund

iOS verknüpft Szenenaktivität, gelatchte native App-Aktivität und einen aktuellen
Application-State-Veto. `MediaForegroundLifecycle` verarbeitet echte native
willResignActive/didEnterBackground-Signale auf der Hauptqueue; eine validierte
didBecomeActive-Meldung erlaubt nur wieder, spielt aber nicht. Der Foundation-Kern
ist mit injizierten Notifications/State-Reader prüfbar, die UIKit-Namen wohnen in
einem kleinen separaten Adapter. AppServices/App-Root verdrahten nur.

`SkydownMediaPlaybackCoordinator.setForeground(false)` entzieht den Grant vor dem
Pause-Aufruf. Inaktive Aktivierungen werden selbst pausiert. Doppelte Signale und
derselbe aktive Handle sind idempotent. Reentranter neuer Besitz beendet eine alte
Pause-Schleife; ein altes Start-/Seek-Kommando prüft nach Aktivierung erneut Ticket,
Item, Generation und Vordergrund, bevor es native IO oder UI-Zustand veröffentlicht.

Android verwendet RESUMED statt der bisherigen STARTED/ON_STOP-Grenze.
`MediaForegroundObserver` sowie der scoped native Ownership-Lifecycle liefern
ON_PAUSE direkt, bevor eine UI-StateFlow-Auswertung schnelle Pause→Resume-Übergänge
zusammenfassen könnte. Scope-Roots sichern/pausieren ergänzend auf ON_PAUSE.
Wiederkehr ändert Zulässigkeit, nicht die Wiedergabeabsicht.

### Fokus, native Bedienelemente und Position

- Der tatsächliche Android-Musiklistener prüft aktuelle Quelle/Versuch, tatsächliches
  Playing/Buffering, Suppression und die genaue Fehlerinstanz. Er meldet Pause zuerst
  für die Session-Positionssicherung und pausiert selbst, wenn der Consumer nichts
  tut. Nach dem Consumer wird erneut geprüft, damit ein neuer synchron gestarteter
  Versuch nicht vom alten Callback pausiert wird.
- Native Android-Fokuslistener besitzen geschlossene, quell-/konto-/ownergebundene
  Zellen. Capture vor Pause, Kontextprüfung erneut nach Capture, keine Rückkehr-
  Wiedergabe und keine Getterzugriffe nach Entsorgung.
- iOS-Audio pausiert vor der Unterbrechungsmeldung auch ohne Controller-Consumer.
  Ein fokussierter `NativeAudioInterruptionObservation` behandelt Began und Verlust
  des bisherigen Ausgabegeräts; End/ShouldResume erzeugt keinen eigenen Play-Auftrag.
- `VideoPlaybackActivityMonitor` erkennt direkte AVKit-Steuerung am tatsächlich
  gehaltenen Item. Diese bisher umgehende Steuerung geht jetzt durch denselben
  Vordergrund-/Ticket-/Restore-Pfad. Ein unterbrochener Zielwert7 wird nicht durch
  direktes Play am nativen Item0 verloren. Watch-Generation und Item begrenzen alte KVOs.
- Home-Inline auf iOS dupliziert den Transport nicht mehr und setzt bei Unterbrechung
  nicht auf 0. Die UI zeigt dazu Pause statt Stop. Home auf Android setzt dasselbe
  gesunde Item ausdrücklich fort, statt bei jedem Tap ein neues Item bei0 zu laden.
- Agentmedien werden nicht automatisch abgespielt. Kontowechsel entfernt den alten
  privaten Itemkontext; der bisherige Owner bindet sich nicht neu an einen anderen
  Account. Eine URL-Änderung ist eine neue Quelle, keine Fortsetzung alter Zeit.
- Initiales onAppear-Play ist in iOS-Reel/Original/Home-Vollbild einmalig begrenzt.
  Android-Intro und Initial-Requests in Reel/Original besitzen Saveable-Sperren;
  vollständiges natives SavedState-/Prozessrestore wurde damit nicht abgenommen.

Globaler Android-Playerfactory-/OS-Audiofocusvertrag bleibt erhalten; keine zweite
AudioManager-Fokusanforderung und kein Hintergrunddienst. Neue Komponenten sind
fokussierte native Adapter/Policies, kein neues Medien-/Navigationsframework.
Der iOS-Videomanager bleibt unter dem bestehenden 250-Zeilenbudget.

## Recherchegrundlage

- [Android Lifecycle](https://developer.android.com/guide/components/activities/activity-lifecycle):
  Sichtbarkeit und aktiver Vordergrund sind verschiedene Zustände.
- [Media3-Playerereignisse](https://developer.android.com/media/media3/exoplayer/listening-to-player-events):
  Wiedergabeabsicht, tatsächliches Playing und Buffering getrennt behandeln.
- [Android Audiofocus](https://developer.android.com/media/optimize/audio-focus):
  die bestehende ExoPlayer-Fokusverwaltung bleibt der OS-Vertrag.
- [Apple Audio-Unterbrechungen](https://developer.apple.com/documentation/avfaudio/handling-audio-interruptions)
  und [native Inaktivitätsmeldung](https://developer.apple.com/documentation/uikit/uiapplication/willresignactivenotification):
  native Unterbrechungen von expliziten neuen Wiedergabeentscheidungen trennen.

## Owner / Kosten

Keine Firebase-Positionsreads/-writes, zusätzlichen Cloudlistener, Poller, Functions,
Pushs, Modellaufrufe, Pakete, Abos oder bezahlten Aktivierungen. Keine echten Konten,
Käufe, Nachrichten, Medienstreams, Telefonanrufe oder Audiofocusanforderungen im Test.
Lokale Compiler-/Tests nutzen SSD-Caches und simulierte Ports. Die vorhandenen
Medienzugriffe und mobilen Daten bleiben kostenrelevant; kein globaler Eurodeckel.

## Lokale Nachweise

Basis: `/Volumes/SkyOS-Workspace/IDE/CI-2026-11-04/background-focus/`.

- `android-build-tests-final.log`: Debug-/Release-Kotlin und 111 JVMtests in 22 Klassen,
  ohne Fehler/Skips, tatsächlich ausgeführter Testtask, offline. Neue bzw. erweiterte
  Tests verwenden die tatsächlichen Foreground-/Musik-/Fokus-/Ownership-/One-shot-
  Listener und Sessionpolicies mit Speicherports, nicht ExoPlayer/Activity/Compose.
- `swift-lifecycle/results.log`: tatsächlicher Foundation-Lifecycle und Coordinator,
  36 Assertions, einschließlich reentranter neuer Ownership und alter Aktivsignale.
- `swift-video/results.log`: tatsächlicher nativer Manager/Monitor/Audiohelper mit
  Speicher-AV-Ports, 13 Szenarien/62 Assertions; direkte native Steuerung, Source-Seek,
  Unterbrechung, Zielwertrestore, Hintergrund und reentrante Admission.
- `swift-audio/results.log`: tatsächlicher Audioadapter/Controller mit Speicher-AV-
  Ports, sechs Szenarien/23 Assertions, einschließlich ignorierender Consumer.
- `swift-home/results.log`: tatsächlicher Home-Wrapper/native Owner, neun Assertions.
- `swift-agent/results.log`: tatsächliche Agent-Mediensession/native Owner,
  13 Assertions zu passivem Laden, Quellenersatz, Fokus und Account-A→B→A.
- `swift-intro/results.log`: tatsächlicher Intro-Owner/Coordinator/Audiohelper,
  17 Assertions zu einmaligem Start, begrenztem initialen Retry, Fokus und Replay.
- `swift-youtube-activity/results.log`135, `swift-youtube-native/results.log`30 und
  `js-vm.log`339 Assertions des vorherigen Providervertrags erneut erfolgreich.

- `ios-build-final.log`: vollständiger unsigned Debugbuild für generisches iOS
  erfolgreich, einschließlich aller neuen nativen Scopes und Komponenten. Nur der
  bekannte nicht blockierende AppIntents-Metadatenhinweis im finalen Buildlog.
- `source-final.log`: alle 65 lokalen Quellguards plus Apple-Ressourcensyntax grün;
  bestehende Quellprüfungen folgen den stärkeren Callback-/ON_PAUSE-/RESUMED-Verträgen
  und extrahierten Komponenten statt entfernter Root-Implementierungen. Keine
  bestehende Manager-/Komponentengrenze erhöht. `git diff --check` sauber.

Alle finalen Läufe Exit0. Logs/Runner sind lokal unter `scripts/tests/` wiederholbar.
Keine vollständige Detekt-/Remote-CI-/Store-/Gerätefreigabe aus lokalen Tests ableiten.

## Offene native Abnahme

Nicht bewiesen sind echte OS-/AVKit-/Media3-/WebView-Zustellung, Telefon/Siri/
Kopfhörer/Bluetooth, native Control-Center-/AVKit-Gestenherkunft, Hardware-Back,
PiP/Multiwindow, Seek-/Decoder-/Netzwerkgenauigkeit oder Frametimes. Es wird keine
eindeutige Unterscheidung jeder externen OS-Autoresumeaktion von einem nativen
User-Play behauptet. Die App erzeugt auf Fokus-/Vordergrundgewinn keinen eigenen
Play-Auftrag. Der globale iOS-Szenenvertrag ist nicht als Mehrfensteraggregation
abgenommen. Kein Prozess-/Mehrgeräte-Restore und keine ganze App als1:1/releasefertig.
