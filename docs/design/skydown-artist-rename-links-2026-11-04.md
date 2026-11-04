# Künstler umbenennen, Medien behalten — 04.11.2026

Lokales Umsetzungspaket auf `main`. Keine Installation, kein Commit/Push, keine
Server-/Rules-Bereitstellung und keine Änderungen an echten Künstlern oder Medien.

## Vertrag

Der Anzeigename ist nicht die Adresse und nicht die Provideridentität. Ein bestehendes
`artistPages`-Dokument behält beim Umbenennen seine tatsächliche Dokument-ID und seinen
gespeicherten `slug`. Das schließt ältere Alias-Adressen ein. Songs, Videodokumente,
`catalogSongID`, YouTube-/Spotify-IDs, Links, Konten und Berechtigungen werden nicht
massenweise umgeschrieben oder aus dem neuen Anzeigenamen neu abgeleitet.

Die optionale öffentliche Eigenschaft `catalogArtistNames` enthält höchstens zwölf
frühere/aktuelle Katalognamen. Der erste Name bleibt der bisherige Provider-Lookup.
Eine echte Umbenennung ergänzt die bisherige Identität und den neuen Namen, soweit
deren normalisierte Identität noch nicht vertreten ist. Der vorhandene rohe Präfix
bleibt unverändert. Eine normale Bearbeitung eines Legacydokuments fügt das Feld
nicht allein durch Speichern hinzu.

Die Namensliste ist ein Credit-/Lookupvertrag, **keine** Authentifizierung, bestätigte
Providerzuordnung oder Editorberechtigung. Die nativen Writer beziehen sie aus dem
geladenen Rohstand, nicht aus einem beliebigen UI-Entwurf. Rohfingerprint, Revision,
Kontokontext und vorhandene `editorUids` behalten ihre bisherigen Aufgaben.

## Nutzerperspektive

- Der neue Name erscheint in Künstlerauswahl und Profil; ein alter Standardname
  erzeugt nicht zusätzlich eine zweite Platzhalterseite.
- Vorhandene Credits unter einem früheren Namen können dieselbe Künstlerseite und
  deren Videos weiter erreichen. Releasegruppen und Song-/Video-IDs bleiben gleich.
- Musiksuche verwendet die ursprüngliche Katalogidentität statt allein den neuen
  Anzeigenamen. Bereits hinterlegte Social-/Providerlinks bleiben erhalten.
- Mehrdeutige Credits dürfen nicht einfach den ersten gleichnamigen Künstler wählen.
  Bereits entfernte/private/nicht abspielbare Medien werden durch Aliasauflösung
  nicht wieder als verfügbar dargestellt.

## Ownerperspektive

Umbenennen erfolgt weiterhin im vorhandenen Editor. Das ist keine Medienmigration
und keine Neuanlage eines fremden Providerprofils. Ein belegter kanonischer Zielpfad
wird zusätzlich vor dem Speichern geprüft; es wird dort nichts überschrieben.

Bei geändertem Rohstand, fehlerhafter Historie, belegtem Zielpfad oder voller Historie
scheitert der Vorgang ohne geplante Teiländerung. Es gibt kein stilles Abschneiden
alter Namen, kein automatisches Wiederholen und keine vorgetäuschte Cloudbestätigung.
Die vorhandene Entwurfssicherung bleibt bestehen.

Die lokale Rules-Erweiterung erlaubt die neue Eigenschaft optional. Bestehende
History darf ein Owner nur erhalten oder mit unverändertem Präfix verlängern;
zugewiesene Editoren dürfen sie weder hinzufügen, entfernen noch ändern. Normale
Namens-/Rollen-/Erstellungszeit-Grenzen für diese Editoren bleiben erhalten.

## Entwicklerperspektive

- SDK-freie native Identitätspolitiken trennen Anzeigename, erhaltene Credits und
  ursprünglichen Lookup. Normalisierung ist exakte, kanonische Zuordnung, keine
  unscharfe Ähnlichkeitssuche.
- Der gleiche CAS-Transaktionspfad bedient normales Speichern und Umbenennen.
  Quelle, optionale Spiegelung und Kollisionsprüfung werden vor Schreibstaging gelesen.
- Neue Payloadfelder werden explizit serialisiert. Ephemere Fingerprints und
  `mutationVersion` werden nicht zu Firestorefeldern.
- Katalog-/Navigationsresolver nutzen die geladenen öffentlichen Seiten. Es gibt
  keinen neuen Poller, Hintergrundjob oder pro Credit erzeugten Firestorelistener.
- Founder-Kontext trennt aktuellen Anzeigenamen und ursprünglichen Lookup ebenfalls;
  die externe Musikabfrage wird dadurch nicht aktiviert.

## Kosten und Einführung

Eine echte Umbenennung kann einen zusätzlichen Transaktionsread zur Prüfung des
kanonischen Namenspfads verursachen; SDK-Wiederholungen sind weitere mögliche Reads.
Die History erhöht die Dokumentgröße geringfügig. Es gibt kein Massenupdate von
Videodokumenten, keine neue kostenpflichtige Plattform und keine neuen Modellaufrufe.
Das ist keine Eurodeckelgarantie und keine Messung realer Firebasekosten.

Die vorhandene veröffentlichte App und die veröffentlichten Rules wurden nicht
geändert. Vor späterer Nutzung der neuen History müssen die dazu passenden Rules
separat bereitgestellt und die nativen Änderungen ausgeliefert werden. Ohne diese
Rules kann die erste echte Umbenennung mit dem neuen Feld abgewiesen werden.

## Verifikation und Grenzen

Prüfprotokolle liegen lokal unter
`/Volumes/SkyOS-Workspace/IDE/CI-2026-11-04/artist-media-rename/`.

Abschließend bestanden:

- `ios-build-final.log`: vollständiger unsigned Debugbuild für generisches iOS-Gerät.
  Bestehender nicht blockierender AppIntents-Metadatenhinweis bleibt sichtbar.
- `android-build-tests.log`: Debug-/Release-Kotlin und **36/36** ausgewählte JVMtests
  in acht Klassen, keine Fehler/Skips. Geprüft wurden Identität, Registry, CASdriver,
  Creditfilter, Musikzustand einschließlich Rename während ausstehender Antwort,
  bisherige Namens-/Suchregressionen und Rohfingerprints.
- `identity.log` / `mutation.log`: echte SDK-freie Swift-Schreibplanung und Driver
  mit Speicherports; ursprüngliche Adresse/Lookup, wiederholte Umbenennung/Rückkehr,
  voller/ungültiger Historie, Zielkollision und geändertem Rohstand.
- `media-local.log`: echte Swift-Resolver/Katalog-/Songzustandsbesitzer mit injizierten
  Speicherports. Geprüft: ursprüngliche Credits, ältere tatsächliche Dokument-ID,
  eigene Künstler, expliziter fremder Credit vor Titelinferenz, mehrdeutige Namen,
  bewusst leere Zuordnung statt kanonischem Fallback, erhaltene Aliasse bei Retry,
  nur ein Beobachter sowie verspätete gleiche-Lookup-/A→B→A-Erfolge und Fehler.
- `catalog-regression.log`: fünf vorhandene Katalogregressionsgruppen mit echtem
  Besitzer, nicht kooperierenden Listenercallbacks, Filter-/Präsentationszustand,
  leeren Ergebnissen und Aufräumen. UI-/URLparser sind hierbei Speicher-Seams.
- `backend-local.log`: **7/7** gezielte Nodefälle mit erfundenen Daten; Founder trennt
  Namen/Lookup, aktiviert aber keine externe Musikabfrage.
- `rules-final.log`: **5/5** gezielte Firestore-Emulatorfälle auf ausschließlich
  `demo-skyos-artist-rename` / `127.0.0.1:8199`. Echte Web-SDK-Transaktion mit
  Quellenbaseline, gleicher Adresse/Slug/Links und unveränderten serialisierten
  Medien-Snapshots; Ownerpräfix, Editorgrenzen, malformed History und erlaubte
  Owner-/Editorbearbeitung bei voller Zwölferliste. Keine Expressionlimit-/Rangefehler
  im finalen Lauf. Das ist nicht der native Swift-/Android-Firestoreadapterlauf.
- `source-final.log`: alle **61** lokalen Quellguards und Apple-Ressourcensyntax;
  `git diff --check` ebenfalls erfolgreich. Kein vollständiger Detekt-/Remote-CI-Lauf
  und keine vollständige Repository-/Sicherheits-/1:1-Abnahme behauptet.

Gezielte Speicherprüfungen sind über `scripts/tests/run-artist-catalog-identity-local.sh`,
`run-artist-page-mutation-local.sh`, `run-artist-rename-media-local.sh` und
`run-artist-catalog-local.sh` mit SSD-Ausgabepfad wiederholbar. Der dedizierte Emulator
nutzt `firebase.artist-rename-test.json`; seine Tests verweigern andere Hosts/Ports.
Erste lokale Vorläufe fanden ein Rules-Auswertungslimit und einen leeren Prefixslice;
beides wurde vor den hier genannten erfolgreichen finalen Läufen behoben.

Nicht automatisch repariert sind bereits früher verschobene Künstlerseiten ohne
erhaltenen Ursprungsnamen. Dafür ist eine belegbare Zuordnung nötig; Namen werden
nicht geraten. Zwei verschiedene Personen mit demselben Providernamen werden nicht
durch eine Aliasliste zu einer verifizierten Identität. Ein bewusster Wechsel des
ursprünglichen Providerprofils ist ein separater, überprüfbarer Produktvorgang.

Die globale Videoliste und ihre freie Suche zeigen weiterhin die ursprünglichen
faktischen Credits. Eine zusätzliche Alias-Volltextsuche nach dem neuen Anzeigenamen
ist nicht Teil dieses Pakets; die Verknüpfung im Künstlerkatalog bleibt davon getrennt.
Sie wird im separaten [lokalen Suchfolgepaket](skydown-global-video-alias-search-2026-11-04.md)
ergänzt; ursprüngliche Credits werden auch dort nicht überschrieben.
Titelinferenz ohne explizite Metadaten bleibt ein exakter, begrenzter Discoveryfallback,
kein Beweis einer Provider- oder Personenidentität. Explizite Credits haben Vorrang.

Kanonische Zielpfadprüfung ist keine globale Eindeutigkeitsregistrierung aller
Anzeigenamen. Native Gestaltung, echte Providerantworten, Mehrgeräteverhalten,
Barrierefreiheit und Cloudbetrieb bleiben von lokalen Speicher-/Rulesprüfungen und
Builds zu unterscheiden. Dieses Paket ist kein Nachweis vollständiger App-Parität.
