# SKYDOWN · Angebotsbetrieb und Produktionsstandard

Dokumentationsstand: 21.12.2026 · Produktionskatalog im Repository: 19.12.2026

SKYDOWN produziert Filme und übernimmt Schnitt und Grading für angeliefertes Material.
Eine gute Anfrage macht klar, **was entstehen soll, was der Kunde bekommt und was vor der
Beauftragung noch geklärt werden muss**. Website und App machen das Angebot zugänglich;
das konkrete Angebot legt Auftrag, Umfang und Endpreis fest.

## 1. Welche Quelle wofür gilt

| Entscheidung | Maßgebliche Quelle |
| --- | --- |
| Marke, Positionierung, Produktions- und Freigabeprinzipien | Firmenmanifest und Angebotsfundament auf Yotta, unter `SKYDOWN PRODUCTIONS/11_FIRMENMANIFEST/` |
| Interne Preisbildung und Angebotsprüfung | `SKYDOWN_PREISKATALOG.md` auf Yotta; projektbezogene Kalkulation und Korrespondenz bleiben außerhalb des App-Repositories |
| Öffentliche Paketauswahl und serverseitiger Preisstand | [Versionsgebundener Serverkatalog](../functions/src/requests/production-packages.json); [iOS](../Skydown%20App/Models/ProductionCalculator/production-packages.json), [Android](../androidApp/src/main/assets/production-packages.json) und [Website](../site/produktion.html) bilden ihn ab |
| Vereinbarung mit einem bestimmten Kunden | Das freigegebene Angebot für diesen Auftrag; eine spätere Katalogänderung überschreibt es nicht |
| Nachweis einer veröffentlichten Fassung | Live-Website, konkrete Store-Builds und bereitgestelltes Backend getrennt prüfen; GitHub `main` ist der gemeinsame Quellstand, nicht die Auslieferungsbestätigung |

Der aktuelle App-/Web-Katalog umfasst **15 Videopakete: 9 vor Ort, 6 auf Distanz; 14 mit
Preisangabe und 1 auf Anfrage**. Die ältere Angebotsbuch-Übergabe zählt 19 Einträge;
Standesamt-Foto, Artist-Porträt, Brand/Team-Foto und Creator-Serie sind nicht Teil dieses
App-/Web-Katalogs. Fotoangebote und Serienpakete nicht aus dem internen Katalog übernehmen,
bevor die Veröffentlichung separat freigegeben wurde. Der Hochzeits-Highlightfilm bleibt
Teil des bestehenden Eventbereichs, ohne eigenen Buchungsweg.

## 2. Preis und Leistungsumfang verständlich darstellen

- **Dreh vor Ort:** Musikvideo, Werbung/Social Ads, Recruiting und Eventfilm. Drehort,
  Beteiligte und gewünschte Fassungen klären. Der Drehblock ist nicht die gesamte Arbeitszeit.
- **Schnitt & Grading:** Reels, Interviewfilm sowie Creator-/YouTube-Schnitt. Rohmaterialdauer
  über alle Kameras, Zahl der Kameras und gewünschte Endfassungen klären. Kein Datei-Upload in der
  Paketanfrage; Materialtransfer erfolgt über einen vereinbarten Weg nach Beauftragung.
- **Paket lesen:** „ab“ nur dort anzeigen, wo es hinterlegt ist; Brutto- und
  Netto-/B2B-Angaben nicht vermischen. „Auf Anfrage“ ist weder gratis noch ein Nullpreis.
  Eine nicht festgelegte Zahl an Korrekturen wird im konkreten Angebot geklärt.
- **Leistung von Voraussetzungen trennen:** Endfassungen, Anzahl, Format, Umfang und
  Korrekturrunden benennen. Keine Rohaufnahmen oder Projektdateien im Standardumfang.
  Technik ist Teil der vereinbarten Produktion, kein Geräteverleih. Mietlocation, Anreise,
  Personal, zusätzliche Fassungen, Drohne und Nutzungsrechte nur wie tatsächlich abgestimmt ausweisen.
- **Musikvideo Essentials:** Die eine vereinbarte Hauptfassung kann eine Hook, einen Part,
  mehrere Parts in einem Clip oder ein vollständiges Musikvideo sein. Alle vereinbarten Artists
  nutzen denselben Drehblock. Ein Hauptclip ist nicht automatisch ein Export pro Artist oder Format.

Kein Kanal verspricht mit einer Anfrage eine Buchung, Anzahlung, Zahlung, garantierte Frist
oder pauschale Nutzungsrechte. Gesamtbetrag, Angebotsbasis und zutreffende Steuerbehandlung
vor Versand eines individuellen Angebots bestätigen; keine Steuerwerte aus Preisbeispielen ableiten.

## 3. Vom Kontakt zum nachvollziehbaren Angebot

1. **Eingang erfassen:** Quelle, Anfragereferenz, Paket/Katalogstand, Terminwunsch,
   Kontaktkanal und offene Rückfragen im geschützten Projektvorgang erfassen.
2. **Umfang festziehen:** Zielgruppe und Einsatz, Lieferfassungen, Drehzeit inklusive Auf-/Abbau,
   Lage und Anreise, Rohmaterial, Korrekturen und Zuständigkeiten abstimmen. Welche Freigaben, Rechte
   oder Zusatzleistungen offen sind, ausdrücklich notieren.
3. **Intern kalkulieren:** Planung und Abstimmung, Dreh, Sichtung, Schnitt, Grading,
   vereinbarte Tonbearbeitung, Korrekturen, Export und Übergabe getrennt ansetzen. Technik,
   Reise, Personal, Fremdkosten und Puffer nachvollziehbar zuordnen; enthaltene Technik
   nicht doppelt berechnen. Dauer am Set und gesamte Produktionszeit getrennt behandeln.
4. **Angebot versenden:** Nur den abgestimmten Lieferumfang, Ausschlüsse, Gesamtbetrag,
   Preisbasis und projektspezifische Bedingungen an den Kunden geben. Fassung, Datum und
   Versand im privaten Vorgang vermerken.
5. **Status getrennt führen:** Kontakt → Anfrage → Angebot versendet → angenommen → Produktion
   → Abnahme → Übergabe. Nur tatsächlich belegte Schritte markieren. „Versendet“ ist weder
   „angenommen“ noch „bezahlt“. Bestehende Kundenkontakte und bereits kommunizierte Preise
   bleiben projektbezogene Historie, keine neue öffentliche Preisliste.

## 4. Produktionsqualität messbar machen

| Phase | Mindestprüfung vor dem nächsten Schritt |
| --- | --- |
| Planung | Pro bestellter Fassung: Plattform, Länge, Seitenverhältnis, Format, Ziel und Freigabeperson. Bei Dreh: Location, Zugang, Zuständigkeiten, Setup und Plan B. |
| Aufnahme | Bildschärfe, Belichtung, Hauttöne, LED-Flackern, Aufnahmepegel, sichere Bildränder und Datensicherung prüfen. Multicam-Besetzung und FPV nur bei geklärter Machbarkeit und Freigabe einplanen. |
| Schnitt | Bei Musik den vereinbarten Audio-Master als Timing-Referenz nutzen; Lippen- und Beat-Sync, Kapitel, Bildanschlüsse und Einzelbildfehler prüfen. Hochkant und Querformat nach vereinbartem Ausschnitt beurteilen. |
| Farbe und Ton | Eingangsprofil, Zielmedium und konsistenten Look prüfen. Hauttöne, Schattenzeichnung, Clipping und ungewollte doppelte Transformationen kontrollieren; Dialog/Übergänge abhören, Lautheit und Spitzen messen. |
| Abnahme und Export | Fassungen und Versionen gegen das Angebot abgleichen. Jedes finale Exportfile vollständig abspielen: Bild, Ton, Untertitel, Auflösung, Seitenverhältnis, sichere Ränder und sauberes Ende. Übergabe und Freigabe dokumentieren. |

Für kreative Revisionen gilt der Qualitätsratchet aus dem Fundament: Dieselben
Frames bzw. Timecodes gegen den letzten geprüften Stand vergleichen. Die beauftragte Änderung
muss wirken, ohne Synchronität, Lesbarkeit, Detail oder Ton zu verschlechtern.
Eigene Referenzen nur mit belegbarer Mitwirkung und freigegebenem Einsatz zeigen;
Symbolbilder nicht als SKYDOWN-Kundenarbeit ausgeben.

## 5. Anfrage und Freigabe pro Kanal

- **Website:** Der Paketdialog bereitet einen E-Mail-Entwurf vor. Erst wenn der Nutzer
  in seiner Mail-App versendet, wird eine E-Mail abgeschickt. Es gibt keine serverseitige
  Anfragereferenz durch bloßes Öffnen der Website. [Produktionsseite](https://www.skydown.de/produktion)
- **App-Quellstand:** Die native Anfrage setzt ein Konto mit bestätigter E-Mail voraus.
  Der Client sendet Paket-ID, Katalogversion, Vorgangs-ID und die fünf Felder des Pfads.
  Der Server prüft Paket und Version und speichert den bestätigten Preis- und Leistungsstand.
  Eine zurückgegebene Referenz bestätigt die Speicherung, nicht die Mailzustellung, Buchung oder Zahlung.
  Die optionale Store-Prüfung ist eine getrennte Freigabeanforderung.
- **Nativer Anzeigetext:** Der [Sprachvertrag](../shared/contracts/production-package-copy.json)
  enthält zehn Fassungen von Katalog bis Speicherung, getrennt von Preisen und Paket-IDs.
  Beide App-Assets müssen dieselbe Kopie enthalten. Der Test prüft fehlende Schlüssel,
  Platzhalter und den unveränderten Fingerabdruck des fachlichen Katalogs. Öffentliche
  Website und Betreiber-Mail werden dadurch nicht übersetzt.
- **Änderung und Abnahme:** Owner entscheidet über Preise und Umfang. Serverkatalog, beide
  App-Kopien und Website gemeinsam abgleichen. Bestehende Anfragen nicht umpreisen.
  [Release- und Plattformabgleich](skydown-platform-sync.md) separat führen.

```sh
node scripts/sync_website_packages.mjs
node scripts/check_skydown_commerce_return.mjs
node scripts/check_skydown_package_link_contract.mjs
node scripts/check_production_package_localization.mjs
```

Diese Checks prüfen Daten- und Quellcode-Konsistenz. Sie ersetzen keine Prüfung eines
konkreten Angebots, keinen Versandnachweis und keine Store- oder Backendfreigabe.
