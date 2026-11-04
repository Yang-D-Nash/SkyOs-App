# Globale Videosuche: alte und neue Künstlernamen — 04.11.2026

Lokales Folgepaket zu [Künstlerumbenennungen](skydown-artist-rename-links-2026-11-04.md)
auf `main`/Yotta. Keine Installation, kein Commit/Push und keine Liveänderungen.

## Für Nutzer

Die globale Videosuche berücksichtigt den aktuellen Namen und erhaltene frühere
Namen, wenn ein tatsächlicher Credit eindeutig derselben gespeicherten Künstlerseite
zugeordnet werden kann. Ein Zwischenname bleibt ebenso auffindbar wie der erste Name.
Songtitel, Videotitel, Notizen, Projekt und Kanal bleiben Bestandteil der Wortsuche;
Wörter werden mit UND verknüpft. Format, Kategorie, Kanal, Song und Künstlerfilter
gelten ebenfalls gemeinsam und ersetzen einander nicht.

Der Künstlerfilter zeigt für dieselbe Seite nur eine stabile Auswahl mit dem aktuellen
Anzeigenamen. Gleiche Anzeigenamen mit unterschiedlichen, eindeutigen Ursprungscredits
werden beispielsweise als `Twin · Original One` und `Twin · Original Two` unterschieden.
Fehlt eine gewählte Seite oder ihr Video im geladenen Stand, bleibt die Auswahl sichtbar
und zurücksetzbar. Die Oberfläche behauptet dann nicht unbemerkt „Alle“.

Die freie Suche ist kein Urhebernachweis: `JANNO` in einem Titel bleibt wörtlich
auffindbar, selbst wenn die ausdrücklich gespeicherten Credits `Adnan` nennen.
Der Künstlerfilter ordnet dieses Video dadurch nicht JANNO zu. Mehrdeutige historische
Namen erzeugen keine Alias-Erweiterung zu einer willkürlich gewählten Person;
ein tatsächlich vorhandener, mehrdeutiger Rohcredit bleibt als Rohtext auffindbar.

## Für Entwickler

- Gepaarte SDK-freie `VideoCatalogArtistIndex`-/`VideoCatalogSearchText`-Policies.
  Die lokale Swift-Query und neue Kotlin-Query verwenden dieselben sieben Dimensionen.
  Der generische Kotlin-Suchhelper anderer Features wurde nicht geändert.
- Der Index hält vorbereitete Namens-/ID-Zuordnungen und sichere Suchnamen je öffentlichem
  Registry-Snapshot. Kein pro Video wiederholter Scan aller Künstlerseiten.
- `artistPageID` ist ausschließlich lokaler UI-Filterzustand. Der bisherige `artist`
  bleibt als Rohwert/Anzeigefallback erhalten. `page:`-/`credit:`-Optionsschlüssel werden
  nicht aus gespeicherten Rohwerten geparst und sind keine Rechte-/Provideridentitäten.
- Unicode-NFD, entfernte kombinierende Zeichen, locale-unabhängige Kleinschreibung,
  explizit gepaarte Trennzeichen. Interpunktion bleibt erhalten; `Straße` wird nicht
  stillschweigend zu `Strasse`. Akzente und NBSP/Tab werden gezielt geprüft.
- Bei fehlenden ausdrücklichen Metadaten bleibt nur die vorhandene kanonische
  Titel-Whitelist als Discoveryfallback. Keine neue automatische Custom-Artist-Inferenz.
  Unicode-Wortgrenzen verhindern beispielsweise einen falschen JANNO-Credit in `ЖJANNO`.
- Beide Oberflächen verwenden die bestehende öffentliche Artistbeobachtung. Der
  Swift-Snapshot hält Updates während eines Inline-Videoentwurfs zurück und übernimmt
  anschließend nur den neuesten Stand. Query und Wiedergabe sind nicht Teil dieser Policy.
- Registry-/Trefferänderungen begrenzen die aktuelle Seite, ohne einen anderen Film
  auszuwählen oder automatisch abzuspielen. Auf Android wird die Begrenzung auch im
  gespeicherten lokalen Seitenzustand übernommen, nicht nur beim Rendern kaschiert.
- Die gemeinsame JSON-Fixture ist expliziter Gradle-Testinput, keine App-Ressource.
  Geänderte Suchvektoren dürfen keinen veralteten Up-to-date-Teststatus behalten.

## Für Owner / Kosten / Einführung

Originalcredits, Song-/Video-IDs, YouTube-/Spotify-Ziele und Cloudinhalte werden durch
die Suche nicht verändert. Es gibt keinen eigenen Suchrequest oder Backendlistener,
Provideraufruf, Suchdienst, Indexrollout oder kostenpflichtigen Dienst. Genutzt wird der
gemeinsame ArtistPagesStore; dessen normale Reads beim Start/Refresh bleiben bestehen.
Pro Texteingabe wird keine neue Backendabfrage ausgelöst. CPU/RAM sind dennoch nicht null
und große echte Kataloge sind hier nicht auf Geräten vermessen worden.

Dieses Suchpaket benötigt keine zusätzlichen Cloudschemafelder oder Rules. Die
History aus dem vorherigen Renamepaket benötigt für spätere produktive Verwendung
weiterhin dessen passende Rules und native Auslieferung. Bereits verlorene historische
Zuordnungen ohne erhaltenen Ursprungsnamen werden nicht erfunden.

## Lokale Prüfung

Protokollbasis:
`/Volumes/SkyOS-Workspace/IDE/CI-2026-11-04/global-video-alias-search/`.

- `swift.log`: echte Produktions-Query/-Index/-Snapshotpolicy gegen dieselbe JSON-Datei
  wie Android: neun Szenarien, **45 Suchfälle und zwölf Auswahlfälle**. Zusätzlich
  eingefrorene/neuste/einmal konsumierte Snapshots, Löschung ausstehender alter Updates,
  aktive fehlende Auswahl sowie seltenere Trennzeichen und Nicht-Trennzeichen geprüft.
- `android-final.log`: Debug-/Release-Kotlin und gezielte JUnitklassen für Index, Query
  und gemeinsame Fixture: **15/15** JUnitfälle, keine Fehler/Skips, echter letzter Testlauf.
  Die Fixtureklasse prüft alle 45 Such- und zwölf Auswahlfälle,
  statt einen separaten, ähnlichen Algorithmus nachzubauen.
- `catalog-regression.log`: bestehende Swift-Katalogbesitzerprüfungen für Listener,
  Retry, verspätete Antworten, leere Ergebnisse und Filter-/Präsentationszustände.
- `rename-regression.log`: bestehende Swift-Rename-/Credit-/Trackbesitzerprüfungen
  einschließlich gleichen Lookupnamens, A→B→A und alter Antworten erneut bestanden.
- `ios-build.log`: vollständiger unsigned Debugbuild erfolgreich für generisches iOS-Gerät.
  Bestehender nicht blockierender AppIntents-Metadatenhinweis bleibt sichtbar.
- `source.log`: alle **62** lokalen Quellguards einschließlich neuem fokussiertem Suchguard;
  Apple-Ressourcensyntax und `git diff --check` ergänzen die Prüfung.

Alle hier genannten finalen Läufe mit Exit 0. Keine echten
Streams, Konten, Nachrichten, Käufe, Modellaufrufe oder Firebaseoperationen in diesen
Tests. Keine erneuten Emulatorfälle nötig, da dieses Paket keine Rules-/Serveränderung
enthält. Speicherprüfungen und Builds ersetzen nicht native Picker-/IME-/Scroll-/
Accessibility-/Framezeitabnahme, echte Providerverfügbarkeit oder vollständige App-Parität.
Remote-CI und vollständiger Detekt-Lauf wurden nicht als bestanden ausgegeben.

Wiederholung: `bash scripts/tests/run-video-catalog-alias-local.sh <SSD-Ausgabepfad>`.
Gemeinsame Daten: `scripts/tests/fixtures/video-catalog-alias-search.json`.
