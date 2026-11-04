# YouTube: sichere Medienübernahme und Rückkehr — 04.11.2026

Späterer lokaler [Native-Video-/Reel-Folgepass](skydown-native-media-takeover-2026-11-04.md)
bindet inzwischen auch die drei Android-Nativescopes an den Arbiter. Die unten
erwähnte ausgesparte Integration beschreibt den ursprünglichen Stand dieses Pakets,
nicht die danach ergänzte Implementierung. Echte OS-/Geräteabnahme bleibt offen.

Lokaler Folgepass zu [Schließen/Wiederöffnen](skydown-youtube-resume-2026-11-04.md).
Yotta/main, Basiscommit 4e619d36 plus bestehender uncommitteter Arbeitsstand.
Keine Installation, kein Commit/Push, keine Cloud-/Rules-/Storeänderung.

## Nutzerperspektive

- Nach einem verwandten YouTube-Clip bleibt die gemerkte Stelle des ursprünglichen
  Videos erhalten. Bloßes Zurückkehren/Cueing setzt sie nicht mehr auf 0; erst
  tatsächliche erneute Wiedergabe darf wieder Positionen dieses Videos schreiben.
- Ein doppeltes Ready-Ereignis spult laufende Wiedergabe nicht erneut zur alten
  Startstelle und pausiert sie nicht. Die YouTube-Steuerung bleibt unverändert.
- Pausieren/Medienwechsel darf nicht durch ein verspätetes Playing-Ereignis wieder
  zurückgenommen werden. Wiederkehr und erneute Sichtbarkeit starten nichts von selbst.
- Fehlt die bestätigte native Capture-Antwort nach 300 ms, bleibt der bekannte
  Zeitpunkt erhalten; der Player zeigt den vorhandenen Fehler-/Neuladen-Weg.
  Eine Positionsaufnahme vor bereitstehendem JS wird beim ersten sicheren Handshake
  erneut angefordert; vorher läuft keine falsche Bestätigungsfrist.
- Der bisherige Speichervertrag bleibt: höchstens zwölf Video-IDs im RAM, kein
  dauerhafter Verlauf, kein Restore nach Prozessende/Kontowechsel und keine Zusage
  framegenauer Schlusspositionen. Fortsetzen weiterhin durch ausdrückliches Play.

## Entwicklerperspektive

### Gemeinsames Zustandsverhalten

`YouTubePlaybackActivity` ist auf beiden Plattformen SDK-frei: Playing aktiviert
Medienbesitz nur an der Zustandskante, nicht bei jeder periodischen Zeitprobe.
Ready/Buffering-Rückmeldung entzieht bestehenden Besitz nicht. Paused/Ended/Error
geben ihn frei. Ein natives `beginPause(requestID)` entzieht den Besitz sofort;
nur die eigene korrelierte Ready-/Paused-/Ended-Antwort löst die Playing-Barriere.
Fremde IDs, Error, Playing und alte Captures lösen sie nicht. Sequenz-/Token-/
Konto-/Quellenprüfung bleibt Aufgabe des umgebenden existierenden Adapters.

Die native Capture-Antwort ist ausdrücklich **kein** Beweis, dass der Provider seine
Pause schon verarbeitet hat. Der gemeinsame JS-Wrapper hält zusätzlich ein eigenes
Pause-Intent bis zu einem tatsächlich beobachteten ruhenden Providerzustand.
Zwischenzeitliches Playing/Buffering und bereits eingereihte Timer können deshalb
keinen neuen Besitz beanspruchen. Pause-Anfragen sind gegen synchrone Provider-
Rückrufe reentranzgesichert; keine automatische Play-/Seek-/Load-Schleife.

Beim Beobachten einer fremden oder unbekannten Provider-ID verwirft der Wrapper nur
die lokale Playing-Evidenz des konfigurierten Clips, nicht dessen nativen Checkpoint.
Nach Rückkehr bleibt Ready zeitlos, bis dieser Clip wirklich erneut spielt.
Duplicate Ready initialisiert die gleiche Playerinstanz nicht nochmals.

### Native Adapter

- iOS verwendet weiterhin den vorhandenen `SkydownMediaPlaybackCoordinator` für
  Vorschau, native Videos und Webplayer. Der YouTube-Adapter aktiviert ihn nur an
  einer akzeptierten Playing-Kante. `YouTubeResumePauseDeadline` begrenzt die
  bestätigte Capture-Operation; aktuelle Lease, Konto und Request-ID begrenzen
  Timeout, Bestätigung und Abbruch.
- Der fokussierte `YouTubeResumeNavigationDelegate` besitzt Navigation/Origin/
  Generation. Alte/nil Navigationen und verzögerte Origin-Prüfungen nach Reload/
  Detach verändern keinen neuen Versuch. WK-Navigation, Providerlinks und Popups
  behalten ihre bisherigen Origin-/HTTPS-/Nutzeraktionsgrenzen.
- iOS-Ladeberichte sowie Inline-Fehler und Reload-Abschlüsse sind an Konto und
  Versuch gebunden. Der erste sichere Handshake überträgt zuvor gesetzte
  Unsichtbarkeit/Pause erneut. Fehlerzustände erholen sich nur über Neuladen.
- Android ergänzt einen kleinen main-thread-lokalen `MediaPlaybackArbitrator` für
  die dedizierten YouTube-Controller und den vorhandenen Musik-Previewadapter.
  Registrierung erst beim Attach bzw. Adapterbesitz, Cleanup beim Release/Close.
  Der Previewadapter meldet Paused an seine bestehende Session, damit deren eigener
  Checkpoint erhalten bleibt; er startet beim Fokusverlust keine neue Quelle.
- Die globale Android-Playerfactory und die nativen Video/Reel/Original-Scopes
  wurden **nicht** an diesen zusätzlichen Arbiter angeschlossen. Dort gelten
  weiterhin die vorhandenen Sichtbarkeits-/Media3-/OS-Fokuspfade. Vollständige
  Cross-Player-/Audiofocus-Parität ist damit nicht behauptet.

Der Coordinator bleibt unter seinem bestehenden 250-Zeilenlimit. Neue fokussierte
Activity-/Navigations-/Deadline-/Arbiter-Leaves haben eigene Quellbudgets; kein
größeres App-Root und keine neue Zustands-/Navigationsbibliothek.

## Ownerperspektive / Kosten

Keine Firebase-Reads/Writes für Positionen, keine neuen Listener, Poller, Functions,
Pushs, Modelle, Abos oder bezahlten Aktivierungen. Keine neue Abhängigkeit in diesem
Folgepass. Lokale JVM-/Swift-/JS-Prüfungen verwenden simulierte Daten, keine echten
Konten, Medienstreams, Käufe oder Nachrichten. Bestehende Medienzugriffe und mobile
Datenmengen bleiben kostenrelevant; kein neuer garantierter Firebase-Gesamtdeckel.

## Nachweise und verbleibende Grenzen

Prüfverzeichnis: `/Volumes/SkyOS-Workspace/IDE/CI-2026-11-04/youtube-interruptions/`.

- `swift-activity/results.log`: echte SDK-freie Activity plus bestehender Swift-
  Medienkoordinator, sechs gemeinsame Szenarien / 36 Übergänge, 135 Assertions.
- `js-vm.log`: 339 Assertions gegen den tatsächlichen gemeinsamen Wrapper, beide
  Bridgeformen; Fake-YT/DOM und manuelle Uhr, kein Browser/SDK/Netzwerk. Enthalten:
  Fremdclip über Callback/Timer/Capture, Rückkehr ohne Play, Duplicate Ready,
  verzögerte Pause, synchrone Reentranz und unbekannter Providerzustand.
- `swift-memory/results.log`: vorherige tatsächliche Checkpoint-/Accountsession-/
  Decoder-Regression, acht Szenarien / 110 Übergänge, 231 Assertions.
- `document-navigation/results.log`: tatsächliche Dokumentformatierung und
  HTTPS-/Nonce-/Navigationspolicy, 44 Assertions; nur Ressourcen-URL-Port ersetzt.

- `native-video-regression/results.log`: acht Szenarien/35 Assertions des echten
  Swift-Videomanagers und bisherigen Medienkoordinators mit Speicher-Playern.
- `native-navigation/results.log`: 30 Assertions gegen unveränderten Produktions-
  Coordinator, Navigationsdelegate, Accountsession, Decoder und Deadline. Nur WK-IO
  durch lokale Speicherschatten sowie Dokument-/Opener-/Lokalisierungsports ersetzt.
  Aktuelle/alte/nil/fremde Navigation, verzögerte Origin nach Reload/Detach, queued
  Reports bei Versuch/Konto/Destruction, tatsächliche 300-ms-Timeouts und Abbruch
  geprüft. Unbeantwortetes Capture zeigt Fehler, behält Position35 und nimmt keine
  späten Ready-/Playing-Mutationen mehr an. Kein echter WK-Prozess/Provider.
- `android-build-tests-final.log`: Debug-/Release-Kotlin und Debug-Assetmerge grün;
  70/70 JVMtests in 17 Klassen ohne Fehler/Skips. Vier neue Methoden prüfen die
  tatsächlichen Activity-/Arbiter-/Observation-/Session-Policies mit Speicherownern,
  nicht die WebView-/Media3-IO des Controllers oder Musikadapters. Finale Ausführung
  offline, Testtask tatsächlich ausgeführt. Ein beim ersten Build gefundener
  Konstruktor-/Trailing-Lambda-Konflikt wurde vor diesem erfolgreichen Lauf behoben.
- `ios-build.log`: vollständiger unsigned Debugbuild für generisches iOS erfolgreich.
  Nicht blockierender AppIntents-Metadatenhinweis bleibt. Android meldet weiterhin
  den bestehenden SettingsAccountSaveGate-copy-Sichtbarkeitshinweis; keine
  Warnungsfreiheit oder vollständiger Detekt-/Remote-CI-Lauf behauptet.
- `source.log`: alle 65 lokalen Quellguards und Apple-Ressourcensyntax grün. Neue
  gemeinsame Fixture als relativer Gradle-Testinput registriert. Diffprüfung sauber.
- JS im gebauten iOS-Appbundle und Android-Debug-Assetmerge bytegenau wie die drei
  Quellen: SHA-256 `595cb8d80fab8c5ef69ea4ad164808313fabbc8316e9f098accda19d1fc6c740`.
  Die HTML-Struktur blieb unverändert, kein unterschiedlicher Plattformwrapper.

Wiederholbare lokale Läufe unter `scripts/tests/`: die neuen
`run-youtube-playback-activity-local.sh` und `run-youtube-native-navigation-local.sh`
sowie die bestehenden Checkpoint-/Dokument-/JS-VM-/Native-Video-Runner; jeweils
einen eigenen absoluten SSD-Ausgabeordner verwenden. Beide Builds, alle genannten
finalen Läufe und Diffprüfung erfolgreich. Keine Installation oder Liveprüfung.

Nicht bewiesen sind reale WK-/WebView-Callbackzustellung, Provider-Origin/Referer/
CSP/Ads/Regionen, Audiofocus, Hardware-Back/Swipe, Accessibility, Frametimes oder
optische 1:1-Parität. Insbesondere begrenzt die 300-ms-Frist das native Warten,
nicht eine garantierte Provider-/OS-Pausenlatenz. Keine gesamte App-Abnahme und
kein Ersatz für spätere native Verifikation.
