# Recherche → konkrete UX-Verbesserungen

Stand: 17.10.2026. Richtung: **Urban Cinema, Clear Control**. Eigene Arbeiten, Musik und Film
tragen den Charakter. Navigation, Kaufentscheidungen und Formulare bleiben vertraut und lesbar.
Kein behaupteter „2027-Standard“, keine Erfolgsgarantie durch ein Framework oder eine Studie.

## 1. Quellen und Aussagekraft

### A. Aktuelle empirische Forschung: Google / CHI 2026

[Bentley et al., Usability Hasn’t Peaked, CHI 2026](https://research.google/pubs/usability-hasnt-peaked-exploring-how-expressive-design-overcomes-the-usability-plateau/)
berichtet über 48 Teilnehmende und Aufgaben in zehn Apps. Gegenüber der vorherigen
Material-Ausführung wurden relevante Elemente im Mittel 33 % schneller fixiert und Aufgaben
20 % schneller erledigt. Bewertet wurde hier die öffentliche Autoren-/Abstractseite, nicht der
nicht zugängliche ACM-Volltext. Keine unabhängige Replikation oder Messung in SkyOS.

**Ableitung für uns:** Hierarchie, erkennbare Hauptaktionen und zusammengehörige Gruppen
priorisieren. Die genannten Prozentwerte sind keine Prognose für unsere Nutzer.

### B. Ergänzender Hersteller-Forschungsbericht

[Google Design: Better, Easier, Emotional UX](https://design.google/library/expressive-material-design-google-research)
beschreibt 46 Studien mit insgesamt über 18.000 Personen. Der Bericht warnt ausdrücklich vor
dem Verlust vertrauter Muster und entfernter Textlabels. Ein visuell ungewöhnlicher Playlist-
Entwurf sah interessant aus, wurde aber schlechter bedienbar. Herstellerbericht, kein einzelner
unabhängiger Versuch mit 18.000 identischen App-Aufgaben; Spitzenwerte nicht als Mittelwerte lesen.

**Ableitung:** Ausdruck über Akzente, Bildsprache und Gewichtung. Musiklisten, Größenwahl und
Checkout nicht in unbeschriftete Experimente verwandeln.

### C. Kontextabhängige Forschung außerhalb mobiler Musik-Apps

[Fang et al., Scientific Reports, 18.05.2026](https://www.nature.com/articles/s41598-026-51528-5)
untersucht digitale Museums-Homepages: Selbstbericht n=70, Eye-Tracking n=40. Große Bildflächen
zogen frühe Aufmerksamkeit auf sich; kurze Texte und minimalistische Layouts waren nicht
pauschal überlegen. Junge chinesische Zielgruppe und Museumsseiten: eingeschränkte Übertragbarkeit.
Die ausführliche indexierte Verlagsdarstellung war zugänglich, der direkte Seitenabruf scheiterte
am vorgeschalteten Cookie-Redirect. Kein Volltextreview behauptet.

**Ableitung:** Eigene Film-/Musikbilder sind sinnvoll; „alles maximal leer“ ist kein globales Rezept.
Kein neuer Autoplay-/Animationsmechanismus allein aufgrund dieser Studie.

### D. Apple: aktuelle Plattform-Empfehlungen, keine Wirksamkeitsstudie

[Motion](https://developer.apple.com/design/human-interface-guidelines/motion): kurze,
zweckgebundene Rückmeldungen; keine unnötige Bewegung bei häufigen Interaktionen, Alternativen
und Nutzereinstellungen beachten. Offizieller Markdown-Inhalt zusätzlich direkt gelesen, weil
der Web-Reader die Markdown-Links nicht darstellen konnte.

[Materials](https://developer.apple.com/design/human-interface-guidelines/materials): Liquid
Glass ist vor allem eine funktionale Navigations-/Kontrollebene, kein Material für jede Inhaltskarte.
Kein Grund, Produkttexte oder Preise hinter zusätzlichen Glasschichten zu verstecken.

### E. Zugänglichkeit und native Umsetzung

[W3C: Target Size](https://www.w3.org/WAI/WCAG22/Understanding/target-size-minimum.html)
beschreibt ein Web-Minimum von 24 CSS-Pixeln mit Ausnahmen. Das ist **nicht** gleichbedeutend
mit unserem nativen 44-Punkt-Bedienziel und keine WCAG-Zertifizierung der App.
[Animation from Interactions](https://www.w3.org/WAI/WCAG22/Understanding/animation-from-interactions.html)
begründet abschaltbare nicht notwendige Bewegung; dieses Kriterium ist Level AAA.

[Android: Material 3 in Compose](https://developer.android.com/develop/ui/compose/designsystems/material3)
beschreibt expressive Gestaltung innerhalb des vorhandenen nativen Systems; einzelne APIs
sind experimentell. Keine neue Abhängigkeit oder Android-API allein für einen Trend eingeführt.

## 2. Entscheidungen für die App

| Bereich | Entscheidung | Status dieses Durchgangs |
| --- | --- | --- |
| Home | Musik, Videos, Shop und Einstellungen vor längerer Leistungsbeschreibung | Im iOS-Quelltext umgesetzt |
| Navigation | Sichtbare Labels und unveränderte Ziele; kein verspieltes Icon-Ratespiel | Vorhandene Struktur erhalten |
| Gemeinsame Zielkarten | Eigene Datei und Tokens; Kontur/Icon bei erhöhtem Kontrast angepasst, deaktivierter Zustand sichtbar | Im iOS-Quelltext umgesetzt |
| Mikrofeedback | Bei Reduce Motion keine Druck-Skalierung oder Verschiebung; ruhige Opazitätsrückmeldung bleibt | Gemeinsamen Modifier korrigiert |
| Medien & Brand | Bestehende filmische Gestaltung behalten; keine zusätzlichen Videodateien oder Autoplay-Flächen | Kein Asset-/Cloud-Ausbau |
| Frameworks | SwiftUI/Compose weiterverwenden; kein Austausch aufgrund eines Designtrends | Bewusste Entscheidung |

Das Vorziehen der Navigation ist eine begründete **Produkthypothese**, keine bereits gemessene
Verbesserung. Die internen callbacks und Compliance-Sichtbarkeitsbedingungen bleiben erhalten.
Die vorgezogene Schnellnavigation erhält keinen Home-Reveal-Modifier mehr.

## 3. Codepflege dieses Blocks

- `SkydownDestinationCard` aus `SkydownPortalChip.swift` in eine eigene Komponentendatei verschoben.
- Darstellungsrollen in `SkydownDestinationTokens` gebündelt; bestehende Farb-/Abstandstokens wiederverwendet.
- Keine neuen Firebase-Aufrufe, Rollenänderungen oder Geschäftsdaten in UI-Komponenten.
- Komponenten in statischen Größen-/Infrastruktur-Guard aufgenommen.
- Bestehende kleine Portalchips bleiben erhalten; keine pauschale UI-Ersetzung über alle Screens.

## 4. Nachfolgende Umsetzung mit Abnahmekriterien

1. **Home & Navigation:** Musik/Video/Shop ohne vorgelagertes Aufklappen erreichbar; jeder Rückweg
   verständlich; keine Aktion während einer Dekorationsanimation blockiert.
2. **Musik/Artists/Videos:** vertraute Titelliste, klarer Abspielzustand, zusammenhängender
   Mini-/Vollplayer, verständlicher Embed-Fehler und Alternative; Such-/Filterzustand erhalten.
3. **Shop:** ausgewählte Farbe/Größe/Menge jederzeit erkennbar; Preis/Lieferzeit vor Kauf;
   gesperrte Varianten mit konkretem Grund; Checkoutabbruch ohne verlorene Auswahl.
4. **Chat:** Nachrichtenzustände und Wiederholung, Blockieren/Melden, Fokus/Keyboard und
   Accountwechsel prüfen; keine manipulativen Dringlichkeits- oder Endlosnutzungsmechanismen.
5. **Settings/Owner:** tatsächlichen System-/Serverzustand anzeigen; Ladezustand nicht als
   Ablehnung ausgeben; fehlgeschlagene Speicherung erkennbar; sensible Aktionen bestätigt.
6. **Appweit:** Hell/Dunkel, große Schrift, erhöhter Kontrast, Reduce Motion/Transparency,
   VoiceOver und kleine Displays durch Betreiber prüfen.

## 5. Nachweis und Grenzen

Statische Screen-/Settings-/Shop-Guards und Diff-Whitespace-Prüfung erfolgreich.
Signierter iOS-Debugbuild erfolgreich: `/tmp/skyos-research-home-quality-build-20261017.log`
(`BUILD SUCCEEDED`). Keine Funktions-,
Nutzer- oder Gerätests, keine gemessenen Kontrastquoten, keine Framerate-/Akku-Messung.
Keine Behauptung vollständiger Barrierefreiheit oder einer vollständigen App-Abnahme.
Keine Installation, Cloudveröffentlichung oder App-Store-Aktion in diesem Durchgang.
Android-Parität dieser Layoutänderung bleibt separat umzusetzen und zu kompilieren.
