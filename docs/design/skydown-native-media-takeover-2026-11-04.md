# Native Videos und Reels: Medienübernahme auf Android — 04.11.2026

Der spätere [Hintergrund-/Audiofokuspass](skydown-media-background-focus-2026-11-04.md)
ergänzt die aktive Vordergrundgrenze sowie Home-, Künstler-, Agent- und Intro-Wege.
Die ursprünglichen drei Scopes und Nachweise unten bleiben der Stand dieses Pakets,
nicht die spätere vollständige Konstruktorinventur. Echte Geräteabnahme weiter offen.

Lokaler Folgepass zu [YouTube und Musik](skydown-youtube-media-lifecycle-2026-11-04.md).
Yotta/main, Basiscommit 4e619d36 plus bestehender uncommitteter Arbeitsstand.
Keine Installation, Commit/Push, Cloud-/Rules-/Storeänderung oder echte Medienwiedergabe.

## Für Nutzer

Androids eingebetteter nativer Videoplayer, Reel-Vollbildmodus und direkte
Originalvideo-Ansicht beteiligen sich jetzt an derselben appinternen Medienübernahme
wie YouTube und Musikvorschau. Startet ein anderer beteiligter Player, sichert der
bisherige Besitzer seine bestätigbare Position und pausiert. Eine geladene, aber
pausierte Auswahl beansprucht keinen Medienbesitz. Eine neue Wiedergabeabsicht kann
ihn bereits während Buffering beanspruchen, nicht erst nach dem ersten Videoframe.

Rückkehr von Hintergrund, einem anderen Medium oder unsichtbarer Darstellung startet
keine Wiedergabe. Das vorhandene ausdrückliche Öffnen eines Reels/Originalvideos und
der bewusste Clipwechsel dürfen weiterhin starten; dies wurde nicht entfernt.
Erneutes Play nach Unterbrechung bleibt eine Nutzeraktion.

Die bekannte Stelle bleibt nur für dasselbe Werk, dieselbe native Quell-URL und
dieselbe Kontositzung verwendbar. Im Videokatalog teilen Inline/Reel/kataloggebundenes
Original den bestehenden einzelnen RAM-Checkpoint; dies ist kein unbegrenzter
Videoverlauf, keine neue Home-History und kein Restore nach App-Prozessende.
Eine andere Qualität/URL, anderes Werk oder Konto übernimmt nicht blind alte Zeiten.

Alte Playing-/Pause-/Ended-Callbacks prüfen aktuelle Playerfakten und Konto/Quelle,
bevor sie Besitz oder die Play-/Pause-Anzeige verändern. Auch Pausieren während
Buffering aktualisiert die Anzeige. Ein Kontowechsel stoppt die eigenen Dialogplayer
über lokale Account-Cleanup-Effekte; keine Wiedergabe durch eine neue Anmeldung.

## Für Entwickler

### Fokusmodul statt globaler Factoryänderung

`NativeVideoMediaOwnershipLifecycle` bindet einen tatsächlichen `Player.Listener`
an den vorhandenen `MediaPlaybackArbitrator`. Die drei berührten Scopes liefern
exakten Konto-/Werk-/Quellenkontext, Sichtbarkeit und ihren bisherigen Capture-Port.
Der Baustein startet, sucht, lädt und konstruiert keinen Player und keine Datenquelle.
Die globale Media3-Playerfactory, bestehende Audiofocus-Verwaltung und dekorative
stummgeschaltete Videos bleiben unverändert.

Pro `(player, ownerKey)` getrennte Compose-Zellen verhindern, dass alte Listener beim
Entsorgen schon neue Capture-/Context-Closures erhalten. Registrierung erst beim
Attach, Deregistrierung und Listenerentfernung beim Dispose. Sichtbarkeit ergänzt
den Lifecycle-Zustand STARTED; erneute Sichtbarkeit ist kein Play-Auftrag.

Der tatsächlich verwendete `NativeVideoMediaOwnershipObserver`:

- akzeptiert nur aktuelles Werk/Quelle/Konto und BUFFERING/READY mit tatsächlichem
  `playWhenReady`, ohne Playerfehler;
- aktiviert einen bereits aktiven Handle idempotent;
- sichert bei Verdrängung vor Pause und prüft nach Capture den Kontext erneut;
- unterdrückt Rückübernahme während einer noch ausstehenden Pause und wiederholte
  Hidden-Capture-/Pause-Schleifen;
- prüft individuelle Callbackwerte gegen Live-Getter; `onEvents` liest den aktuellen
  Zustand statt alte Payloads als neue Absicht auszulegen;
- kann nach Close keine Playergetter oder IO mehr auslösen;
- gibt ungültigen Kontext frei, ohne einen inzwischen wiederverwendeten Player zu
  pausieren. Die eigenen Account-/Final-Cleanup-Effekte der Roots bleiben zuständig.

Es bleibt ein 109-Zeilen-Modul mit 160-Zeilen-Quellbudget, kein neues Navigations-
oder Medienframework. Kein neuer Featureworkflow im App-Root.

### Reihenfolge bei gemeinsamen Positionen

Der bestehende `NativeVideoPlaybackSession.activate` vergibt sofort die nächste
Checkpoint-Lease. Deshalb muss der Quellscope **synchron vor** dem Anzeigen des
Reel-/Originalziels capturen, nicht erst irgendwann beim neuen Play oder Dispose.
Die direkten Übergaben, Clipauswahl und YouTube-Übergabe sind entsprechend ergänzt;
Reel → Original hatte bereits ein vorgeschaltetes Capture. Ein späterer alter
Cleanup darf die neue Lease weiterhin nicht überschreiben.

Inline-Sichtbarkeit schließt Reel, Original, YouTube, Artistdarstellung und eine
entfallene Auswahl aus. Die Dialoge binden ihre ursprüngliche Konto-Epoch; lokale
Account-Effekte stoppen sie auch dann, wenn die Originalansicht von Home statt vom
Videokatalog geöffnet wurde. Nach `play()` übernimmt die UI den tatsächlichen
`playWhenReady`-Wert, nicht ein unbedingtes `true`, das synchrone Ablehnung übermalt.

### iOS-Vergleich

Die iOS-Produktionsimplementierung wurde in diesem Paket nicht verändert.
`VideoPlaybackManager` aktiviert den bestehenden Medienkoordinator vor Play/Seek,
`pauseForNavigation` sichert Position und entwertet alte Wiedergabetickets, und
Rückkehr allein startet nichts. Android gleicht diesen appinternen Übergabevertrag
in den drei benannten nativen Scopes an. Unterschiedliche native Architektur und
OS-/Providerzustellung sind damit nicht als identisch gemessen oder abgenommen.

## Recherchegrundlage

- [Media3-Playerereignisse](https://developer.android.com/media/media3/exoplayer/listening-to-player-events):
  tatsächliches `isPlaying`, Wiedergabeabsicht und Buffering sind verschiedene Zustände;
  zusammengehörige aktuelle Fakten können über `onEvents` ausgewertet werden.
- [Player.Listener](https://developer.android.com/reference/androidx/media3/common/Player.Listener):
  registrierte Listener und Ereignis-/Zustandsbenachrichtigungen.
- [Android Audiofocus](https://developer.android.com/media/optimize/audio-focus):
  die vorhandene ExoPlayer-Fokusverwaltung bleibt zuständig für den OS-Fokus.
  Der neue kleine Arbiter koordiniert eigene App-Player; er fordert keinen zweiten
  Audiofocus an und führt kein OS-Fokus-Resume ein.

## Für Owner / Kosten

Keine neuen Firebaseabfragen, Positionwrites, Listener, Functions, Poller, Pushs,
Modellaufrufe, Abos oder Abhängigkeiten. Keine Cloudaktivierung. Prüfungen liefen
offline bzw. mit Speicherports. Bestehende Medienstreams und mobile Datenmengen
bleiben kostenrelevant; daraus entsteht kein garantierter Firebase-Gesamtdeckel.

## Lokale Nachweise

Basis: `/Volumes/SkyOS-Workspace/IDE/CI-2026-11-04/native-media-takeover/`.

- `android-build-tests-final.log`: Debug-/Release-Kotlin erfolgreich; tatsächlich
  ausgeführter `testDebugUnitTest`, 85 Tests in 19 Klassen, keine Fehler/Skips.
  Davon zehn neue Listener- und fünf neue Handoff-Methoden. Letzter Lauf offline.
- `NativeVideoMediaOwnershipObserverTest`: tatsächlicher Listener mit readonly
  Speichergettern und echtem Arbiter. Buffering/Initialzustand, Capture vor Pause,
  späte Ereignisse, asynchrone Pause, Hidden-/Rückkehr, IDLE/Fehler/Ende, Quellenwechsel
  im Capture und geschlossene Listener. Kein ExoPlayer oder Compose-Test.
- `NativeVideoMediaHandoffTest`: tatsächliche Ownership-/Checkpoint-/Session-Policies
  und tatsächliche YouTube-Activity/Observation/Session mit Speicherownern. Inline →
  Reel → Original → Rückkehr, getrennte native/YouTube-Zeiten, Video ↔ Musik,
  Konto-A→B→A, Quellenersatz und alte Cleanup-Antworten. Die Speicherowner ersetzen
  die nativen Player/Compose-Scopes, nicht die geprüften Policies.
- `ios-reference-video/results.log`: unveränderter echter Swift-Videomanager mit
  Speicher-AVPlayer-/Item-/Audioports, acht Szenarien und 35 Assertions bestanden.
- `ios-reference-activity/results.log`: unveränderte echte Swift-Activity und bisheriger
  Medienkoordinator, sechs gemeinsame Szenarien/36 Übergänge, 135 Assertions bestanden.
- `source-final.log`: alle 65 lokalen Quellguards und Apple-Ressourcensyntax grün.
  Der bestehende Retap-Guard prüft weiterhin, dass nur eine andere Auswahl pausiert,
  jetzt mit vorgeschaltetem Capture. Neues Scoped-Modulbudget und drei Bindings
  geprüft. `git diff --check` sauber.

Alle finalen Läufe Exit 0. Keine neue iOS-Appkompilierung in diesem Android-Paket;
der letzte vollständige unsigned iOS-Build gehört zum vorherigen Lifecycle-Paket.
Kein APK-/Store-Upload, keine Installation oder Remote-CI-Freigabe.

## Grenzen

Die Tests beweisen simulierte Reihenfolge und tatsächliche Policy-/Listenerreaktionen,
nicht echte Media3-/Compose-/OS-Fokuszustellung, Decoder-/Netzwerk-/Seekgenauigkeit,
Hardware-Back, Gesten, Frametimes oder optische Plattformparität. Account-Cleanup ist
ein nativer Lifecycle-/Compose-Effekt, kein Nachweis sofortiger OS-Transportbeendigung
vor jeder möglichen Recomposition. Generische fremde Browserinhalte erhalten keine
neue Bridge und nicht automatisch vollständige appinterne Besitzkontrolle.
Reale Geräteabnahme bleibt separat; keine gesamte App als 1:1 oder releasefertig erklärt.
