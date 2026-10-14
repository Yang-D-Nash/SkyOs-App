# KI-Einstieg: visuelle QM-Iteration

Stand: 13. Oktober 2026. Nur lokale Appänderungen, keine Veröffentlichung und kein bezahlter Modellaufruf.

## Gefunden und korrigiert

1. Der schwebende Composer überlagerte Vorschläge. Ein Tipp auf ein Bedienelement konnte dadurch einen darunterliegenden Vorschlag treffen. iOS nutzt jetzt einen echten Safe-Area-Inset mit deckendem Hintergrund; Android die Scaffold-Bottom-Bar mit Keyboard-/Navigations-Inset.
2. Der Kopfbereich verbrauchte unnötig viel Platz. Auf iOS sind Membership-/Rechtshinweise einklappbar; Automation bleibt als zugängliche Icon-Aktion erreichbar.
3. Der beschriftete Zurück-Button wurde im iOS-Toolbar-Chrome abgeschnitten. Er ist jetzt eine native Icon-Aktion mit expliziter zugänglicher Beschriftung.

## Nachweise und Grenzen

Der isolierte iPhone-UI-Test prüft sichtbaren Composer, passenden Vorschlagsentwurf ohne Absenden und Erreichbarkeit des erweiterten Composers. Der erste Lauf scheiterte an der alten Überlagerung; nach der Layoutkorrektur ist der Test erfolgreich. Screenshot des korrigierten Light-Layouts direkt geprüft und unter `screenshots/qm/modernization-ai-2026-10-13-light.png` gesichert. Dieser Screenshot entstand vor der letzten Zurück-Button-Korrektur.

Android-Layoutänderung kompiliert; die drei Kontext-Unit-Tests sind erfolgreich. Das ist kein Ersatz für einen Android-UI-Test auf einem Emulator oder Gerät.

Dark Mode mit `accessibility-large` ist ebenfalls als UI-Test erfolgreich. Der erste große-Schrift-Lauf zeigte schwachen Kontrast im ausgewählten Tab und einen Test-Tipp auf einen verdeckten Vorschlag. Die dunkle Akzent-Beschriftung ist jetzt kontrastierend, die Kopfsektion verzichtet bei Accessibility-Schriftgrößen auf zusätzliche Untertitel, und der Test scrollt den Vorschlag explizit sichtbar oberhalb des Composers. Der Composer nutzt nun einen vollständig deckenden Hintergrund. Auch die gemeinsame iOS-Primary-Button-Beschriftung nutzt im Dark Mode dunkle Schrift auf dem hellen Markenakzent.

Light/Normal-Test erfolgreich; Dark/Accessibility-Large-Testfall und Suite erfolgreich. Ergebnisexportierung abgeschlossen, korrigierten Dark-Screenshot direkt geprüft und als `screenshots/qm/modernization-ai-2026-10-13-dark-large.png` gesichert. Simulator anschließend auf Light Mode und Standardschrift (`large`) gesetzt.

Der erweiterte Composer blendet die Tastatur jetzt nicht mehr per verzögertem Auto-Fokus während seiner Öffnungsanimation ein. Ein erneuter UI-Test bestätigt die erreichbaren Einstellungen und die zunächst ausgeblendete Tastatur; die bisherige Warnung zu einer ungültigen Frame-Dimension ist in diesem Reproduktionslauf nicht mehr aufgetreten. Das ersetzt keinen Test des manuellen Keyboard-Flows auf allen unterstützten Betriebssystemen.

Kleine Geräte, iPad, deutsche Screenshots, vollständiger Keyboard-Flow, VoiceOver/TalkBack und echte Streamingtests sind noch offen. Kein pauschales Urteil, dass die gesamte App bereits modernisiert oder barrierefrei ist.

## Musik: Künstlerkarten und Suche

Die Künstlerkarten haben getrennte Aktionen für die interne Künstlerseite und Spotify. Auf Android ist die umgebende Karte nicht mehr zusätzlich klickbar; der Navigationstest adressiert die tatsächliche Hauptaktion. Lange Künstlernamen und Aktionsbeschriftungen dürfen umbrechen. iOS ergänzt eine neutrale Künstler-Iconfläche, keine erfundenen Künstlerfotos. Beschriftungen sind deutsch/englisch lokalisiert.

Android: Kompilierung einschließlich Instrumentierungstests erfolgreich; alle acht lokalen Unit-Tests erfolgreich. Instrumentierungstests sind nicht ausgeführt, da kein Android-Gerät angeschlossen ist. Die aktualisierten Karten benötigen weiterhin visuelle Prüfung auf beiden Plattformen, insbesondere mit großer Schrift. Der Suchtest allein bestätigt keine vollständige Künstlerseiten-Navigation oder externe Spotify-Wiedergabe.

iOS: erneuter Simulator-UI-Test `testMusicArtistSearchShowsEmptyStateAndRestoresCatalog` nach den Kartenänderungen erfolgreich (13. Oktober 2026). Er prüft den Einstieg in den Katalog, die leere Suchanzeige und die Rückkehr zum Künstlerbestand nach Löschen der Suchanfrage.

## Künstlerseiten-Navigation (14. Oktober 2026)

Der neue iOS-UI-Test öffnet JANNO über die Hauptaktion und schließt die Künstlerseite wieder zum Katalog. Erster Lauf erfolgreich; beide Screenshot-Anhänge direkt geprüft. Android prüft nun ebenfalls die Zielseite und Rücknavigation statt nur den weiterhin vorhandenen Katalog; diese Tests kompilieren, sind aber nicht auf einem Gerät ausgeführt. Alle acht Android-Unit-Tests weiterhin erfolgreich.

Die iOS-Künstlerseite nutzt einen kompakten Icon-Button mit zugänglicher Beschriftung und 44-pt-Mindestfläche; Android eine 48-dp-Zurück-Aktion. Der Screenshot zeigte außerdem einen abgeschnittenen beschrifteten Zurück-Button im iOS-Musikkatalog, der ebenfalls durch eine native Icon-Aktion ersetzt wurde.

Erneuter Navigationstest nach der Katalog-Toolbar-Korrektur erfolgreich. Korrigierten Katalog-Screenshot direkt geprüft: keine abgeschnittene Zurück-Beschriftung mehr. Screenshots unter `screenshots/qm/modernization-music-2026-10-14-light.png` und `screenshots/qm/modernization-artist-2026-10-14-light.png` gesichert.

Offen aus der visuellen Prüfung: Die Künstlerseite zeigt bei fehlenden Bildern redundante große Platzhalterflächen; mehrere Texte bleiben trotz englischer App-Sprache deutsch. Diese Befunde sind nicht durch den erfolgreichen Navigationstest erledigt. Tests starten keine Preview-Wiedergabe und führen keine Bearbeitung/Speicherung aus.

### Folgende Layoutkorrektur

iOS und Android zeigen die zusätzliche Hero-Medienfläche nur noch bei vorhandenem Hero-Video. Das Bild ist bereits im primären Hero enthalten und wird darunter nicht erneut als großes Bild oder Gradient gerendert. iOS zeigt Biografie-Text nur bei tatsächlichem Inhalt; Android reicht eine fehlende Biografie als `nil`-Äquivalent statt als Platzhaltertext an die Hero-Komponente. Die Editorfelder bleiben unverändert erreichbar.

Profil-Fallbacks sowie iOS-Spotlight-Unterzeile und Entdecken-Text sind deutsch/englisch lokalisiert. Dies ist keine vollständige Übersetzung der Künstlerseite: Status-, Editor- und weitere Kartentexte benötigen noch einen eigenen Durchgang. Android-Build inklusive Testkompilierung und acht Unit-Tests erfolgreich; iOS-Lokalisierungsdateien syntaktisch gültig.

Erneuter iOS-Navigationstest erfolgreich, Screenshot direkt geprüft und unter `screenshots/qm/modernization-artist-2026-10-14-clean.png` gesichert. Die doppelte Gradientfläche und fehlende-Biografie-Meldung sind verschwunden; Spotlight steht deutlich früher im Inhalt. Weiterer Befund: Der Mini-Player zeigt bereits ohne gestartete Wiedergabe „Now Playing“, und die Statuszeile zählt nur die drei Top-Tracks statt des gesamten Katalogs. Beide Punkte bleiben offen; große Schrift, echte Hero-Videos und Android-Screenshots sind noch nicht geprüft.

### Wiedergabestatus und Kataloganzahl

Der Mini-Player nutzt auf beiden Plattformen nicht mehr den Spotlight-Song als Fallback. Er erscheint nur bei einem vom vorhandenen Player gesetzten aktuellen Track und verschwindet bei geschlossenem/gestopptem Player. iOS zählt in der Statuszeile alle geladenen Tracks statt nur der ersten drei; Android nutzte dort bereits `tracks.size`.

Der erweiterte iPhone-Navigationstest bestätigt nach dem Öffnen: kein „Now Playing“ und sechs Songs für den geladenen JANNO-Katalog. Erster Lauf erfolgreich. Android-Build/Testkompilierung und acht Unit-Tests erfolgreich. Das bestätigt keine tatsächliche Audioausgabe oder Behandlung von Netzwerk-/Decoderfehlern: Der bestehende Player setzt seine Track-ID bereits beim Startauftrag, bevor echte Audiowiedergabe bestätigt ist. Eine separate Player-Zustandsüberarbeitung bleibt erforderlich.

### Player-Rückmeldungen

Der iOS-Audiomanager beobachtet nun `AVPlayer.timeControlStatus` und den Item-Status; asynchrone Rückmeldungen eines ersetzten Players werden über dessen Identität verworfen. Stoppen invalidiert beide Beobachtungen und setzt den Zustand zurück. Die Künstler-Mini-Bar nutzt den bestätigten Wiedergabestatus statt der angeforderten Track-ID für ihre Aktivitätsanzeige. Item-Fehler zeigen einen lokalisierten Fehlerhinweis und erlauben einen neuen Startversuch.

Android nutzt `Player.Listener.onIsPlayingChanged` und `onPlayerError`. Der Mini-Player unterscheidet Wiedergabe, Warten und Fehler; nach einem Fehler ruft die Play-Aktion erneut `prepare` und `play` auf. Listener werden beim Verlassen entfernt. Android-Build/Testkompilierung und acht Unit-Tests erfolgreich. Diese Tests prüfen bislang nicht die neuen Player-Events; echte Audioausgabe, Buffering, Decoderfehler und Wiederholungsversuche benötigen separate Gerätetests. Der Wartezustand trennt noch nicht Pause, Unterbrechung und Buffering.

Technische Grundlagen: [Apple timeControlStatus](https://developer.apple.com/documentation/avfoundation/avplayer/timecontrolstatus-swift.property), [Media3 Player events](https://developer.android.com/media/media3/exoplayer/listening-to-player-events).

iOS-Build und bestehender Künstler-Navigationstest nach der Player-Anpassung erfolgreich. Der Test bestätigt weiterhin keine aktive Wiedergabe beim Seitenaufruf und die vollständige Kataloganzahl, löst aber keinen Audio-Start oder Fehler aus.

## Video: Ladefehler statt falschem Leerzustand

Die Videobibliothek unterscheidet nun Laden, Fehler und erfolgreich geladenen leeren Katalog. Zuvor wurden Beobachtungsfehler insbesondere für Gäste als leerer Katalog dargestellt. Beide Plattformen bieten im Fehlerzustand eine lokalisierte Wiederholen-Aktion, die den alten Listener beendet und neu startet. Eine Beobachtungs-ID beziehungsweise Generation verwirft verspätete Rückmeldungen alter Versuche. Das verändert keine Daten und startet keine Videowiedergabe.

Android-Build einschließlich Instrumentierungstest-Kompilierung und acht bestehende Unit-Tests erfolgreich. Diese Android-Tests decken den neuen Ladefehlerpfad nicht separat ab. iOS erhält einen isolierten Service-Test für Fehler, Wiederholung, Listener-Abbruch, ignorierte alte Rückmeldung und erfolgreichen leeren Katalog. Visuelle Prüfung des Video-Fehlerzustands sowie echte YouTube-/Netzwerkprüfungen sind noch offen; der eigentliche Video-Player wurde in diesem Durchgang nicht modernisiert.

Der isolierte iOS-Test `VideoLibraryLoadStateTests.failureIsDistinctFromEmptyAndRetryRecovers` ist erfolgreich; iOS-Build ebenfalls erfolgreich. Keine Produktionsdaten oder Wiedergabe im Test verwendet.

### Sichtbarkeit im normalen Video-Einstieg

Die bisherige Fehleranzeige lag nur in der Bibliothek des Admin-Editors. iOS und Android zeigen den Fehler mit Wiederholen-Aktion nun auch im normalen Video-Einstieg. iOS unterdrückt während eines Ladefehlers die irreführende Meldung, dass noch kein Fokus-Video veröffentlicht sei; Android ersetzt in diesem Fall die gesamte leere Playerkarte durch den Fehlerzustand.

Für iOS gibt es einen ausschließlich in DEBUG aktiven UI-Testfall (`-ui_test_video_load_error`): erster lokaler Ladeversuch fehlerhaft, Wiederholung erfolgreich leer. In diesem Modus werden Video-/Konfigurationsbeobachter nicht bei Firebase registriert. Der erste UI-Testlauf fand eine überschreibende Container-Accessibility-ID; sie wurde entfernt, sodass der Wiederholen-Button seine eigene Kennzeichnung behält. Android-Build/Testkompilierung und acht bestehende Unit-Tests erfolgreich; der neue Android-Fehler-Einstieg ist noch nicht auf einem Gerät getestet.

Der korrigierte iPhone-UI-Test ist erfolgreich: Fehleraktion im normalen Einstieg erreichbar, nach Tippen auf Wiederholen verschwindet sie. Screenshot direkt geprüft und unter `screenshots/qm/modernization-video-error-2026-10-14-light.png` gesichert. Weitere visuelle Befunde: Der Produktionsrechner steht vor dem eigentlichen Player/Fehlerhinweis, Hero-Texte werden abgeschnitten, der Rechner ist trotz englischer App-Sprache deutsch, und der Fehlerzustand zeigt noch einen unpassenden allgemeinen Player-Hinweis. Diese Layout-/Textpunkte bleiben offen. Der Test bestätigt weder Firebase-Verbindungsfehler noch YouTube-Wiedergabe.

### Video vor Produktionsangeboten

Auf beiden Plattformen steht Player/Fehlerbehebung jetzt vor dem Produktionsrechner. Der allgemeine iOS-Player-Hinweis erscheint nur bei ausgewähltem Video und ohne Ladefehler. Standard-Hero-Texte sind auf Deutsch und Englisch kürzer und inhaltlich auf Clips ausgerichtet; individuell gepflegte Hero-Texte bleiben unverändert. Android-Build/Testkompilierung und acht Unit-Tests erfolgreich. Der iPhone-UI-Test prüft zusätzlich die vertikale Reihenfolge von Fehleraktion und Rechner. Die Lokalisierung des Produktionsrechners und benutzerdefinierte überlange Header sind weiterhin offen.

Erweiterter iPhone-UI-Test erfolgreich. Screenshot direkt geprüft und unter `screenshots/qm/modernization-video-priority-2026-10-14-light.png` gesichert: Standard-Hero-Texte ohne Auslassung, Fehleraktion vor Rechner, kein allgemeiner Player-Hinweis im Fehlerpanel. Der Kontrast der deaktivierten Video-Aktion im Hero sowie des Links-Metatexts ist weiterhin schwach; keine allgemeine visuelle Freigabe.

### iOS-Hero-Kontrast und Rechner-Einstieg

Die Video-Hero-Aktion verwendet nun wie Equipment/Kollaborationen einen deckenden Badge-Hintergrund statt eines schwachen transparenten Akzents. Der Links-Metatext nutzt bei konfiguriertem Hintergrundfoto Weiß mit Schatten. Der Produktionsrechner-Einstieg ist deutsch/englisch lokalisiert: Überschrift, Beschreibung, Mindestpreis-Präfix, Mehrwertsteuer-Beschriftung und Schrittzahl. Preise und Steuerwert kommen unverändert aus dem bestehenden Katalog; keine Prüfung ihrer wirtschaftlichen oder steuerrechtlichen Richtigkeit. Der Rechner selbst und weitere Sprachen sind weiterhin nicht durchgehend lokalisiert. Android ist in diesem Durchgang unverändert.

iPhone-UI-Test inklusive englischer Rechner-Überschrift und Wiederholen-Aktion erfolgreich. Screenshot direkt geprüft und unter `screenshots/qm/modernization-video-contrast-2026-10-14-light.png` gesichert: alle drei Hero-Aktionen deutlich lesbar, Links-Text sichtbar, Rechner-Einstieg auf Englisch. Kein gemessener WCAG-Kontrastnachweis; Dark Mode und große Schrift sind für diese Änderungen noch offen.

### Dark Mode / Accessibility Large

Der iPhone-Test wurde mit `dark` und `accessibility-large` wiederholt. Die ersten beiden Läufe scheiterten an der Prüfung der gesamten klickbaren Rechnerfläche: ihre gemeldete Accessibility-Grenze lag über dem sichtbaren Titel. Ein Lauf hing anschließend im Xcode-Ergebnisabschluss und wurde beendet; sein Bundle blieb unvollständig. Die Prüfung vergleicht nun die sichtbare Rechnerüberschrift mit der Wiederholen-Aktion, statt die komplette Klickfläche als sichtbaren Inhalt zu interpretieren. Screenshot wird vor dieser Prüfung gesichert.

Die Budgetkarte stapelt bei Accessibility-Schriftgrößen Hauptinhalt/Aktionspfeil und die drei Budgetinformationen vertikal; normale Schrift behält die horizontale Anordnung. Der abschließende UI-Test ist erfolgreich, Screenshot direkt geprüft und unter `screenshots/qm/modernization-video-dark-large-2026-10-14.png` gesichert: Fehlertext/Retry lesbar, sichtbare Budgetüberschrift darunter, keine Überlagerung dieser Texte. Das ist kein vollständiger Test aller Budgetinformationen; diese liegen unterhalb des Screenshot-Ausschnitts.

Weiterhin klar sichtbar: Hero-Untertitel und Detail werden bei großer Schrift abgeschnitten. Die horizontale Aktionsleiste benötigt Scrollen für weitere Aktionen. Keine pauschale Großschrift-/Barrierefreiheitsfreigabe. Simulator anschließend auf Light Mode und Standardschrift (`large`) zurückgesetzt. Android unverändert und hier nicht visuell geprüft.

### Mehrzeilige Hero-Texte bei Accessibility-Schrift

Die gemeinsame iOS-Komponente `BrandHeroSurface` hebt bei Accessibility-Schriftgrößen die Begrenzung von Untertitel und Detail auf eine beziehungsweise zwei Zeilen auf und lässt beide vertikal wachsen. Die bisherigen Grenzen bleiben für normale Schrift erhalten. Dies betrifft auch andere iOS-Bereiche, die dieselbe Komponente verwenden; deren visuelle Regressionstests stehen noch aus.

Der erste neue Testlauf scheiterte an der Textabfrage: Der antippbare Hero meldet seine Texte als Buttons, nicht als reine StaticTexts. Die Abfrage nutzt jetzt das Elementlabel unabhängig vom Typ. Dark/Accessibility-Large und Light/Normal sind anschließend im Video-UI-Test erfolgreich. Dark-Screenshot direkt geprüft und als `screenshots/qm/modernization-video-hero-wrap-2026-10-14-dark-large.png` gesichert: vollständiger Untertitel und Detail ohne Auslassung; Fehlerhinweis/Retry weiterhin sichtbar und erreichbar. Aktionsleiste bleibt horizontal scrollbar. Simulator auf Light/Normal zurückgestellt. Keine Veröffentlichung; Android unverändert.

### Regression Home / Musik

Home→Shop und Musikkatalog→JANNO→Zurück sind im Dark Mode mit Accessibility-Large als iPhone-UI-Tests erfolgreich. Screenshots direkt geprüft und als `modernization-home-2026-10-14-dark-large.png`, `modernization-music-2026-10-14-dark-large.png` und `modernization-artist-2026-10-14-dark-large.png` unter `screenshots/qm` gesichert. Die sichtbaren Hero-Texte umbrechen vollständig, Künstleraktionen ebenfalls. Der Home-Video-Link auf dem Foto bleibt kontrastarm. Die Musiksuche zeigt im Screenshot einen leeren Suchleistenbereich; ihre Nutzbarkeit mit großer Schrift benötigt einen eigenen Test.

Der Musikkatalog hatte fest deutsche Standard-Hero-Texte trotz englischer App-Sprache. Diese Fallbacks sind auf iOS/Android jetzt deutsch/englisch lokalisiert; individuell gepflegte Header werden nicht überschrieben. Erneuter iPhone-Künstler-Navigationstest erfolgreich, korrigierten englischen Großschrift-Screenshot direkt geprüft und als `screenshots/qm/modernization-music-localized-2026-10-14-dark-large.png` gesichert. Android-Build/Testkompilierung und acht Unit-Tests erfolgreich. Simulator auf Light/Normal zurückgestellt. Weitere gemeinsame Hero-Verwendungen sind noch nicht visuell geprüft.

### Home-Kontrast und Musiksuche mit Tastatur

Die nachrangige Home-Medienaktion wird auf iOS/Android nicht mehr auf ungefähr ein Drittel ihrer Farbdeckkraft reduziert. Die Priorisierung erfolgt weiterhin über Reihenfolge, nicht durch schwächere Lesbarkeit. iOS-Home-Pills ergänzen einen deckenden Hintergrund über dem Foto; andere `BrandHeroPill`-Verwendungen behalten den bisherigen Hintergrund. Home→Shop-UI-Test erfolgreich, Dark/Großschrift-Screenshot direkt geprüft und als `screenshots/qm/modernization-home-contrast-2026-10-14-dark-large.png` gesichert. Android-Build/Testkompilierung und acht Unit-Tests erfolgreich; Android-Kontrast nicht visuell geprüft.

Der erste iPhone-Suchtest mit großer Schrift bestätigte Tastatur, Existenz des leeren Suchzustands und Wiederherstellung des Katalogs. Der Screenshot zeigte trotzdem, dass der große Hero die Ergebnisanzeige hinter die Tastatur schob. iOS blendet den Hero jetzt aus, wenn eine nichtleere Suchanfrage eingegeben wird; beim Leeren kehrt er zurück. Der Test prüft zusätzlich die Position der leeren Ergebnisanzeige oberhalb der Tastatur. Android-Suche mit Tastatur/großer Schrift bleibt ungeprüft.

Der korrigierte iPhone-Suchtest ist erfolgreich; Screenshot direkt geprüft und als `screenshots/qm/modernization-music-search-2026-10-14-dark-large.png` gesichert. Leere Ergebnisanzeige ist bei aktiver Tastatur und großer Schrift sichtbar. Simulator auf Light/Normal zurückgesetzt. Keine Veröffentlichung.

### Android-Suchlayout angeglichen

## Galerie: Schutz vor versehentlichem Löschen

Die iOS-Profilgalerie löscht beim Papierkorb-Tipp nicht mehr unmittelbar. Eine deutsch/englisch beschriftete Bestätigung zeigt den Titel des ausgewählten Elements; erst die destruktive Bestätigungsaktion ruft den bestehenden Löschpfad auf. Abbrechen verwirft die Auswahl. Keine tatsächlichen Medien gelöscht. Android-Bestätigung, isolierter UI-Test für Abbrechen/Bestätigen und visuelle Galerieprüfung sind noch offen. Der vorhandene Profil-CRUD-Test muss an die zusätzliche Bestätigung angepasst werden, bevor er erneut als Nachweis verwendet wird.

Android ergänzt nun denselben Schutz als AlertDialog mit Elementtitel, Abbrechen und destruktiver Bestätigungsaktion; außerhalb tippen verwirft die Auswahl. iOS-Bestätigungsaktion erhält die Kennzeichnung `profile.gallery.confirm_delete`; beide bestehenden Profil-Löschtests warten jetzt auf diese Aktion und bestätigen erst danach. Diese Tests wurden nicht ausgeführt, da ihre Abläufe servergestützte Uploads/Löschungen enthalten. Android-Build/Testkompilierung und acht bestehende Unit-Tests erfolgreich; diese Unit-Tests prüfen den neuen Dialog nicht. Ein isolierter Dialog-/Abbrechen-Test und visuelle Prüfung beider Plattformen bleiben offen.

iOS erhält einen DEBUG-only lokalen Galerie-Testmodus mit zwei Einträgen. Er umgeht Galeriebeobachtung und Löschservice; der neue UI-Test prüft Abbrechen und gezieltes Entfernen nur des ersten Eintrags. Der erste Lauf erreichte die Bestätigung, scheiterte aber an der textbasierten Suche nach „Cancel“. Der Abbrechen-Button hat nun eine stabile Kennzeichnung `profile.gallery.cancel_delete`; Wiederholung erforderlich. Keine echten Medien gelöscht.

Auch der wiederholte Lauf findet den Abbrechen-Button nicht über seine Kennzeichnung. Die native `confirmationDialog`-Darstellung muss anhand der Accessibility-Hierarchie untersucht werden; der isolierte Dialogtest ist ausdrücklich noch nicht erfolgreich. Build gelingt, keine Freigabe des Abbrechen-/Bestätigen-Flows.

Die exportierte Accessibility-Hierarchie des ersten Fehlers zeigt ein natives Popover mit `dismiss popup` und destruktiver Bestätigungsaktion, aber ohne separaten Cancel-Button. Der lokale Test nutzt daher, sofern kein Cancel-Button vorhanden ist, die native Popup-Abbruchaktion. Anschließend prüft er beide erhaltenen Einträge; nach erneuter Bestätigung nur den entfernten ersten Eintrag. Der vorherige hängen gebliebene Xcode-Ergebnisabschluss wurde beendet, ohne Dateien zu löschen. Fixture-Titel sind explizit als String typisiert, damit keine Optional-Darstellung erscheint.

Ein weiterer Lauf klärte den Elementtyp: Die Abbruchfläche ist ein `Other` mit Kennzeichnung `PopoverDismissRegion`, kein Button. Der Test tippt nun außerhalb des Popovers in diese native Fläche. Abschließender iPhone-UI-Test erfolgreich: Abbruch erhält beide lokalen Einträge; nach erneuter Bestätigung verschwindet nur der erste, der zweite bleibt erhalten. Ausschließlich DEBUG-Fixture, keine Firebase-Galeriebeobachtung/-Löschung. Android-Dialogtest und weitere iOS-Darstellungsformen/Geräte bleiben offen.

### Galerie bei großer Schrift

iOS nutzt bei Accessibility-Dynamic-Type eine Galerie-Spalte statt zwei; Android ab Font Scale 1,5. Titel und Beschreibungen der Kacheln dürfen dann bis zu drei Zeilen statt einer verwenden. Normale Schrift behält zwei Spalten und kompakte Texte. Android-Build/Testkompilierung und acht bestehende Unit-Tests erfolgreich; sie prüfen das neue Layout nicht. Visuelle Großschriftprüfung mit langen Titeln/Beschreibungen und Bild-/Löschflächen ist noch erforderlich. Keine echten Medien verändert.

iOS-Build ebenfalls erfolgreich. Keine visuelle Galerie-Freigabe allein aufgrund der erfolgreichen Builds.

### Galerie-Großschrift: erste Screenshot-Prüfung

Die lokalen Testeinträge enthalten jetzt längere Titel und Beschreibungen. Der Galerie-Löschtest ist im Dark Mode mit Accessibility-Large erfolgreich. Sein erster Screenshot zeigte jedoch nur den oberen Kachelbereich und deckte die Texte nicht ab; daher keine Aussage zur vollständigen Lesbarkeit der Titel/Beschreibungen. Sichtbare Befunde: Die Hinzufügen-Aktion wurde neben der Galerieüberschrift sehr schmal umgebrochen, und der beschriftete Profil-Schließen-Button war abgeschnitten.

iOS stapelt die Galerieüberschrift und Hinzufügen-Aktion nun bei Accessibility-Schriftgrößen; normale Schrift bleibt horizontal. Der Profil-Schließen-Button verwendet eine native Icon-Aktion mit 44-pt-Mindestfläche und zugänglicher Beschriftung. Der Screenshot-Test scrollt zusätzlich in die Kachel hinein. Android in diesem Durchgang unverändert; Android-Kopfzeile noch ungeprüft.

Erneuter Dark/Accessibility-Large-Galerietest erfolgreich, Screenshot direkt geprüft und als `screenshots/qm/modernization-gallery-2026-10-14-dark-large.png` gesichert. Lange Titel sind vollständig innerhalb dreier Zeilen sichtbar, Beschreibungen bleiben auf drei Zeilen gekürzt. Der Screenshot zeigt außerdem eine Überlagerung des zentralen Platzhalter-Symbols mit dem Textbereich. Empfohlener nächster Layoutschritt: Text bei Accessibility-Schrift unter statt über dem Bild platzieren. Kein Nachweis für echte Foto-/Bildladezustände. Simulator auf Light/Normal zurückgestellt.

### Getrennter Textbereich in iOS-Accessibility-Kacheln

Bei Accessibility-Schrift zeigt iOS nun einen 200-pt-Bildbereich und darunter Titel/Beschreibung mit unbeschränktem vertikalem Umbruch. Dadurch überlagert der Platzhalter nicht mehr den Titel; die lange lokale Beschreibung wird vollständig dargestellt. Normale Schrift behält das bestehende Overlay-Layout. Der lokale Abbrechen-/gezielte-Löschung-UI-Test ist erneut erfolgreich. Screenshot direkt geprüft und als `screenshots/qm/modernization-gallery-separated-2026-10-14-dark-large.png` gesichert; keine Text-/Platzhalterüberlagerung im gezeigten Testfall. Echte Fotos, andere Geräte und Android-Parität bleiben offen. Simulator auf Light/Normal zurückgestellt, keine echten Medien verändert.

### Android-Galerietexte unter dem Bild

## iOS-Galerie-Vollbild: Bildfehler

Die Vollbildansicht nutzt jetzt die `AsyncImage`-Phasen: fehlgeschlagener Abruf zeigt einen Fehlerzustand statt dauerhaftem Ladeindikator. Bei vorhandener Adresse bietet sie Wiederholen durch erneutes Erzeugen der Bildansicht; bei leerer Adresse sofort Fehlermeldung ohne sinnlose Retry-Aktion. Schließen besitzt eine stabile Testkennzeichnung. Der lokale Viewer-Test verwendet ausschließlich die leere Adresse der Fixture und prüft Öffnen, Fehlerhinweis und Schließen; echte HTTP-Fehler/Retry sind damit nicht nachgewiesen.

Der erste kombinierte Viewer-/Löschtest bestand Viewer-Fehler und Schließen, scheiterte aber danach beim Öffnen der Löschbestätigung. Viewer und Löschablauf werden nun als getrennte Tests mit eigenem Appstart ausgeführt. Der Folgeschritt „Viewer schließen und anschließend löschen“ bleibt ein offener Integrationsbefund. Android-Viewer unverändert und noch ohne verifizierte Bildfehleranzeige.

Separater iPhone-Viewer-Test erfolgreich. Beim getrennten Löschtest fiel ein zusätzlicher Screenshot-Swipe auf: Bei normaler Schrift schob er den bereits erreichbaren Papierkorb aus dem Sichtbereich. Dieser Swipe wurde entfernt; erneuter Abbrechen-/gezielte-Löschung-Test erfolgreich. Beide Abläufe einzeln bestätigt, nicht ihre unmittelbare Verkettung. HTTP-Fehler/Retry weiterhin ungetestet, keine echten Medien verändert.

### Android-Viewer: Laden und Fehler

Android verwendet im Galerie-Viewer nun Coil-Subcompose-Phasen für sichtbaren Ladeindikator und deutsch/englischen Fehlerhinweis. Bei nichtleerer Bildadresse erzeugt Retry die Bildansicht erneut; bei leerer Adresse keine sinnlose Wiederholen-Aktion. Der Hintergrund ist schwarz, sichtbare Textfarben weiß statt vom Theme abhängiger `onPrimary`-Farben. Schließen ist eine 48-dp-Icon-Aktion mit stabiler Testkennzeichnung. Android-Build/Testkompilierung und acht bestehende Unit-Tests erfolgreich. Diese Tests prüfen die Bildzustände nicht. Fehlende Adresse, HTTP-Fehler, Wiederholung, Großschrift-Überlagerungen und Schließen benötigen noch Gerätetests; keine visuelle Freigabe. Keine Medien verändert oder veröffentlicht.

Android nutzt ab Font Scale 1,5 ebenfalls einen getrennten 200-dp-Bildbereich mit Titel/Beschreibung darunter und ohne Zeilenlimit. Der Platzhalter bleibt im Bildbereich; die Löschaktion sitzt oben rechts mit 48-dp-Fläche und öffnet weiterhin die Bestätigung. Normaler Font Scale behält die kompakte Overlay-Kachel. Android-Build inklusive Instrumentierungstest-Kompilierung und acht bestehenden Unit-Tests erfolgreich. Diese Tests prüfen das neue Kachellayout nicht; `adb devices` zeigt kein Gerät. Echte Bilder, Font-Scale-Grenzwerte, TalkBack und visuelle Android-Prüfung sind weiterhin offen. Keine Daten verändert oder veröffentlicht.

Android blendet den Musik-Hero jetzt ebenfalls bei nichtleerer Suche aus und stellt ihn nach Löschen wieder her. Der scrollbare Katalog berücksichtigt die Tastatur mit `imePadding`. Der Instrumentierungstest prüft zusätzlich Hero-Abwesenheit während der Suche, eine angezeigte Leerzustandsmeldung und Wiederherstellung des Hero nach Löschen. Android-Build inklusive Instrumentierungstest-Kompilierung und acht Unit-Tests erfolgreich. `adb devices` zeigt weiterhin kein angeschlossenes Gerät; Instrumentierungstests sind nicht ausgeführt. Keine visuelle Android-Freigabe und keine Bestätigung aller Tastatur-/Fensterkonfigurationen.
