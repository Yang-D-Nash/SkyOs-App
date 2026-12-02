# Paket A: Referenzszenen und Hauptaktionen

05.11.2026. Quellbasierte Kernflow-Inventur, keine native Screenshot-/Funktionsabnahme.
Umfang: sichtbarer Konsumentenweg Arrival → Home → Musik → Künstler → Video.
Ownereditoren, komplette Kontoflows und sämtliche untergeordneten Dialogfelder sind nicht
Teil einer behaupteten Vollinventur. Gesamtauftrag im [Masterplan](skydown-experience-masterplan-2026-11-05.md).

## Quellen und Zustandsbesitz

| Szene | Native Quellen | Zustand/Transport außerhalb der Darstellung |
| --- | --- | --- |
| Einstieg | SkydownLaunchArrivalView/LaunchArrivalScreen, SkydownOpeningStage | Parentnavigation und optionale Intro-Callbacks; lokale Fotodekoration besitzt keinen Player |
| Home | HomeView/HomeScreen, HomeHero, HomeOpeningScene, HomeCinemaBackdrop | HomeViewModel, ScreenHeaderSettings, explizite Künstlerauflösung |
| Musik | MusicView/MusicScreen, MusicListeningStage, MusicFocusWork | MusicViewModel, ArtistPagesStore und gemeinsamer Preview-/Katalogkontext |
| Künstler | ArtistPageView/ArtistPageScreen, ArtistPageWorldHero | ArtistPageTracksViewModel bzw. ArtistMusicVideoCatalog, stabile Profil-/Katalogidentität |
| Video | VideoHubView/VideoHubScreen, Katalog-/Viewerbausteine | VideoHubViewModel, Videokatalogsnapshot und tatsächlicher Playerzustand |

Swiftquellen liegen unter `Skydown App/Views/`, Android unter `androidApp/.../ui/screen`
bzw. `ui/component`. Zustand und Adapter bleiben getrennt; keine zusätzliche Firebasequelle.

## Aktions- und Zustandsmatrix

| Szene / Hauptaktion | Tatsächliche Wirkung | Relevante Zustände / Schutz | Nächster Gestaltungsbedarf |
| --- | --- | --- | --- |
| Einstieg: Home öffnen | Parentcallback öffnet Home | native Druck-/Abbruchreaktion; keine Netzantwort nötig | Hauptweg ohne Erklärung erkennen, sofort verfügbar |
| Einstieg: Musik/Video/Shop direkt | bestehende Zielcallbacks | schmale Breite/große Schrift wechselt Reihe in Stapel | direkte Wege klar sekundär, nicht verstecken |
| Einstieg: Intro | vorhandener Replaycallback | optional, keine Voraussetzung für Start | Intro und OS-Launchscreen nicht als gleiche Fläche behandeln |
| Home: Motiv/Hauptaktion | vorhandenes openMusic; gezielter Artist nur bei eindeutiger Auflösung | fehlende/mehrdeutige Credits führen nicht zu erfundenem Profil | Motiv und Aktion als ein Auftakt, kein künstliches Ladefeedback |
| Home: Künstlerlink | separates onOpenArtistPage | nur bei vorhandenem eindeutigem Profil/Callback | sekundär zur Hauptaktion, mit Personenname |
| Home: andere Bereiche/Konto | bestehende kompakte Ziel-/Toolbaraktionen | Gast-/Kontokontext und vorhandene Availability | kein zweiter konkurrierender Hauptweg im Hero |
| Musik: Künstler suchen | lokaler Suchzustand/Katalogfilter | leer/kein Treffer, Auswahl und vorhandener Previewkontext | Suchraum ruhig, gerade laufende Hörprobe erkennbar |
| Musik: Artist wählen/erneut tippen | select/refocus im Feature; erneutes Tippen nicht pauschal gesperrt | aktuelle Auswahl, Laden/Fehler; kein Aliasprofil erfinden | Fokuswechsel spürbar ohne Neumount des ganzen Screens |
| Musik: Songtransport | tatsächlicher Previewcallback bzw. explizites Original extern | bereit, angefragt/wartet, spielt, pausiert, Fehler/Retry, keine Hörprobe | Pause/Weiterhören/Warten nicht wie identische Aktionen aussehen |
| Musik: Künstlerwelt öffnen | profilbezogener Navigationscallback | Route/Brand/Callback entscheidet Verfügbarkeit, nicht überall voraussetzen | lokales Vertiefen vor externem Providerlink priorisieren |
| Musik: Spotify/Original | expliziter externer Link; Preview vorher pausieren | URL-/Quelle/Availability, kein pauschaler Streamingstart | externe Wirkung verständlich markieren |
| Künstler: Songs/Videos | vorhandene Werkeauswahl und begrenzte Listen | lädt, Fehler/Retry, leer, Auswahl; Profilwechsel entwertet alten Kontext | Auswahlzustand und Inhaltswechsel als zusammengehörig zeigen |
| Künstler: Werk wählen | gültiger Song oder verknüpftes Video | stabile Identität statt bloßem Namen; entfernter Inhalt | klare Herkunft und Rückweg zum selben Werk |
| Künstler: Kontakt/Präsenz | vorhandene Social-/Kontaktlinks | nur vorhandene Links; externe Wirkung | seltene Aktionen nicht vor die Werke stellen |
| Video: Suche/Kategorie/Sektion | bestehende Such-/Filter-/Aufklappzustände | leer/kein Treffer, Laden/Fehler, Publisherdaten | aktuelle Einschränkung erkennbar, nicht mehrere redundante Picker |
| Video: auswählen/öffnen | gültiger Katalogeintrag an Viewer/Player | entfernt/nicht verfügbar, Auswahl/Sourcekontext | Thumbnail → Player statt plötzlichem Fremdraum |
| Video: Medienkontrollen | vorhandener tatsächlicher Player | wartet, spielt, pausiert, Fehler, Hintergrund | keine Fortschrittsanzeige ohne reale Playerdaten |
| Video: schließen/zurück | bestehende Dismiss-/Rückroute | Auswahl und verfügbare Position/Kontext erhalten | Rückkehr nicht als vollständigen Neustart inszenieren |

Die Zeilen belegen Quellverdrahtung und Zustandsanforderungen, nicht jeden ausgeführten
Fall auf beiden Geräten. Nebenfunktionen/Editoren, Providerfehler und Gesten haben eigene
Abnahmepunkte. Keine gesamte Plattformparität aus ähnlich benannten Komponenten ableiten.

## Konkrete Befunde und Prioritäten

1. **Behoben als lokaler B-Prototyp:** Arrival blendete bisher die gesamte Szene aus,
   einschließlich Text/Logo. Nur das Motiv soll die filmische Ankunft tragen; Orientierung
   darf nicht auf ihre Animation warten. Neuer gemeinsamer photo-only Baustein.
2. **Noch visuell offen:** Einstieg und Home haben unterschiedliche Motive und Leseflächen.
   Gemeinsame Bewegung alleine ist noch keine vollständige Art-Direction-Freigabe.
3. **C1 lokal umgesetzt, visuell offen:** Künstlernavigation und Providerweg jetzt vertikal
   getrennt, echte Song-Hauptaktion bleibt vorrangig; ohne Song führt der Künstlerweg.
   Unverfügbare Ziele werden nicht als aktive Route dargestellt. Vorhandene Playerzustände
   bleiben Featurebesitz. [Quell-/Buildbelege und offene native Fälle](music-scene-hierarchy-2026-11-05.md).
4. **C2 lokal umgesetzt, native Abnahme offen:** Film zuerst, Herkunftskünstler und
   benannter Capture-Rückweg; exakte Auswahl oberhalb der Pane behalten und markieren,
   auch für alternative Clips. Vorhandene Positionssicherung weiterverwendet und lokal
   mit verspäteten Antworten/Wiederöffnung geprüft. [Belege und Grenzen](artist-video-return-scene-2026-11-05.md).
   Versionsauswahl inzwischen zusätzlich in begrenzten3er-Seiten mit explizitem Auswahlrückweg;
   [gemeinsame Fenster-/Binding-/Saverbelege](related-video-window-2026-11-05.md).
   Lade-/Slow-/Fehlerdarstellung und kontogebundene Dialogidentität danach lokal angeglichen;
   [Status-/Sessionbelege und native Restabnahme](player-load-states-2026-11-05.md).
5. **D offen:** Gemeinsame Buttons haben ready/busy/unavailable; Erfolg/Fehler/Selection
   kommen aus Features. Kein erfundener generischer Buttonerfolg als Ersatz für Serverstatus.

## Geltungsstand Paket A

Fortschreibung06.11.: zusammenhängende Typografie-/Bildformatkorrektur im Referenzweg;
[quellbasierte Gestaltung und native Restabnahme](media-visual-hierarchy-2026-11-06.md).

Kernszenen, Hauptaktionen und benannte Quellen dokumentiert. Vollständige native
Bild-/Interaktionsinventur, alle Randdialoge und Vergleichsaufnahmen noch offen.
Keine pauschale „A vollständig abgenommen“-Markierung. Diese Matrix steuert jetzt B/C;
keine erneute appweite Dekorationsrunde parallel.
