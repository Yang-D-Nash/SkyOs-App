# Home neu komponieren: Skydown als begehbare Welt

Stand: 01.11.2026. Recherche und Umsetzungsvorschlag, keine fertige Oberfläche oder Abnahme.
Ergänzt den Gesamtumfang in `SKYDOWN_WHOLE_APP_DELIVERY_2026-11-01.md`; ersetzt ihn nicht.
Weiterhin lokal auf der SSD, ohne Installation, Push, Deployment oder neue Dienste.

## 1. Befund im vorhandenen Code

- iOS `HomeView.swift` kombiniert Opening/Hero, Mediencluster, aufklappbare Künstlerlinks, Chat-Einstieg, Utility-Zeile, Services und Produktivitätsbereich. Sichtbarkeit ist teilweise bedingt; nicht jeder Account sieht alles gleichzeitig.
- Android `HomeScreen.kt` bündelt Einstieg, Medien, Workspace und Footer in LazyColumn-Abschnitten. Wenige Lazy-Items bedeuten dabei nicht wenig Inhalt: ein Abschnitt enthält mehrere umfangreiche Unteransichten.
- Die Android-Datei umfasst derzeit 3.866 Zeilen, die iOS-Homewurzel 646. Das ist ein Wartbarkeitshinweis, kein gemessener Performancefehler.
- Musik-/Videoaktionen haben auf beiden Plattformen Navigationswege und einen Home-Scroll-Fallback. Diese Alternativen müssen beim Umbau ausdrücklich erhalten bzw. eindeutig aufgelöst werden; ein vorhandener Fallback beweist nicht, dass jede reale Sitzung ihn nutzt.
- Mehrere Einstiege bewerben dieselben Ziele. Lange Abfolge, wiederholte Angebote und gleich starke Flächen können die Hierarchie verwischen. Das ist eine aus dem Code abgeleitete Gestaltungsdiagnose, noch keine gemessene Nutzerstudie.
- Licht-, Press- und Zustandsbausteine sind vorhanden. Weitere Effekte allein lösen die Seitenstruktur nicht.

## 2. Recherche: gezielt kombinieren statt kopieren

| Referenz | Dokumentiertes Prinzip | Ableitung für Skydown | Nicht übernehmen |
| --- | --- | --- | --- |
| Netflix TV-Neugestaltung | Einfachere Orientierung, stärkere Inhaltspräsentation und zentraler persönlicher Zugang | Ein Werk führt den Einstieg; Kontext und nächster Schritt sind unmittelbar erkennbar | TV-Dichte, Fernbedienungsnavigation oder unbegrenzt viele Inhaltsreihen auf dem Handy |
| Spotify Home-Vorschauen, historische Referenz von 2023 | Unterschiedliche Medien erhalten eigene Entdeckungswege und Vorschauen | Musik und Film klar unterscheiden, mit gemeinsamem Künstler-/Werk-Kontext verbinden | Automatisch startender, endloser Vollbild-Feed |
| PlayStation Welcome Hub | Hintergrund und überschaubare Informationsmodule bilden einen persönlichen Einstieg | Eine zusammenhängende Bühne plus gezielte, relevante Statussignale | Komplexer Widget-Editor als neue Voraussetzung für eine brauchbare Home |
| Apple Motion | Kurzes, verständliches Feedback; Bewegung bleibt abbrechbar und unterstützt Orientierung | Übergänge verbinden Ursache und Wirkung; Berührung bleibt direkt | Lange Pflichtanimationen oder ein Effekt auf jedem wiederholten Handgriff |
| Apple Scroll Views | Unvorhersehbare gleichgerichtete verschachtelte Scrollbereiche vermeiden | Ein Hauptscrollbereich; horizontale Sammlung nur bei echtem Auswahlbedarf | Scroll-Hijacking, vertikale Unterfeeds oder versteckte Hauptziele |
| Android Compose Carousel | Unterschiedliche Karussellformen für visuelles Browsen | Begrenzte, manuell bedienbare Werk-/Piece-Auswahl mit sichtbarem Anschluss | Karussell für Navigation, Formulare, Preise oder wichtige Systemhinweise |

Quellen, am 01.11.2026 geprüft:

- [Netflix: neue TV-Oberfläche](https://www.netflix.com/tudum/articles/netflix-new-tv-layout)
- [Spotify: Home-Vorschauen, 2023](https://newsroom.spotify.com/2023-03-08/spotify-previews-clips-music-podcasts-audiobooks-home-feed/)
- [PlayStation: Welcome Hub](https://blog.playstation.com/2024/09/12/ps5-system-update-adds-welcome-hub-party-share-personalized-3d-audio-profiles-adaptive-controller-charging-and-more/)
- [Apple: Motion](https://developer.apple.com/design/human-interface-guidelines/motion)
- [Apple: Scroll Views](https://developer.apple.com/design/human-interface-guidelines/scroll-views)
- [Android: Compose Carousel](https://developer.android.com/develop/ui/compose/components/carousel)

Das sind überprüfbare Quellen und Gestaltungsmuster, keine Rangliste der besten Apps und kein belegbarer „2027-Standard“. Die konkrete Kombination, Maße und Priorisierung unten sind unsere Designentscheidungen.

## 3. Neue Dramaturgie: Eintritt → Entdecken → Handeln

### A. Eintritt: eine starke Szene

- Ein ausgewähltes eigenes Werk oder Motiv, kein Mosaik konkurrierender Plakate.
- Motiv geht über gezielte Masken in den Hintergrund über: keine zusätzliche rechteckige Posterkarte.
- Logo transparent und bewusst positioniert; nicht als Wasserzeichen hinter kleinem Fließtext.
- Ein kurzer Satz, Werktitel und genau eine führende Werkaktion. Zweite Aktion nur, wenn sie eine andere verständliche Absicht erfüllt.
- Medienaktion nennt ihren Inhalt: „Video ansehen“, „Song anhören“, „Kollektion entdecken“ statt mehrdeutigem „Öffnen“.
- Keine verpflichtende Einleitungsanimation und kein automatisch startender Ton.
- Richtwert für die Bühne: etwa eine halbe bis zwei Drittel der nutzbaren Bildschirmhöhe bei Standardschrift. Keine starre Begrenzung bei großer Schrift oder im Querformat.

### B. Orientierung: Hauptziele ohne Umweg

- Die bestehende Hauptnavigation bleibt maßgeblich. Kein zweites, konkurrierendes Tab-System auf Home.
- Im Home-Inhalt nur ergänzende, klar beschriftete Zugriffe, wenn sie eine echte Abkürzung darstellen. Musik, Film, Pieces und Studio müssen ohne langes Scrollen erreichbar sein.
- Chat erreichbar über die bestehende Navigation bzw. einen klaren Einstieg; ungelesener Status nur aus tatsächlichen Daten. Kein zweites Chat-Dashboard auf Home.
- Profileinstellungen, vollständige Künstler-/Social-Verzeichnisse und Betriebsdetails bleiben in ihren passenden Bereichen erreichbar, statt die öffentliche Erzählung auszudehnen.

### C. Entdecken: eine kuratierte Sammlung

- Eine kompakte Inhaltszone mit wenigen bewusst gewählten Werken, nicht je ein umfangreicher Home-Unterkatalog für jeden Medienbereich.
- Bei vielen Werken horizontale, manuelle Auswahl mit angeschnittenem Folgemotiv und „Alle ansehen“. Kein automatisches Weiterschalten.
- Werk, Artist, Video und Song werden über vorhandene kanonische IDs verbunden. Kein Matching allein nach gleichlautendem Künstlernamen.
- Ein vorhandener, verfügbarer Inhalt ist die Voraussetzung jeder Wiedergabeaktion. Entfernte Videos bekommen keine aktive Abspieltaste.
- Kein leerer Verkaufsblock ohne Aussage: geschlossener Shop erklärt den Zustand und bietet einen passenden Rückweg; kein fingierter Bestellstart.

### D. Persönlicher Bereich: relevant statt vollständig

- „Weitermachen“ nur bei echtem fortsetzbarem Zustand. Maximal eine kompakte Zeile im Ausgangszustand, mit explizitem Ziel.
- Aufgaben, Erinnerungen und Notizen bleiben vollständig nutzbar, öffnen ihre vorhandenen Arbeitsflächen aber gezielt. Keine drei langen Listen auf der öffentlichen Home.
- Owner erhält einen klaren Betriebszugang mit Briefing und Verwaltung, nicht mehrere große Verwaltungsblöcke im Kundenstrom.
- Laufende Aufgaben, Speicherfehler und unklare Bestellungen dürfen beim Komprimieren nicht verschwinden. Sichtbarer Status führt zum betroffenen Vorgang.

Richtwert: Standard-Home ungefähr zwei bis drei Bildschirmhöhen inklusive Bühne, nicht eine beliebig lange Sammlung. Das ist ein zu prüfendes Layoutziel, kein Gesetz und keine gemessene aktuelle Reduktion. Große Schrift darf die Seite verlängern.

## 4. Sichtbarer Qualitätssprung: Gestaltungssystem

- **Tiefe:** Hintergrundlicht, Motiv und bedienbare Ebene haben getrennte Aufgaben. Lesetext liegt auf einer kontraststabilen Ebene, nicht auf einem zufällig hellen Fotoausschnitt.
- **Farbe:** dunkle neutrale Grundfläche, motivbezogenes Hauptlicht, begrenzter Gegenakzent. Hellmodus erhält dieselbe Hierarchie mit eigenständigen Kontrastwerten. Kein flächiger Regenbogen als Ersatz für Art Direction.
- **Typografie:** wenige klare Stufen für Marke, Werk, Navigation und Hilfetext. Markentypografie auf kurzen Titeln, nicht auf langen Erklärungen oder Preis-/Formulartexten. Zeilenumbruch und große Schrift sind Teil der Komposition.
- **Material:** Glas gezielt für schwebende Bedienelemente, nicht als Hintergrund jeder Karte. Bei reduzierter Transparenz solide Ersatzfläche. Schatten begründen Ebenen, nicht zusätzliche Rahmen um alles.
- **Kontinuität:** Die Auswahl eines Werks nimmt Motivfarbe und Kontext in Musik, Artist oder Video mit. Rückkehr stellt Auswahl und Scrollposition wieder her, statt den Eintritt erneut abzuspielen.
- **Mikrointeraktionen:** unterschiedliche Signale für Navigation, Wiedergabe und Kauf. Press, Laden, Erfolg und Fehler sind semantische Zustände, keine gleich aussehenden pulsierenden Buttons.

Vorgeschlagene Startwerte für die Erprobung: Press 120–160 ms, Zustandswechsel 160–220 ms, größerer Kontextwechsel 240–320 ms. Keine Wartepflicht bis Animationsende. Reduce Motion reduziert Bewegung, ohne Information zu entfernen. Diese Werte sind eigene Ausgangspunkte, keine vorgeschriebenen Herstellerwerte.

## 5. Umsetzung in überprüfbaren Paketen

1. **Struktur festlegen:** tatsächliche Abschnitte und Callback-Ziele für Gast, Nutzer und Owner auf beiden Plattformen tabellieren. Jede Funktion bekommt einen eindeutigen Zielort. Noch nichts löschen, bevor der Ersatzweg existiert.
2. **Home sichtbar neu komponieren:** Bühne, Orientierung, eine Entdeckungszone und kompakter persönlicher Zugang. Zunächst mit vorhandenen Bildern und Daten. Vergleich gleicher Inhalte in Hell/Dunkel; keine neuen Dienste oder Mediendownloads.
3. **Ersten durchgängigen Weg vollenden:** Home → Musik → Artist → Video → zurück. Kontext, Auswahl, Wiedergabeverantwortung und Rückkehr prüfen. Erst wenn die Komposition stimmig ist, auf weitere Ziele übertragen.
4. **Pieces und Kommunikation anbinden:** Shopzustand, Variante/Warenkorb und Chat-Weitermachen als gezielte Zustiege. Kein neuer Checkout, keine neue Zustell- oder Zahlungsbehauptung.
5. **Bewegung und Material abstimmen:** vorhandene Motion-/Panel-Tokens wiederverwenden; benannte Szenenvarianten ergänzen. Keine parallelen Effektbibliotheken für denselben Zweck.
6. **Technik entflechten:** Android-Home aus der großen Datei in Szenen-, Entdeckungs-, Workspace- und Navigationsbausteine aufteilen. iOS analog nach Verantwortung gliedern, nicht blind nach Dateigröße. Plattformübergreifend gemeinsame Zustandsbedeutungen statt riesigem konfigurierbarem Universal-View.
7. **Abnahme dokumentieren:** gleiche Inhaltskonstellationen nebeneinander vergleichen; nicht nur erfolgreichen Build als Fortschritt verkaufen. Native Textmetriken dürfen abweichen, Hierarchie und Funktionen nicht.

Die ersten Liefergegenstände sind eine übersichtliche Zielstruktur und eine sichtbar andere Home-Komposition — nicht zehn weitere isolierte Schattenkorrekturen.

## 6. Konkrete Abnahmekriterien

- Erstansicht vermittelt Marke, ein Werk und die nächste Aktion, ohne Scrollpflicht zur grundlegenden Orientierung.
- Jeder bisherige Home-Funktionszugang bleibt erreichbar; kein versehentliches Verstecken von Studio, KI, Aufgaben oder Ownerwerkzeugen.
- Wiederholte Hauptaktionen werden zusammengeführt; Dienste sind nicht zugleich mehrfach als große Teaser und Utility-Aktionen präsent.
- Auch bei fehlendem Bild, leerem Katalog, gesperrtem Shop und Offlinezustand ergibt die Komposition Sinn. Fehler sind keine dekorativen Erfolgsszenen.
- Text und Preise bleiben im Hell-/Dunkelmodus, mit großer Schrift und erhöhtem Kontrast verständlich. Fokusreihenfolge folgt der sichtbaren Reihenfolge.
- Nur ein verantwortlicher aktiver Medienpfad; kein heimlicher Preview-Player hinter einem geöffneten Video.
- Rückwege und schnelles erneutes Antippen erzeugen keine zusätzliche Navigationsstufe oder verlorene Auswahl.
- Dekoration startet keine eigenen Netzwerkabrufe, dauerhaften Animationstimer oder pro Frame laufende Datenbankarbeit. Sichtbare Bilder erhalten passende Größenvarianten und nutzen den bestehenden Cache.
- Performanceziel: flüssiges Scrollen auf den unterstützten Geräten; Framezeiten, Speicher und Energie anschließend messen. Weder hohe FPS noch optische Gleichheit sind durch Kompilieren nachgewiesen.
- Lokale Builds und statische Grenzen bleiben Pflicht. Neue funktionale Zustandstests nur nach erneuter, passend eingegrenzter Zustimmung.

## 7. Bewusste Nichtziele

Kein Frameworkwechsel als Selbstzweck, keine zusätzliche kostenpflichtige Plattform, keine generierte Social-Personalisierung, keine manipulative Endlosschleife, keine künstliche Knappheit im Shop. Eine reichere technische Umsetzung darf komplexer sein; die Bedienung soll es nicht werden.

## 8. Lokaler Umsetzungsstand

Die neue Struktur ist auf beiden Plattformen im Quellcode umgesetzt und lokal kompiliert. Der Gesamtplan ist damit nicht vollständig abgenommen: native visuelle Gegenüberstellung, reale Interaktion, Performance und die gesamte App-Matrix bleiben offen.

| Bisheriger Zugang | Neuer Platz |
| --- | --- |
| Musik und eindeutig zugeordneter Artist | Hauptaktion und Artistzugang der Bildbühne |
| Film, Pieces und Studio | Kompakte Direktzugänge unmittelbar nach der Bühne |
| Songvorschau und aktuelles Video | Eine Medienzone mit expliziter Musik-/Videoauswahl und erhaltenem aktivem Musiktransport |
| Nutzerchat | Bestehender Chat-Einstieg und Toolbarzugang |
| Erinnerungen, Aufgaben, Notizen und Ownerbriefing | Aufklappbarer persönlicher Bereich; bei Fehler/Synchronisationspause/laufendem Briefing sichtbar |
| Services, Projektentwurf, Markengeschichte, Künstler-/Sociallinks | Optionaler Bereich „Welt & Projekte“ |
| Profil, Einstellungen, Anmeldung, Warenkorb, KI/Workflow | Vorhandene Sitzungstoolbar; keine neue konkurrierende Navigationsleiste |

Die Standard-Bildbühne nutzt jetzt eine breiteabhängige Mindesthöhe zwischen 320 und 440 Punkten statt 560. Große Schrift und lange echte Inhalte dürfen wachsen. Neue Labels sind in allen zehn Ressourcensprachen hinterlegt. Die Zusammenfassung zeigt keine unbelegten Null-Zähler beim Laden.

Prüfevidenz: lokale iOS-/Android-Kompilierung, Detekt und statische Struktur-/Grenzprüfungen. Keine neuen funktionalen Zustandstests, Installation, Git-Pushs oder Serveränderungen. Neue Strukturdateien: iOS `HomeComposition.swift`, Android `HomeCompositionSections.kt`; vorhandene featureeigene Player, Composer und Manager werden weiterverwendet.
