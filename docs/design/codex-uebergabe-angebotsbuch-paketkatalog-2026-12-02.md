# Übergabe an Codex – Angebotsbuch & Paketkatalog für die App

> Historische Übergabe. Die 19 Einträge und offenen Implementierungsvorschläge hier sind
> nicht der aktuelle App-/Web-Stand. Maßgeblich für den Betrieb sind der
> [SKYDOWN-Angebotsbetrieb](../skydown-angebotsbetrieb.md) und der
> [Serverkatalog mit 15 Videopaketen](../../functions/src/requests/production-packages.json).

Stand: 02.12.2026 · Repository: `SkyOs-App` · Branch `main` (`78b2a292`), **nichts committet**
Die Arbeitskopie enthält vorher bereits fremde, nicht committete Änderungen in iOS-Dateien.
Diese wurden nicht angefasst. Vor jedem Commit `git status` prüfen und nur eigene Dateien stagen.

## 1. Worum es geht

SKYDOWN (Filmproduktion & Postproduktion, Hamburg) hat ein freigegebenes Kunden-Angebotsbuch.
Die App soll dieselben Pakete in einer Übersicht zeigen, in der Kunden ein Paket auswählen,
verstehen, **was sie buchen und was sie bekommen**, und eine **unverbindliche Anfrage** senden.

Verbindliche Quelle für Inhalte und Preise ist **`docs/design/skydown-pakete-2026-12.json`**.
Das Buch-PDF ist die visuelle Referenz. Beide werden aus derselben Datenstruktur erzeugt.

## 2. Artefakte

| Datei | Zweck |
|---|---|
| `output/pdf/SKYDOWN-Angebotsbuch-2026-12-Final-A4-quer.pdf` | Abgenommene Fassung, 24 Seiten, zum Selbstdruck/digital |
| `output/pdf/SKYDOWN-Angebotsbuch-2026-12-Final-Druckerei-3mm.pdf` | Druckvorlage, 3 mm Beschnitt, TrimBox gesetzt |
| `docs/design/skydown-pakete-2026-12.json` | **Paketkatalog für die App**, 19 Pakete in 4 Bereichen |
| `scripts/build_skydown_angebotsbuch_2026_12_final.py` | Generator (absolute Cloud-Pfade, nur Referenz) |
| `tmp/pdfs/angebotsbuch-build/` | Lauffähiges Build-Paket mit Bildern, Fonts, README (git-ignoriert) |
| `tmp/pdfs/skydown-brand/` | Aus `04_DESIGN` extrahierte Markenframes (Fata Morgana, Motion-System) |
| `docs/design/skydown-produktionen-angebotskatalog-2026-12-02.md` | Älterer App-Katalogentwurf, inhaltlich vom JSON abgelöst |
| `docs/design/video-preise-de-entwurf-2026-12-02.md` | Ältere Kalkulation, enthält Anzahlungsidee (siehe §8) |

Ältere Buchfassungen in `output/pdf/` (A4-Druck, Portfolio, Cinema, Premium, Signature) sind
Zwischenstände. Nicht verwenden.

## 3. Datenmodell (`skydown-pakete-2026-12.json`)

```
stand, hinweis
bereiche[]: { bereich: "Vor Ort" | "Auf Distanz", gruppe, pakete[] }
  pakete[]: {
    id            stabil, kebab-case (z. B. "mv-essentials", "creator-story-shorts")
    name          Anzeigename
    ab            true = "ab"-Preis, false = Festpreis
    preis         Euro als Ganzzahl; null = "auf Anfrage"
    steuer        "brutto" | "netto · B2B" | "" (nur bei preis = null)
    umfang        Was gebucht wird (Zeit, Ort, Material)
    lieferung     Was der Kunde bekommt
    korrekturen   "1" | "2" | "je 1" | "vorab festgelegt" | "–"
    hinweis       Pflicht-Einschränkung, "" wenn keine
  }
inJedemPaket[]: { titel, text }   – gilt für jedes Paket (Lieferung, Technik, Drehort, Extras, Distanz, Preise)
anfrage: { immer[], vorOrt[], aufDistanz[], kontakt, portfolio }
```

- `korrekturen: "–"` bedeutet: **wird im konkreten Angebot festgelegt**. In der UI genau so erklären,
  keine Zahl erfinden.
- Geldbeträge serverseitig in Cent führen, wenn gerechnet wird (AGENTS.md, Commerce).
- Gruppen: Musikvideo (3), Marken & Unternehmen (4), Events & Foto (5, davon 1 „auf Anfrage“),
  Schnitt & Grading (7).

## 4. Ist-Zustand in der App (Konflikt mit dem Katalog)

Der bestehende Produktionsrechner rechnet mit einem **anderen, veralteten Modell**:

- iOS: `Skydown App/Models/ProductionCalculator/ProductionCalculatorModels.swift`,
  `ViewModels/ProductionCalculator/…`, `Views/ProductionCalculator/ProductionCalculatorView.swift`
- Android: `ui/model/ProductionCalculatorModels.kt`, `ui/viewmodel/ProductionCalculatorViewModel.kt`,
  `ui/screen/ProductionCalculatorSheet.kt`, Einstieg über `VideoHubScreen.kt`,
  Versand über `data/AppRequestSubmissionClient.kt`
- Backend: `functions/index.js` → `normalizeProductionConsultationQuote` /
  `normalizeProductionConsultationRequestPayload` (Kind `production_consultation`) und
  `formatProductionRequestNotification`

Dieses Modell kennt Kundensegmente mit **Tagessätzen (850 € Business / 490 € Privat)**,
Drehtage 1–10, Projektarten mit Basispreis und **bepreiste Extras**. Der Server rechnet daraus einen
„Budget-Richtwert“. **Das widerspricht dem freigegebenen Angebot**: Es gibt Paketpreise statt
Tagessätze, und Extras werden erst nach Abstimmung bepreist.

## 5. Zielbild für die App

**Einstieg (zwei Wege, wie im App-Katalogentwurf):**
1. **Dreh vor Ort**: „Ich brauche jemanden, der filmt.“ → Musikvideo · Marken & Unternehmen · Events & Foto
2. **Schnitt & Grading auf Distanz**: „Ich habe schon Material.“ → Schnitt & Grading

**Paketkarte:** Name · Preis mit „ab“ und Steuerkennzeichen · *Du bekommst* (`lieferung`) · *Umfang* ·
Korrekturen · Hinweis. „Was im Paket nicht enthalten ist“ aus `inJedemPaket` als aufklappbaren
Block anbieten, nicht als Kleingedrucktes verstecken.

**Anfrage (unverbindlich):**
- immer: Projekt / was entstehen soll, gewünschte fertige Fassungen, Termin
- Dreh vor Ort zusätzlich: Ort (PLZ), Beteiligte (Musikvideo: Anzahl Artists)
- Distanz zusätzlich: Rohminuten, Kamerazahl, optional Sichtungslink (**kein Datei-Upload**)
- Zusammenfassung mit Paketschnappschuss (id, name, preis, ab, steuer) → Absenden
- Erfolgsseite: „SKYDOWN bestätigt Umfang, Termin und Endpreis, bevor du verbindlich annimmst.“

**Backend (Vorschlag, mit Owner abstimmen):** neuen Kind `production_package_inquiry` einführen
oder `production_consultation` um `packageId` erweitern. Der Server validiert `packageId` gegen
eine **serverseitige Kopie** des Katalogs und speichert den Preis-Schnappschuss. Clientpreise
nicht vertrauen. Mail-Template auf Paket, Umfang und Anfragefelder umstellen, ohne Tagessatz und
ohne Budget-Richtwert. Bestehende Anfragen und deren Referenzen nicht migrieren oder löschen.

## 6. Harte Inhaltsregeln (aus dem Auftrag, gelten für jede UI-Copy)

- Preise sind **Entwurfs- und Orientierungspreise**, nie als verbindliche Endpreise darstellen.
  Nicht erhöhen, nicht rabattieren. Netto immer als **B2B** kennzeichnen, brutto bleibt brutto.
- **Keine** neuen Lieferfristen, Rechtepakete, Anzahlungen oder Zahlungsversprechen.
  Zusatzleistungen erst nach Abstimmung, **ohne Preis in der UI**.
- **Nicht behaupten**, dass eine Buchungs- oder Zahlungsfunktion live ist. Es ist eine Anfrage.
- Nur vereinbarte fertige Dateien, **keine Rohaufnahmen und keine Projektdateien**.
- Technik gehört zum Dreh, **kein Geräteverleih**. **Kein eigenes Studio**. Mietlocation,
  Anreise außerhalb des Bereichs und Drehfreigaben werden vor der Bestätigung geklärt.
- Musikvideo: Alle bestätigten Artists teilen sich den Drehblock. „2–3 Artists“ ist ein
  **Planungsbeispiel, keine Zusage**. Exporte je Artist, Formate, Drehorte und Settings separat.
- Multicam mit zwei aktiv geführten Kameras: **Personal vorab klären**, keine Crew versprechen.
  FPV (DJI Avata 2) nur als abgestimmte Option.
- **Hochzeit:** keine eigene Seite und kein eigener Screen, nur als Paket in der Events-&-Foto-Liste.
  Keine Hochzeitsreferenzen oder Kundenstimmen. Ringfoto nur als Stimmungsbild mit Credit
  „Symbolbild: Bruno Mattos / Pexels. Keine SKYDOWN-Referenz.“
- Marke heißt **SKYDOWN** (ohne „22“). Alte Kollabo-Marken nur in Original-Werkbildern.
- Kein Hinweis darauf, dass FX3/FX30 die ersten Kameras waren.
- Distanz: große Dateien erst **nach Annahme** über einen vereinbarten Transferweg.

## 7. Branding (für Screens übernehmen)

**Farben** (`04_DESIGN/BRAND_COLOR_SYSTEM.md`): Night Navy `#07131F`, Deep Steel `#102332`,
Steel Blue `#5F86A3`, Ice Blue `#8CB5D4`, Ice White `#E8F2FC`. Cyan `#5EEBFF` nur gezielt
(Fortschritt, Auswahlmarkierung), Magenta `#D45CFF` praktisch nie. Helle Fläche im Buch: `#EEF2F6`.

**Typografie:**
- Headlines und Preise: Bodoni Moda (OFL). Optische Größe passend zum Grad:
  opsz 11 unter 30 pt, 18 bis 60 pt, 36 darüber. Preisziffern immer opsz 11 / wght 600.
  **Bei hoher opsz verschwinden Haarstriche** („4“ wird zu „1“, „€“ zu „C“).
- Labels und Kicker: Barlow Condensed, Versalien, gesperrt (+14 %).
- Fließtext: Inter.
- Preisbaustein: kleines kursives „ab“ · Ziffern · darunter Steuerkennzeichen in Versalien.

**Logo:** Original-Scriptlogo (`skydown_white_transparent.png`). Freistehend, nie nachgebaut.
Weiß auf Dunkel, Night Navy auf Hell. Als Ecklogo unten rechts. Das Stadt-Emblem
(`SKYDOWN_SOLO_LOGO_V1.png`) dient Ton in Ton als Wasserzeichen auf hellen Flächen.

**Bildsprache:** Frame scharf vor dem eigenen, weichgezeichneten Licht („Ambient“), feines Korn,
kontrollierte Dunkelheit. Keine KI-Ersatzbilder für eigene Arbeiten.

## 8. Offen beim Owner (vor Livegang klären, nicht selbst entscheiden)

1. **Anzahlung 25 %** und 48-h-Reservierung aus `video-preise-de-entwurf…` stehen bewusst **nicht**
   im Buch. In der App nur nach ausdrücklicher Freigabe umsetzen.
2. Steuerstatus und Darstellung für Privatkunden (brutto) vs. B2B (netto) bestätigen.
3. Werte mit „–“ (Korrekturen bei Hochzeit, Foto, Interviewfilm) und „Event-Highlights“ ohne Preis.
4. Freigabe der **Fata-Morgana-Renderung** (stammt aus `LOGOANIMATION_ENTWURF`) und des
   **Motion-System-Footage** (Artist-Einverständnis, Werkzuordnung).
5. Bildzuordnung „Jeden Tag“ für die BTS-Frames, „Main Allstars Tape“; Look-Zuordnung bei
   C9332/C9207 (Clean Depth/Impact wurde aus der Benennung bei C9315 übernommen).
6. DIRECTA-Still hat nur 134 dpi. Für die Druckauflage einen Frame aus dem Master-Export ziehen.
7. Druck: RGB-PDF, kein PDF/X, kein Farbprofil geprüft. Andruck nötig.

## 9. Abnahmekriterien für die App-Umsetzung

- [ ] Alle 19 Pakete aus dem JSON sichtbar. Preis, „ab“, Steuerkennzeichen, Umfang, Lieferung,
      Korrekturen und Hinweis stimmen wortgleich mit dem JSON.
- [ ] Zwei Einstiege (vor Ort / Distanz). Hochzeit ohne eigenen Screen.
- [ ] Anfrageformular fragt pro Weg genau die Felder aus `anfrage` ab. Kein Datei-Upload.
- [ ] Server validiert die Paket-ID und speichert einen Preis-Schnappschuss. Kein Tagessatz-Budget mehr.
- [ ] Keine Copy verspricht Buchung, Zahlung, Frist, Rechte, Studio oder Crew.
- [ ] iOS und Android identisch in Inhalt und Reihenfolge. DE-Strings vollständig.
- [ ] Laut `AGENTS.md`: nur erlaubte statische Checks, keine Testsuites ohne Freigabe,
      kein Deploy, kein Push. `docs/modernization-execution-checklist.md` ehrlich nachführen.
