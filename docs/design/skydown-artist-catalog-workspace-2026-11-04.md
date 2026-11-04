# Künstlerkatalog: Songs und Videos als ein Arbeitsbereich

Stand: 04.11.2026. Lokale Fortsetzung des
[Medienpasses](skydown-media-discovery-direction-2026-11-04.md), keine Releasefreigabe.
Umfang: die Künstlerseite, nicht sämtliche Medienflächen oder die gesamte App.

## Für Nutzer

Die vorher unterschiedlich gestapelten Song-, Spotlight- und Videoabschnitte werden auf
beiden Plattformen durch einen klaren Bereich „Songs & Videos“ ersetzt. Zunächst sind Songs
gewählt. Zwei beschriftete Auswahlmöglichkeiten wechseln zwischen Songs und Videos; bei
schmaler Fläche oder großer Schrift werden sie untereinander dargestellt. Story, Socials
und berechtigte Bearbeitung bleiben außerhalb dieses Bereichs erreichbar.

Songs zeigen ein aktuelles geladenes Werk mit Hörprobe/Originalaktion und zunächst vier
Zeilen. „Weitere Songs“ erweitert um höchstens sechs; „Weniger Songs“ kehrt zu vier zurück.
Laden, fehlgeschlagenes Laden und erfolgreich geladene leere Daten werden unterschieden.
Insbesondere zeigt iOS vor Beginn der ersten Ladeaufgabe nicht mehr fälschlich „Noch keine
Songs“. Eine fehlgeschlagene Songabfrage hat einen erneuten Ladeweg; Videos bleiben separat
anwählbar. Ein Wechsel startet nicht automatisch Musik oder einen Film.

Beim Wechsel Songs → Videos → Songs bleiben Songfenster sowie Suche, Format, Kategorie
und Ergebnisfenster der Videos im selben geöffneten Künstlerbereich erhalten. Eine
Namensänderung bei gleicher Seiten-ID setzt diese Auswahl nicht zurück. Eine andere Seite
oder Anmeldesitzung beginnt einen neuen Bereich. A → B → A verspricht keine dauerhafte
Historie je Künstler. Schließen/Neuerstellen der ganzen Ansicht kann lokalen Zustand
verwerfen; es gibt keine neue Cloud-, Mehrgeräte- oder Neustartpersistenz.

Ein ausgewähltes Videosheet ist kein gespeicherter Filter. Auf iOS endet es beim Entfernen
der Videoansicht und wird durch bloße Rückkehr nicht erneut geöffnet. Auf Android bleibt
die bestehende Modalauswahl oberhalb der Bereichsumschaltung. Native Schließen-/Zurückgesten
und die genaue Modalwirkung sind noch gesondert auf Geräten zu prüfen.

## Für Entwicklung

### Zuständigkeiten

| Grenze | Verantwortung |
| --- | --- |
| `ArtistCatalogWorkspaceState` auf beiden Plattformen | SDK-freie Bereichswahl, stabile Kontextidentität, begrenztes Songfenster und defensive Wiederherstellung |
| SwiftUI `ArtistCatalogWorkspace` | Auswahl und gespeicherte Video-Präsentation oberhalb des ausschließlich aktiven Teilbaums |
| Compose `ArtistCatalogWorkspace` | `SaveableStateHolder` und nach Bereich benannter `SaveableStateProvider`; nur gewählter Teilbaum |
| iOS `ArtistCatalogSongs` | Lade-/Fehler-/Leerzustand oder übergebener Fokus und Zeilen; keine Datenquelle |
| iOS `ArtistVideoCatalogSection` / `Content` | Rückwärtskompatibler Wrapper mit lokalem Ersatzstate oder externem Binding; geliehener bestehender Katalogowner |
| `ArtistPageTracksViewModel` | Tatsächliche Anfragegeneration, Lade-/Fehlerzustand und abgeschlossener Künstlername |
| `ArtistCatalogFocusSource` / `ArtistCatalogTrackSource` | Nur aktuelles geladenes Werk und validiertes Originalziel, ohne Player oder Transport |
| Bisherige Featureowner und Medienadapter | Unverändert IO, Katalogabfrage, Wiedergabe und bestehende Position-/Unterbrechungspolicies |

Die Künstleridentität besteht aus stabiler Seiten-ID plus tatsächlicher Anmeldesitzung bzw.
Generation. Sie ist weder der Anzeigename noch eine Berechtigung. iOS setzt den Workspace
bei geändertem Kontext neu auf; Android bindet Workspace und Saveable-State-Holder an den
Kontext. Es gibt kein verborgenes zweites Player-/Feature-Rendering durch Opacity oder
Crossfade. Die bestehenden Katalogowner bleiben oberhalb der Umschaltung erhalten.

`settledArtist` und `hasSettled(for:)` unterscheiden bei iOS fehlende erste Daten von einer
abgeschlossenen leeren Abfrage. Abgebrochene oder überholte Anfragen dürfen keinen neueren
Zustand abschließen. Die Tests verwenden hierfür eine kontrollierte Speicherimplementierung,
die selbst nach Abbruch noch antworten kann; kein echter Spotify-/Firebase-Aufruf.

Fokus und Aktionen verwenden aktuelle geladene Zeilen, nicht einen inzwischen entfernten
Track aus dem Playbackcache. `SongVideoHandoff.currentTrack` verlangt genau eine passende
Quellidentität. Ein inzwischen geändertes Original darf nicht über einen alten Tap geöffnet
werden. Originalziele des Fokus erlauben HTTPS ohne Zugangsdaten oder eine validierte
22-stellige ASCII-Spotify-Track-ID. Eine generierte Künstler-/Suchseite wird nicht als
Originalsong ausgegeben. Darstellungskopien ersetzen nicht die tatsächliche Quellidentität.
Bestehende Legacy-Providerwege außerhalb dieses Fokus wurden nicht pauschal modernisiert.

Der Quellenreview fand zusätzlich einen iOS-Unterschied: Ein Guard nur im übergebenen
`Void`-Callback verhindert nicht die anschließende Modalzuweisung des Kindes. Nun prüft der
Video-Content `isContextCurrent()` selbst, bevor er Meldung, Pausecallback oder Auswahl
verändert; der erneute Ladeweg hat dieselbe Prüfung. Songaktionen, verwandte Videos und
Retry sind ebenfalls an den ursprünglichen Seiten-/Sitzungskontext gebunden. Android prüft
den aktuellen Seiten-/Anmeldekontext vor entsprechenden Medienwirkungen.

Diese lokalen UI-Gates ersetzen keine serverseitige Autorisierung und behaupten keine
neue Sicherheitsfreigabe. Der bestehende Musik-Haupteinstieg bleibt strukturell unverändert.
Entfernt wurden nur nach der Umstellung nicht mehr verwendete Künstler-Spotlight-/Songkarten.

### Grundlage der State-Entscheidung

Apple beschreibt den Zusammenhang von Identität, View-Lebensdauer und State in
[Demystify SwiftUI](https://developer.apple.com/videos/play/wwdc2021/10022/).
Android dokumentiert die Wiederherstellung von `rememberSaveable` über gleich benannte
[SaveableStateProvider](https://developer.android.com/reference/kotlin/androidx/compose/runtime/saveable/SaveableStateHolder).
Daraus folgt hier die bewusste Trennung von behaltenem Präsentationszustand und nur aktivem
UI-Teilbaum. Die Dokumentation ist keine Messung der Leistung oder Korrektheit dieser App.

## Lokale Nachweise

Belegordner: `/Volumes/SkyOS-Workspace/IDE/CI-2026-11-04/artist-catalog-workspace/`.

| Prüfung | Ergebnis / Umfang | Beleg |
| --- | --- | --- |
| Swift Workspacepolicy | 7 gemeinsame Szenarien, 41 Übergänge, 295 Assertions | `policy-swift/results.log` |
| Tatsächlicher iOS-Tracks-ViewModel mit Speicherquelle | 6 Szenarien, 32 Assertions; Initialzustand, leer, Fehler, Retry, Abbruch und A→B→A | `readiness-swift/results.log` |
| Swift Video-Präsentation / Fokusquelle | 31 Assertions; Filter/Reset/Kontext, gültige Originalziele, Whitespace und unveränderte tatsächliche Trackquelle | `ios-presentation/results.log` |
| Swift aktueller Track / Handoffpolicy | 51 Assertions, entfernte/geänderte/doppelte Quellen | `current-source-swift/results.log` |
| Swift bestehende Preview-Regression | 9 Szenarien, 94 Übergänge, 312 Assertions | `preview-regression-swift/results.log` |
| Android lokale JVMtests | 42 Tests in 5 Klassen, keine Fehler oder Skips; Workspace, Trackquelle, Previewsession und Medienübergabe | `android-build-tests-final.log`, gesicherte `junit-results/` |
| Android Offline-Kompilierung | Debug-/Release-Kotlin und beide Ressourcen erfolgreich | `android-build-tests-final.log` |
| iOS vollständiger Appbuild | Debug für generisches iOS-Gerät, ohne Signieren erfolgreich, einschließlich letzter Kontextkorrektur | `ios-build-final.log` |
| Statische Architektur-/Ressourcenprüfung | Alle 68 registrierten Quellguards und Apple-Ressourcensyntax erfolgreich; gezielte Komponentenbudgets erhalten | `source-checks-final.log` |

Die gemeinsamen Workspace-Fixtures sind in den Android-Testinputs registriert, damit deren
Änderung nicht einen alten Up-to-date-Testbericht als neuen Nachweis ausgibt. Die Tests prüfen
Produktionsregeln und den tatsächlichen iOS-Requestowner mit simulierten Antworten; sie sind
keine SwiftUI-/Compose-Gesten-, SavedState-/Prozess-, Player- oder Providerabnahme.

Quellguards prüfen zusätzlich Komponentenbudgets, aktive Teilbäume, Statebesitz,
Kontextprüfung, geladene Quellen und gezielte DE-/EN-Copy. Auch ein grüner Quellguard beweist
keinen Laufzeitfluss. Ressourcensyntax und Diff-Whitespace werden separat geprüft.
Der unabhängige begrenzte Quellenreview hat den korrigierten Content-Kontextguard nochmals
gelesen und keinen weiteren konkreten P1/P2-Befund gemeldet; das ist keine Gesamtsicherheitsprüfung.

## Für Product Owner: Grenzen und nächste Schritte

- Die innere Künstlerkatalogstruktur ist jetzt im Quellvertrag angeglichen. Das bedeutet
  weder pixelgleiche native Darstellung noch eine vollständig identische oder fertige App.
- Native Auswahl-/Zurück-/Sheetgesten, große Schrift, VoiceOver/TalkBack, echte Provider,
  Hintergrundwechsel, Framezeiten und Energie bleiben eine eigene Abnahme.
- Andere Screen-/Flowgruppen stehen weiterhin im [Gesamtplan](skydown-screen-direction-2026-11-04.md).
  Die Chat-Erststartlatenz wird durch diesen Künstlerpass weder gemessen noch behoben.
- Keine neue Lottie-/Rive-Datei oder Runtime; bestehende Skydown-Tokens, Fokus-/Zeilenbausteine
  und Motionpolicies wiederverwendet. Rive bleibt der Debug-Home-Pilot ohne Releasefreigabe.
- Keine neue Datenquelle oder Cloudoperation durch die Umschaltung. Bereits bestehende
  Bild-/Katalog-/Providerzugriffe sind dadurch nicht kostenlos oder mit Eurodeckel versehen.
- Ausschließlich lokales main-WIP auf Yotta; HEAD `4e619d36` unverändert. Keine Installation,
  Commit/Push, Remote-CI, Live-/Rules-/Storeänderung, echten Konten/Streams/Zahlungen oder
  bezahlte Aktivierung. Der vorherige Gesamt-Detektbefund wurde hier nicht neu abgenommen.
