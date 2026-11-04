# YouTube schließen und wieder öffnen — 04.11.2026

Späterer lokaler [Lifecycle-Folgepass](skydown-youtube-media-lifecycle-2026-11-04.md)
ergänzt Medienbesitz-/Pause-Barrieren, Fremdclip-Rückkehr, Duplicate Ready und alte
native Navigationsantworten. Die dortigen aktuellen Wrapperhashes/Nachweise ersetzen
für diese Dateien den unten dokumentierten ursprünglichen Buildstand.

Lokales Folgepaket zur [Song-/Videoübergabe](skydown-song-video-handoff-2026-11-04.md).
Arbeitsstand auf Yotta/main. Kein Commit/Push, keine Installation, Store-/Cloud-/
Rulesänderung oder kostenpflichtige Aktivierung. Keine gesamte App als 1:1 abgenommen.

## Für Nutzer

YouTube-Player merken innerhalb der laufenden App die zuletzt bestätigte Stelle.
Beim erneuten Öffnen desselben YouTube-Videos wird diese Stelle vorgemerkt, nicht
automatisch abgespielt. Die Wiedergabe startet weiter über die normalen YouTube-
Bedienelemente. Das gilt für die gemeinsamen Player-Sheets und erkannte YouTube-
Einbettungen in Musik, Artist, Video und Home; andere Anbieter bleiben unverändert.

Positionen gehören zur eindeutigen YouTube-Video-ID, nicht zu einem Songtitel,
Künstlernamen oder Trackingparameter im Link. Andere Videos bekommen niemals deren
Zeit. Bereits gesehene andere Videos dürfen ihren jeweils eigenen gespeicherten
Stand verwenden. Ein tatsächlich fertig abgespieltes Video startet beim nächsten
ausdrücklichen Play bei 0; bloßes Laden, Fehler oder Startup-Pause löschen nichts.

Der Speicher ist absichtlich begrenzt: höchstens zwölf Videoeinträge im RAM.
Abmelden, Kontowechsel/neue Login-Sitzung oder App-Prozessende verwerfen die Daten.
Keine dauerhafte Watch-History, kein Abgleich zwischen Geräten. Ein voller Speicher
verdrängt den am längsten nicht geöffneten/bestätigt aktualisierten Eintrag.

Während wirklicher Wiedergabe wird ungefähr einmal pro Sekunde die offizielle
Playerzeit gelesen. Schließen, Neuladen und externe Aktionen versuchen zusätzlich
eine letzte Positionsaufnahme mit 300-ms-Abbruchgrenze. Bei Swipe-Dismiss, Teardown,
Browserprozessverlust oder ausbleibender Antwort bleibt die letzte bestätigte Probe;
eine framegenaue letzte Millisekunde oder garantierte maximale Probenalterung wird
nicht behauptet. Ein Timeout wird niemals als Zeit 0 gespeichert.

YouTube-Endcards, verwandte Clips und echte Playerlinks bleiben bedienbar. Spielt
innerhalb des IFrames ein anderer Clip, überschreiben dessen Zeit und Ende nicht
den ursprünglichen App-Eintrag. Externe HTTPS-Links öffnen nach Nutzerinteraktion
außerhalb der privilegierten Webansicht. Hintergrund-/Rückkehr löst keinen Play-Auftrag
aus. Wenn eine sichere Bridge/Origin nicht verfügbar ist, weist die App auf fehlende
Positionsspeicherung hin, statt Wiederaufnahme zu behaupten.

## Für Entwickler

- SDK-freie YouTubePlaybackCheckpoint-Policies halten LRU12, letzte Lease pro ID,
  begrenzte Sequenz, zuletzt bestätigte Position und tatsächliche Playing-Evidenz.
  Native UUIDs identifizieren jedes neue Dokument. Altes Close/Dispose kann keine
  neuere Lease schließen. Der letzte Token ist kein dauerhaftes Replayjournal.
- YouTubePlaybackSession ist app-/loginlokal: Swift bindet den atomaren UID-/Login-
  Epoch-Publisher synchron; Android prüft die kanonische Generation vor jedem Zugriff.
  A→B→A, Logout, Publisherersatz und duplizierte Identität sind gesondert geprüft.
- Sekunden/Dauer müssen endlich und zwischen 0 und 86.400 liegen; Sequenzen ganzzahlig
  zwischen 1 und INT32_MAX. Ready/Error schreiben keine Position. Paused/Ended vor
  tatsächlichem Playing werden ignoriert, verbrauchen aber ihre gültige Sequenz.
  Error hält den Stand und beendet die Lease-Aufzeichnung bis zum neuen Öffnen.
- Das kleine gemeinsame HTML/JS-Dokument nutzt die offizielle IFrame API:
  cueVideoById mit startSeconds, getCurrentTime und getVideoUrl. Keine Restore-
  Verwendung von playVideo, loadVideoById oder seekTo. Native Assetkopien werden
  gegen dieselbe getestete kanonische Datei bytegenau geprüft.
- Ein Timer nur bei tatsächlichem Playing; Pause, Ende, Fehler, Hidden und Dispose
  beenden ihn. Sichtbarkeit wird nativ und im Wrapper berücksichtigt; erneutes
  Erscheinen erlaubt die Bedienung, ruft aber keine Wiedergabe auf.
- Payloads bleiben unter 2 KiB. Der Decoder verlangt den aktuellen Token/Video-ID,
  Version, Zahlentypen und strikte optionale Booleans/Request-IDs. Das optionale
  tracked=false bewahrt fremde YouTube-Clips vor falscher Zuordnung; ihre Zeiten
  gehen nicht an den konfigurierten Checkpoint. Native Beobachtungssequenzen gelten
  auch für diese Ereignisse, damit alte Frames nicht nachträglich schreiben.
- WK akzeptiert nur tatsächlichen Mainframe, identische WKWebView, erwartete HTTPS-
  Origin/default443 und aktuellen Token. Eval-Rückgaben sind erst nach dieser echten
  Frame-Handshakeprüfung vertrauenswürdig. Opaque Origin wird nicht anhand eines
  bloßen JS-location.origin-Werts freigeschaltet. Weak Handler und Cleanup vermeiden
  einen Retaincycle.
- Android verwendet WebViewCompat.addWebMessageListener nur für die exakte lokale
  HTTPS-App-Origin plus Mainframe-/View-/Leaseprüfung, niemals einen unbeschränkten
  addJavascriptInterface-Kompatibilitätsweg. Fehlendes Feature fällt ausdrücklich
  ohne Positionsspeicherung auf den vorhandenen unprivilegierten Player zurück.
- Remote Seiten erhalten die neue Bridge nicht. Nur erkannte YouTube-Quellen gehen
  in den dedizierten Host, andere generische Embeds bleiben unprivilegiert.
  HTML-JSON wird escaped und die CSP-Nonce getrennt auf sichere Zeichen begrenzt.
  Native Links/Popups verlassen den Host nur nach Nutzeraktion, HTTPS-/Credential-/
  Portprüfung und Capture; kein fremder Zielinhalt wird im privilegierten Host geladen.
- Close wartet begrenzt auf die passende Request-ID; doppelte Post-/Evalantworten
  dürfen den Abschluss bestätigen, aber nicht erneut schreiben. Swift bindet den
  Abschluss an die ursprünglich erfasste Lease und sperrt Reload während Closing.
  Späte Konto-/Reload-/Ladeantworten können weder neuere Zustände sperren noch löschen.
- Rendererfehler/Unsupported-Origin sind sichtbare Zustände. Keine automatische
  Neuladekaskade oder Wiederholung; explizites Neuladen bleibt der Erholungsweg.

Die Store-/Decoder-/Quellchecks sind keine Serverautorisierung und kein Nachweis
tatsächlicher WK-/WebView-/YouTube-Ereigniszustellung. Bestehende Katalog-/Source-
Validierung bleibt zuständig dafür, welchen App-Inhalt der Nutzer öffnen darf.

## Für Owner / Kosten / Einführung

Keine Firebase-Positionswrites, neuen Functions, Datenbanken, Poller, Pushs oder
KI-/YouTube-Data-API-Aufrufe. Kein API-Key und kein Abo für diese Schnittstelle.
Positionsdaten bleiben lokal im RAM. Die bestehenden Anbieteranfragen/Thumbnails/
Streams und mobilen Datenmengen sind trotzdem nicht null. Es gibt keinen neuen
garantierten Firebase-Gesamtdeckel. YouTube-Steuerung/Branding/Werbung wird nicht
extrahiert oder durch eigene Streamdateien ersetzt.

Android ergänzt nur die exakt gepinnte offizielle AndroidX-WebKit-Bibliothek 1.18.0.
Sie wurde für den Build von Google Maven bezogen und im vorhandenen SSD-Cache abgelegt;
keine App wurde dabei installiert und kein kostenpflichtiger Dienst aktiviert.
Andere Paketpins wurden hierfür nicht bewusst aktualisiert. Neue native Auslieferung
später separat erforderlich; hier keine Storeaktion.

## Recherche / Primärquellen

- [YouTube IFrame Player API](https://developers.google.com/youtube/iframe_api_reference):
  Cueing mit Startsekunde, Zeit-/Videoabfrage und Playerzustände.
- [YouTube Playerparameter](https://developers.google.com/youtube/player_parameters):
  autoplay, origin und Mindestgröße der unveränderten Playersteuerung.
- [YouTube Client-Identifikation](https://developers.google.com/youtube/terms/required-minimum-functionality):
  App-Referer bei lokalem HTML über native baseURL.
- [YouTube Developer Policies](https://developers.google.com/youtube/terms/developer-policies):
  Playerfunktionen/Links nicht unbemerkt deaktivieren. Keine Rechts-/Compliancefreigabe.
- [Android sichere WebView-Bridges](https://developer.android.com/privacy-and-security/risks/insecure-webview-native-bridges)
  und [WebKit 1.18.0](https://developer.android.com/jetpack/androidx/releases/webkit#1.18.0).
- [Apple Frame-Origin](https://developer.apple.com/documentation/webkit/wkframeinfo/securityorigin):
  echte Frameinformationen statt selbst behaupteter JS-Herkunft.

## Lokale Nachweise

Basis: /Volumes/SkyOS-Workspace/IDE/CI-2026-11-04/youtube-resume/.

- swift-memory/results.log: tatsächliche Swift-Checkpoint-/Accountsession-/Decoder-
  Implementierung, acht gemeinsame Szenarien / 110 Übergänge und 231 Assertions.
- js-vm.log: 183 Assertions gegen das tatsächliche gemeinsame JS, jeweils für die
  WK- und Android-Bridgeform. Cue ohne Play, aktive Timer, unbekannte Zeit, Ende→Close,
  echte Fehler, fremde Clips, Sichtbarkeit, Dispose und verspätetes API-Ready.
  Nur simuliertes YT/DOM/native Postfach und manuell gesteuerte Uhr, kein Browser.
- document-navigation/results.log: 44 Assertions mit tatsächlicher Dokumentformatierung
  und Navigationspolicy; nur Bundle-Ressourcenport ersetzt. HTTPS-/Origin-/Credential-
  Grenzen, zulässiger Ad-Link, Nonce-Injectionabweisung, Config-Escaping, 7-Sekunden-
  Stand, Flat-Bundlefallback, fehlende Ressourcen und drei identische Assetkopien.
- android-build-tests-final.log: Debug-/Release-Kotlin, Debug-Assetmerge und
  86/86 gezielte JVMtests in 19 Klassen ohne Fehler/Skips. Enthalten: gemeinsame
  YouTube-Fixture, tatsächliche Accountsession, strikter Decoder, externer Linkpfad,
  tatsächliche Observation-/Sessiongrenze für untracked Clips und vorherige native
  Positions-/Artist-/Suchregressionen. Finale Prüfung offline, Testtask ausgeführt;
  keine neuen Kotlin-Compilerwarnungen im finalen Log.
- ios-build-final.log: vollständiger unsigned Debugbuild für generisches iOS-Gerät
  erfolgreich. Neue Actor-Isolation-Warnungen des Browser-Openers korrigiert;
  bekannter nicht blockierender AppIntents-Metadatenhinweis bleibt sichtbar.
- source-final.log: alle 65 lokalen Quellguards plus Apple-Ressourcensyntax grün.
  Bestehende Guards folgen der ausgelagerten Ladezustandskomponente und den drei
  account-/reloadgebundenen Load-/Error-/Close-Antworten statt entfernten Prüfungen.
  JSON-Fixture als relativer Gradle-Testinput registriert; git diff --check sauber.
- Native Artefakte: HTML/JS im gebauten iOS-Appbundle und Android-Debug-Assetmerge
  bytegenau identisch mit den getesteten kanonischen Dateien.
  JS SHA-256: 403415d953d55d50209cb71a1cdedf99fa3cd340ab2865ade064ca9fb3479db1;
  HTML SHA-256: 47a9ec9a969487101ded49f004a97801401b80963159922ae9d98310c9296558.

Alle genannten finalen Läufe mit Exit 0. Erster Offline-Android-Lauf am fehlenden
WebKit-Artefakt gescheitert; gezielter kostenloser Google-Maven-Bezug, danach grün
und abschließend erneut offline. Kein vollständiger Detekt-/Remote-CI-Erfolg behauptet.

Keine echten Videos, Modelle, Käufe, Nachrichten, Konten oder Cloudoperationen.
Nicht bewiesen: reale SDK-Origin/Referer/CSP, Provider-/Ads-/Regions-/Altersverfügbarkeit,
YouTube-Keyframe-/Seekgenauigkeit, Hardware-Back/Swipe, Audiofocus, Screenreader und
Frametimes. Das braucht spätere native Geräteabnahme; keine Installation in diesem
Paket. Vollständiger Detekt und Remote-CI wurden nicht als erfolgreich erklärt.

Wiederholung unter scripts/tests/: run-youtube-playback-resume-local.sh und
run-youtube-document-navigation-local.sh mit eigenem absolutem SSD-Ausgabepfad;
youtube-resume-wrapper.mjs für den lokalen JS-VM-Lauf. Gemeinsame Fixture:
scripts/tests/fixtures/youtube-playback-resume.json.
