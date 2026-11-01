# Farbige Lichtwelt ohne Bonbonflächen, freies Logo und offene KI

Stand: 31.10.2026, lokal auf Yotta. Dieser Stand ist neuer als die zuletzt
ausdrücklich auf Nash installierte Version; keine erneute Installation oder
Veröffentlichung in diesem Durchgang.

## Gestaltungsentscheidung

Farbe bleibt ein Merkmal der Skydown-Welt. Die acht kräftigen Hauptlichtfarben
bleiben unverändert. Große Grundflächen sind jetzt stärker auf Graphit,
rauchige Raumtöne und helle Papier-/Steintöne abgestimmt. Gegenlicht ist schwächer
und weniger komplementär eingefärbt; die Hero-Lichtmischung ist reduziert.
Keine Umstellung auf eine rein graue App, keine Änderung semantischer Fehler-,
Erfolgs- oder Aktionsfarben und kein neues Animationsframework.

## Primäres Skydown-Logo

Die bisher eingebundenen nativen Skydown-PNGs waren RGB-Dateien mit schwarzem
Hintergrund. Die vorhandene Originaldatei `docs/assets/skyos-logo.png` besitzt
echtes RGBA: 891 × 1050 Pixel, 698.395 vollständig transparente Pixel. Sie wurde
unverändert und bytegleich als `SkydownBrandLogo` beziehungsweise
`skydown_brand_logo` in beide Clients übernommen. Keine generative Neubearbeitung
der Marke. SHA-256:

`7a48a0dbd450c80f8aac97e57161d6667d7a89d39b5f5ee79898edc915da76a8`

Die vorherige schwarze App-Kopie ist unter
`docs/assets/skydown-brand-opaque-2026-10-31.png` erhalten. In den gemeinsamen
Markenabbildungen sind zusätzliche Kachelflächen, Leuchtrahmen und Schatten
entfernt. Andere Markenoriginale und die Store-/Launchericons wurden nicht
als vermeintliche transparente Varianten neu gezeichnet oder überschrieben.

## KI-/Agent-Flächen

Ein wesentlicher Teil des Kasteneffekts kam aus gestapelten Flächen: außen eine
allgemeine Bühne, innen ein weiterer deckender KI-Raum mit eigenem Rechteck.

- Der Hub besitzt auf beiden Plattformen den durchgehenden `intelligence`-Raum.
- Eingebettete KI-/Agent-Ansichten übernehmen diesen Raum; eigenständige Ansichten
  behalten ihren Hintergrund. Auf iOS wird nach `showsNavigation`, auf Android
  nach `showTopBar` unterschieden, entsprechend den bestehenden Einbettungsaufrufen.
- Die Modusleiste verliert ihren zusätzlichen äußeren Rahmen, Lichtverlauf und
  Schatten. Auswahlbuttons und Workflowsteuerung bleiben erhalten.
- Die äußere deckende Platte um die KI-Folgeeingabe entfällt. Die eigentliche
  Eingabe behält ihre lesbare Oberfläche; Tastatur-, Senden- und Stoppaktionen
  wurden nicht neu implementiert.
- Beide Prompt-Köpfe verwenden das transparente Skydown-Original ohne Kreis-Crop,
  Glühfläche oder Außenrahmen. Formularabschnitte, Hinweise und Eingabefelder
  bleiben getrennte, lesbare Bedienelemente.

## Prüfung und Grenzen

`check_refined_brand_surfaces.mjs` ist im statischen Gesamtcheck enthalten. Er
prüft die identische freigegebene Logo-Datei samt RGBA-Metadaten, ausgewählte
Einbettungs-/Rahmengrenzen und die erhaltenen kräftigen Lichtfarben. Der bestehende
Raumvertrag prüft zusätzlich die Übereinstimmung beider nativen Paletten,
Geometrien und Lichttokens. Diese Sourceprüfungen beweisen weder die vollständige
gerenderte Darstellung noch eine subjektiv gelungene Farbwirkung.

Keine neuen Firebase-/KI-Aufrufe oder Remoteassets, keine Änderung an Rollen,
Kostenbudgets, Entwürfen, Zahlungen oder Speichercallbacks. Vorhandener Betrieb
kann weiterhin Kosten verursachen; kein Eurodeckel wird daraus abgeleitet.
Keine funktionalen Tests oder visuelle Geräteabnahme ausgeführt. Build- und
Sourceprotokolle liegen unter `/Volumes/SkyOS-Workspace/IDE/CI-2026-10-31/`
mit dem Präfix `refined-light-`; abschließender Stand in der Ausführungsliste.
