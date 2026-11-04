# Videosuche → Künstler → Songs: erhaltene Rückwege — 04.11.2026

Lokales Folgepaket zur [Videosuche mit Aliasnamen](skydown-global-video-alias-search-2026-11-04.md).
Arbeitsstand auf Yotta/main; keine Installation, kein Commit/Push oder Liveänderung.
Dieses Paket ist keine vollständige App-Paritäts- oder Releasefreigabe.

Folgestand desselben Tages: [Song-/Video-Positionsübergabe](skydown-song-video-handoff-2026-11-04.md)
bearbeitet die unten dokumentierte native Playerentladung beim Medienwechsel mit
einem begrenzten Quellencheckpoint und gemeinsamem Katalog-Player. Die Grenzen
externer/zerstörter iframe-Player bleiben bestehen; dies ist kein gerätegeprüfter
vollständiger Provider- oder App-Paritätsnachweis.

## Für Nutzer

Eindeutig zugeordnete Künstlercredits eines ausgewählten Videos führen jetzt direkt
zur tatsächlichen Künstlerseite. Beide Plattformen zeigen dafür gleich aufgebaute,
vollbreite Linkzeilen mit aktuellem Namen und Öffnungspfeil. Bei gleichen Anzeigenamen
hilft der Originalcredit bei der Unterscheidung. Unbekannte oder mehrdeutige Credits
bleiben lesbarer Text; es wird keine ähnlich benannte Ersatzperson geöffnet.

Die Künstleransicht liegt über der unveränderten Videosuche. Ihre vorhandenen Songs
und zugehörigen Videos bleiben erreichbar. Beim Schließen eines zugehörigen Videos
kehrt man zur Künstleransicht zurück, danach zur ursprünglichen Videosuche. Suchtext,
Filter, Ergebnisfenster und ausgewähltes Ausgangsvideo werden durch diese Übergabe
nicht zurückgesetzt. Ein verschwundener Zielartist zeigt stattdessen einen klaren
Rückweg; Umbenennen leitet nicht zu einer anderen Seite um.

Öffnen und Rückkehr starten keine Wiedergabe. Der Ausgangsplayer wird pausiert,
nicht absichtlich neu geladen oder auf null gesetzt. Songs benötigen einen eigenen
Play-Tipp. Auch der Artist-Film dieser neuen Einstiegsart zeigt zuerst ein Poster
mit expliziter Play-Aktion und läuft anschließend einmal. Bereits bestehende andere
Einstiege behalten ihre bisherige Ambient-Film-Voreinstellung.

Die vorhandene Schutzabfrage für ungespeicherte Künstleränderungen bleibt zuständig;
die neue Oberfläche besitzt keinen zweiten ungeschützten Schließen-Schreibpfad.
Native Zurück-Gesten, Tastatur und Dialog-/Sheet-Verhalten sind separat abzunehmen.

## Für Entwickler

- Gepaarte SDK-freie `ArtistMediaHandoff`-Verträge trennen tatsächliche Seiten-ID,
  Quellenvideo, ausdrücklich gespeicherten Credit und einzelne Tap-ID. Öffnen
  validiert die eindeutige Zuordnung erneut; die aktive Ansicht folgt danach nur
  der tatsächlichen ID, nicht einer erneuten Namenssuche. Platzhalter sind kein Ziel.
- Der native Video-Besitzer prüft aktuelle Quelle, Auswahl, Bearbeitungs-/Präsentations-
  zustand und erfassten Kontokontext. Android entzieht den aktiven Wert bereits im
  Getter bei veränderter Accountgeneration. Veraltete Close-/Retry-Antworten dürfen
  keine neuere Präsentation verändern. Das ist UI-Zustand, keine Serverautorisierung.
- iOS hält zusätzlich eine begrenzte `ArtistMediaPresentationState`: während der
  asynchronen Sheet-Schließung ist kein neuer Einstieg erlaubt. Reset räumt den
  Slot sofort auf und hängt nicht davon ab, dass UIKit später einen Callback sendet.
  Tap-IDs bilden nur eine letzte-Versuch-Sperre, kein dauerhaftes Replayjournal.
- Der Quellbrowser bleibt montiert. iOS komponiert eine große Sheetansicht,
  Android einen Vollbilddialog. Es gibt keinen neuen globalen Tab-/Backstackersatz.
  Der bestehende Editor bleibt Eigentümer seiner Entwürfe und Verlassen-Abfrage.
- `ArtistVideoCatalogSnapshot` reicht den bereits geladenen öffentlichen,
  YouTube-abspielbaren Videostand wertbasiert weiter. iOS konstruiert im neuen
  Snapshotmodus keinen Standard-Firebasevideodienst; Android kehrt vor dem
  Standard-ViewModel-Aufruf zurück. Retry delegiert kontextgebunden an den bestehenden
  Quellenbesitzer. Es entsteht dadurch kein zweiter Video-Kataloglistener.
- `ArtistMediaPreviewGate` erlaubt Songs nur zusätzlich während der ausdrücklich
  geöffneten Künstleransicht. Die normale Root-Allowlist wird nicht auf alle Videos
  erweitert. Schließen/Kontowechsel nimmt die Erlaubnis zurück; Aktivierung und
  Foreground-Rückkehr rufen kein automatisches Play auf. Die Tests verwenden die
  tatsächlichen nativen `MusicPreviewSession`-Klassen mit Speichertransporten.
- Lokaler Katalogzustand hängt an stabiler Seitenidentität, nicht am umbenannten
  Label. Zwei Seiten mit gleichem Anzeigenamen und unterschiedlichen eindeutigen
  Originalcredits bleiben auch beim Song-/Videomatching getrennt.
- Quellenplayer und verdeckte WebViews erhalten Pause-/Sichtbarkeitsgrenzen. Der
  explizite Artist-Film nutzt beidseitig einen nicht stummen, einmaligen Videomodus.
  Web-/Audiofocus-/AVPlayer-/Media3-Timing ist durch Quellcode und Builds allein
  nicht bewiesen. Startet der Nutzer ein anderes Medium, darf die bestehende globale
  Medienkoordination den alten nativen Player entladen; eine erhaltene Zeitposition
  über jeden solchen Medienwechsel wird nicht zugesichert.

Eine vorübergehend fehlende Seite kann innerhalb derselben noch aktiven Ansicht
wieder unter derselben tatsächlichen ID aufgelöst werden. Das erzeugt weder einen
neuen Open-Versuch noch einen neuen Play-Auftrag. Geschlossene/zurückgesetzte Ansichten
öffnen sich nicht selbst erneut. Eine Wiederverwendung derselben Dokument-ID durch
fremde Inhalte wird damit nicht als Identitäts- oder Eigentumsnachweis geprüft.

## Für Owner / Kosten / Einführung

Keine neuen Cloudfelder, Rules, Funktionen, Poller, Modelle oder bezahlten Dienste
in diesem Paket. Der Videostand nutzt den vorhandenen Listener. Bestehende explizite
Song-/Provider-/Bildzugriffe der Künstlerseite bleiben aber bestehen; das ist weder
ein Nullkostenversprechen noch ein garantiertes Eurolimit. Kein echter Provider-
oder Firebasezugriff wurde durch die lokalen Tests ausgelöst.

Die History des vorherigen Renamepakets benötigt bei späterer produktiver Nutzung
weiterhin dessen passende Rules und native Auslieferung. Dieses Rückwegpaket rollt
sie nicht mit aus und repariert keine früher verlorenen Cloudzuordnungen automatisch.

## Lokale Nachweise

Protokolle: `/Volumes/SkyOS-Workspace/IDE/CI-2026-11-04/media-return-paths/`.

- `policy.log`: tatsächliche Swift-Handoff-/Ziel-/Gatepolicies gegen gemeinsame
  JSON-Daten: **neun Szenarien, 43 Übergänge, fünf Gatefälle**. Zusätzlich echte
  Präsentationszustände für Pending-Dismiss, alte Callbacks und Reset/Wiedereinstieg;
  bestehende Produktionsprüfungen für Videoauswahl und Previewcontroller erneut grün.
- `preview-session/results.log`: tatsächliche Swift-Session mit injiziertem Player,
  **vier Integrationsszenarien / 23 Assertions**. Explizites Play aus verdecktem Root,
  Ersatzfreigabe/alte Schließung, Hintergrund und Combine-Kontowechsel A→B→A,
  Logout und pensionierter Publisher. Keine Netzwerk-/AVPlayeraufrufe.
- `media-regression.log` und `catalog-regression.log`: bestehende Swift-Artist-/Track-
  Besitzerfälle einschließlich gleicher Lookupnamen, alter Antworten, A→B→A,
  Listener/Retry und leerer Ergebnisse. Neue Snapshotfälle prüfen öffentliche/
  abspielbare Auswahl, Loading/Fehler und dass der Snapshotmodus keinen Standard-
  Videodienst konstruiert oder nachträglich beobachtet.
- `search-regression.log`: bestehende gemeinsame Aliassuche mit neun Szenarien,
  **45 Such- und zwölf Auswahlfällen**, einschließlich Snapshotgrenzen erneut grün.
- `android-build-tests-final.log`: Debug-/Release-Kotlin und **53/53 gezielte JVMtests
  in neun Klassen**, keine Fehler oder Skips. Enthalten sind die gleiche Übergangs-
  und Suchfixture, tatsächlicher Präsentationsbesitzer, tatsächliche Previewsession
  mit Speicherplayer und getrennte ID-Auflösung bei gleichen Anzeigenamen.
- `ios-build-final.log`: vollständiger unsigned Debugbuild für generisches iOS-Gerät
  erfolgreich. Bestehender nicht blockierender AppIntents-Metadatenhinweis bleibt.
- `source-final.log`: alle **63 lokalen Quellguards** einschließlich fokussierter
  Modul-/Snapshot-/Übergabegrenzen und Apple-Ressourcensyntax erfolgreich.
  `git diff --check` ebenfalls ohne Befund. Textguards sind keine Laufzeitbeweise.
- Zusätzlicher Quellreview der lokal gepinnten offiziellen AndroidX-Quellen:
  Compose UI 1.10.4, Activity/Activity-Compose 1.10.1; beide gespeicherten nativen
  Lint-Abhängigkeitsmodelle bestätigen diese Versionen. Der eigene Dialogdispatcher
  erhält den Kind-`BackHandler` nach seinem Fallback, sodass `requestLeave()` mit
  Entwurfswarnung zuständig bleibt. Kein spekulativer zweiter Back-Bridge-Pfad
  eingeführt. Quellreview, keine ausgeführte IME-/Predictive-Back-/Geräteprüfung.

Alle genannten finalen Läufe mit Exit 0. Keine echten Streams, Konten, Nachrichten,
Käufe, Modellaufrufe oder Serveränderungen. Kein neuer Emulatorlauf erforderlich,
weil dieses Paket keine Rules oder Backendpfade verändert. Vollständiger Detekt und
Remote-CI wurden nicht als erfolgreich ausgegeben. Native Gesten/Back/Sheets,
Screenreader/IME/Scroll, echtes Playback/Web-Embedding, Audiofocus, Frametimes und
Providerverfügbarkeit bleiben außerhalb dieser lokalen Speicher-/Buildabnahme.

Wiederholung der Swift-Kernfälle:
`bash scripts/tests/run-artist-media-return-local.sh <SSD-Ausgabepfad>` und
`bash scripts/tests/run-artist-media-preview-local.sh <SSD-Ausgabepfad>`.
Gemeinsame Daten: `scripts/tests/fixtures/artist-media-return-flow.json`.
