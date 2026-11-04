# Songs ↔ Videos: Auswahl und eigene Position — 04.11.2026

Folgestand: [YouTube-Wiederaufnahme](skydown-youtube-resume-2026-11-04.md) ergänzt
inzwischen die hier noch ausgesparte Provider-Zeitabfrage. Native Geräte-/SDK-
Abnahme und Positionen anderer externer Apps bleiben separat.

Lokales Folgepaket zu den [Künstler-/Video-Rückwegen](skydown-media-return-paths-2026-11-04.md).
Arbeitsstand auf Yotta/main. Keine Installation, kein Commit/Push, keine Cloud-,
Rules-, Store- oder Liveänderung. Keine vollständige App-Paritätsfreigabe.

## Für Nutzer

Beim Wechsel vom Song zum Video bleiben der gewählte Song und seine gesicherte
Previewposition erhalten. Rückkehr startet ihn nicht automatisch; Fortsetzen braucht
einen eigenen Tipp. Ein verlorener oder fehlgeschlagener Player wird erst dann für
dieselbe Quelle am erhaltenen Stand neu aufgebaut. Ein Fehler wird durch Öffnen
eines Videos nicht zu „pausiert“ umgedeutet. Wiederholte Pause darf den Stand nicht
mit einem flüchtigen Playerwert von 0 ersetzen.

Native Videos im Videokatalog behalten ihren eigenen aktuellen Stand zwischen
Inline-, Reel- und Originalansicht. Ein anderes gewähltes Werk, eine geänderte
Quelle, bestätigte Entfernung oder Kontowechsel darf keine fremde Zeit übernehmen.
Keine unbegrenzte „A → B → A“-Sehhistorie. Ein vollständig beendetes Video bietet
beim nächsten ausdrücklichen Play einen Neustart, beginnt aber nicht selbstständig.

Audio und Video haben unabhängige Positionen. Sekunde 15 eines Songs wird nicht auf
Sekunde 15 einer anders geschnittenen Videoversion übertragen. Suche, Artist und
Filter werden nicht durch den Medienwechsel zurückgesetzt. Veraltete Song-/Clip-
aktionen werden vor Pause/Öffnen gegen die aktuelle Quelle geprüft. Reine Titel-
oder Metadatenänderungen müssen dasselbe Werk nicht zu einer neuen Quelle machen.

Unterbrechung und entfernte Audioausgabe pausieren die hier bearbeiteten nativen
Player. Fokus-/Vordergrundrückkehr ist kein neuer Play-Auftrag.

### YouTube und externe Player

Ein nur überdeckter, weiterhin montierter Webplayer wird pausiert und für diesen
Rückweg nicht absichtlich neu geladen. Nach vollständigem Schließen, Webprozess-
verlust, Neuladen oder Wechsel in YouTube/Spotify liefert der bisherige Embed aber
keinen belastbaren Positionscheckpoint. Dieses Paket erfindet keine Sekunden und
integriert keine neue iframe-Positionsschnittstelle. Exakte Wiederherstellung
solcher Providerpositionen bleibt ein gesonderter Schritt.

## Für Entwickler

- Previewcontroller/-Session behalten den pausierten bzw. fehlgeschlagenen Stand
  unabhängig vom flüchtigen Playerwert. Pflichtport retains prüft vor Resume das
  tatsächlich gehaltene passende Item; kein permissiver Standardwert. Verlorene
  Transporte werden erst bei ausdrücklichem Play am gespeicherten Stand rekonstruiert.
- Native Adapter prüfen nur lokale Item-/URL-Identität und Nutzbarkeit, nicht einen
  neuen Serverrequest pro Play. Provider-/Audioquellenwechsel beginnt bei 0.
  Metadaten desselben Werks werden aktualisiert, nicht als alte DTOs beibehalten.
- Effektiver Previewkontext bleibt appActive UND (mediaRoot ODER artistPermit).
  Nachlaufendes Root-Hide darf eine gültige Künstleransicht nicht unnötig pausieren.
  Letzte Freigabe schließen oder Kontowechsel entzieht die Erlaubnis.
- Swift VideoPlaybackManager liegt unter Services/Music statt im großen Videoscreen.
  Videokatalog, Reel und kataloggebundene Originalansicht borgen denselben aktuellen
  Transport. Eigenständige Home-Originalansichten behalten ihren separaten Scope;
  kein appweiter Ein-Player-Umbau wird behauptet.
- SDK-freie NativeVideoPlaybackPolicy trennt Quelle, gesicherten Stand, ausstehenden
  Seek-Zielwert, Abschluss, Fehler und Versuchticket. Abgebrochener Restore und neuer
  manueller Seek entwerten alte Antworten. Nur aktuelles Ticket UND Item dürfen
  spielen oder den Stand verändern. Passive Rückkehr lädt einen Fehler nicht neu.
  Alte Cover-Schließungen pausieren keinen jüngeren Versuch.
- Android NativeVideoPlaybackCheckpoint hält genau einen Werk-/URL-/Account-Epoch-
  Schlüssel. Jede Aktivierung bekommt ein neues Token; altes Dispose überschreibt
  keinen neuen Besitzer. NativeVideoPlaybackSession liest über einen injizierten
  readonly Positionport. Capture vor Pause/Release; Root beansprucht während des
  Covers nicht konkurrierend denselben Checkpoint. Ladeunsicherheit ist keine
  bestätigte Entfernung. Wechsel zu einer tatsächlichen Webquelle ist kein
  versteckter Aufbewahrungsweg für das zuvor gewählte native Video.
- Fokus-/Audioereignisse bleiben in den berührten Adaptern/Scopes. Androids gemeinsamem
  Playerfactory wurde kein neuer globaler Default gegeben; Silent-Player unverändert.
  Der echte testbare Listener führt Capture/Pause aus, niemals Fokus-Auto-Resume.
- Related-Aktionen prüfen aktuellen Quellsong, Provider-/Audioidentität, frischen
  Titel und tatsächliche Clip-ID/URL. Belegte Entfernung/Quellenänderung schließt
  alte Sheets. Ladefehler wählen keinen Ersatzsong. Auch eingefrorene Reel-/Inline-
  Aktionen werden vor Wiedergabe gegen die aktuelle Quelle geprüft. Ein bestätigter
  Entfernungszustand wird nicht durch einen unsicheren Cache-Reappearance-Tap aufgehoben.

Flüchtige lokale Zustände, keine Cloudfelder, dauerhaften Bookmarks oder Server-
autorisierung. Unerfasst verlorener Fortschritt wird nicht erfunden; letzter
gesicherter Stand ist die Rückfallbasis. Native Seek-Genauigkeit ist nicht bewiesen.

## Für Owner / Kosten / Einführung

Keine neuen Funktionen, Rules, Hintergrunddienste, Poller, Pushs, KI-Aufrufe oder
bezahlten Integrationen. Begrenzte RAM-Positionen werden bei Kontowechsel/Reset
verworfen; keine Positionswrites in Firebase. Bestehende Katalog-, Bild-, Song-/
Videoanbieter- und Wiedergabezugriffe bleiben. Neustart nach Transportverlust kann
erneut laden: kein Nullkostenversprechen oder garantierter Firebase-/Providerdeckel.

Native Auslieferung später separat. Vorherige Rename-History benötigt weiterhin
ihren passenden Rulesrollout; hier keine Cloudmigration oder Aktivierung.

## Lokale Nachweise

Basis: /Volumes/SkyOS-Workspace/IDE/CI-2026-11-04/song-video-handoff/.

- preview-fixture/results.log: tatsächliche Swift-Session/Controller/Gate mit
  Speichertransport, neun gemeinsame Szenarien, 94 Übergänge, 312 Assertions.
  Android führt dieselbe JSON-Fixture gegen seine tatsächliche Session aus.
  Gleiche Quelle, verlorenes Item, wiederholte Pause, Fehler vor Video/Background,
  expliziter Retry, Quellen-/Providerwechsel, Metadaten, alte Antworten, Freigaben,
  A→B→A. Kein separat nachgebauter Parallelalgorithmus.
- native-video-transport/results.log: tatsächlicher Swift-Manager, Policy und echter
  Medienkoordinator, acht Szenarien / 35 Assertions. Modul-lokale Speicher-Player-/
  Item-/Asset-/Zeit-/KVO-/Audioereignistypen ersetzen native Konstruktionen.
  Fehlgeschlagene/alte Seek-, Fehler-, End- und Schließen-Antworten, manueller Seek
  gegen Restore, positiver aktueller Abschluss und Audioereignisse geprüft.
  Adapter-Kontrollfluss, keine tatsächliche SDK-Ereigniszustellung.
- native-policy.log: tatsächliche Swift-Nativepolicy, SongVideoHandoff und vorhandenes
  Song-/Video-Matching: acht Zustandsgruppen / 44 Assertions. Keine echten Player.
- return-regression.log und preview-regression/results.log: vorherige Übergabe-,
  Auswahl- und Previewcontrollerfälle; tatsächliche Swift-Previewsession mit vier
  Speicherszenarien / 23 Assertions erneut grün.
- android-build-tests-final.log: Debug-/Release-Kotlin und 74/74 gezielte JVMtests
  in 14 Klassen, keine Fehler oder Skips. Enthalten: dieselbe 94-Übergang-Fixture,
  tatsächliche Preview-/Präsentationsbesitzer, sieben Native-Sessionfälle mit
  Speicherport, drei Fälle des echten Unterbrechungslisteners und sechs Song-/Clip-
  Übergabefälle. Vorherige Artist-ID-/Alias-/Auswahlregressionen ebenfalls enthalten.
  Der letzte Testtask wurde ausgeführt, nicht nur aus einem alten Status übernommen.
- ios-build-final.log: vollständiger unsigned Debugbuild für generisches iOS-Gerät
  erfolgreich. Bestehender AppIntents-Metadatenhinweis bleibt nicht blockierend.
- source-final.log: alle 64 lokalen Quellguards plus Apple-Ressourcensyntax grün.
  Neuer fokussierter Guard begrenzt IO-freie Policies und die Adapter-/Viewgrenzen.
  Bestehende Guards an stärkere ID-UND-URL-Prüfungen angepasst, nicht entfernt.
  Alle drei gemeinsamen JSON-Fixtures sind nun explizite relative Gradle-Testinputs.
  git diff --check ohne Befund. Textguards sind keine Laufzeitbeweise.

Keine echten Streams, Konten, Nachrichten, Käufe, Modellaufrufe oder Firebase-
operationen in diesen Tests. Keine neuen Emulatorfälle nötig: keine Backend-/Rules-
änderung. SDK-KVO/Audiofocus, Decoder/Seek-Toleranzen, Webplayer, native Gesten/Scroll/
IME/Accessibility, Frametimes und Mehrgerätebetrieb separat abzunehmen. Vollständiger
Detekt, Remote-CI und ganze App-Parität wurden nicht als erfolgreich erklärt.

Wiederholung: run-song-video-preview-local.sh, run-native-video-policy-local.sh
und run-native-video-transport-local.sh unter scripts/tests/, jeweils mit eigenem
absoluten SSD-Ausgabeverzeichnis. Gemeinsame Daten:
scripts/tests/fixtures/song-video-preview-handoff.json.
