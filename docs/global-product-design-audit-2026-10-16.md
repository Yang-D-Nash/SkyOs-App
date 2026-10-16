# Appweiter Produkt-, Design- und UX-Audit

Stand 16.10.2026 · unabhängige Analyse, keine Zugehörigkeit zu Apple/Google/Samsung/Tesla.

## A. Executive Summary

**Urteil:** Es gibt eine substanzielle native Produktbasis, aber noch keinen belegten, durchgängig abgenommenen Gesamtfluss. Der Engpass ist nicht ein fehlendes modernes Framework. Er liegt in uneinheitlichen Einstiegen, nicht abgeschlossenen Aufgaben, asynchronem Zustand und vermischten Verantwortlichkeiten. Weitere dekorative Effekte allein werden diese Lücke nicht schließen.

**Vorhanden, nicht pauschal funktional bestätigt:** fünf Hauptbereiche; eigene Firebase-Kataloge; Artist-Zuordnung; native Typografie-/Farb-/Motionbausteine; kontobezogene Verwaltungsoberflächen; lokale Projektentwürfe; manuelle Fulfillmentmodule und CI-Quellprüfungen. Die vorangegangenen Pakete haben konkrete Kunden- und Editorblocker beseitigt. Das ist Fortschritt im Code, kein internationaler Qualitätsnachweis.

**Dringend:** vollständige Aufgabenabschlüsse und Kontowechsel prüfen, bevor weitere Navigations- oder Stiländerungen erfolgen. Besonders Projektanfrage, Musikreaktivität, Auth-Rückkehr, Checkoutabbruch und Artist-Änderungen. Für das Design fehlt ein aktueller, systematischer Bildsatz aller Zustände. Daher ausdrücklich keine angeblich gesehene visuelle Gesamtbewertung und keine erfundenen Designnoten.

## Untersuchung und Grenzen

Gelesen: AGENTS.md, Architektur-/Modulvertrag, App-Shell/Modalsteuerung, frühere appweite Bestandsaufnahme, Musik-/Artist-/Studio-/Home-Einstiege, Profilsystem, Settingsnavigation, Authkontexte, CartViewModel, lokale Anfrageoberfläche/Koordinator, Design-Typografie/Farben/Motion/Atmosphäre, Artist-Regelquelle und Hygiene-CI. Ergänzend Android-Routeneinstiege unter `androidApp/.../ui/SkydownApp.kt` sowie Screen-/Komponentenstruktur lokalisiert; kein vollständiger Android-Audit.

Separater [Quellenindex](audit-screen-source-index-2026-10-16.md): 117 Swift-Viewdateien mit Deklarationen oder Präsentationsstellen, 68 sheet/fullScreenCover/alert/confirmationDialog-Aufrufstellen. Automatische Syntaxsuche, kein vollständiger Erreichbarkeitsgraph. Dynamische Ziele, Menüs, Unterzustände und zusammengesetzte Screens müssen im nächsten Inventarschritt manuell klassifiziert werden. Bisherige [Screen-/Rollenmatrix](app-experience-inventory-2026-10-16.md) bleibt ergänzend gültig.

Keine App visuell gestartet, keine Screenshots erstellt, keine funktionalen Testsuiten ausgeführt. Keine Live-Regel-, Entitlement-, Kosten- oder Zahlungsverifikation in diesem Paket. Alle Aussagen zu laufendem Verhalten, Performance und Kontrast bleiben offen, soweit nicht explizit als Quellbefund bezeichnet.

## B. Rollen und zentrale Wege

| Bereich | Nutzerauftrag und Abschluss | Rolle / Grenze | Offene Abnahme |
| --- | --- | --- | --- |
| Launch/Home | Marke verstehen → Bereich oder Leistung erreichen | Gast und Konto; Owneraktionen separat | Einstieg ohne unnötige Wiederholung, Replay/Reduce Motion, eine klare Hauptaktion je Abschnitt |
| Auth | Kontextbezogen anmelden → ursprüngliche Aufgabe fortsetzen | Identität und Berechtigungen serverbestimmt | Abbruch, Recovery, erneute Auth, Modalqueue und Rückkehr; derzeit Kontexttexte, kein vollständig belegtes Aufgabenresume |
| Musik | Artist wählen → richtige Songs → Preview/Anbieter → zurück | Öffentliches Entdecken; kontoeigene Funktionen nur wenn implementiert | Schnellwechsel, keine alten Songdaten, Wiedergabefehler, fehlende Preview, Tabwechsel |
| Artist | Lesen/Links oder zugeordnete Inhalte bearbeiten → bestätigtes Speichern | Owner erstellt/ordnet zu/löscht; Editor nur zugeordnet | Live-Rules, Fremdkonto, Editorentzug/Kontowechsel, paralleles Speichern |
| NICMA/Studio | Musikidentität verstehen → Leistung → konkrete Anfrage | Öffentlicher Inhalt, Bearbeitung rollenbegrenzt | NICMA-Wechsel, Anfrageempfänger und tatsächliche Empfangsbestätigung |
| Video | Clip wählen → Wiedergabe → Kontext → zurück | Öffentlicher Konsum, Upload berechtigt | YouTube/Originalfehler, Retry/externer Fallback, Playerfreigabe, Editorzustand |
| Shop | Kollektion → Variante → Warenkorb → Zahlung → Bestellstatus | Kunde eigene Bestellung; Owner verwaltet | Fullflow offen; zwei Vorschaupieces nicht kaufbar; geschlossener Shop nicht als offen behandeln |
| Profil/Settings | Eigenes Konto ändern → Erfolg erkennen → Hilfe/Datenschutz | Persönliches vs. freigegebene Werkzeuge vs. Verwaltung | Kontowechsel, Upload, ungespeicherte Daten, Löschung/Recovery, große Schrift |
| KI | Frage/Auftrag → Ergebnis → lesen/teilen/wiederaufnehmen | Entitlement/Kosten/Einwilligung | Abbruch/Retry, Kontoisolation, Budgetwirkung, klare Bot-/Aktionsunterscheidung |
| Nutzerchat | Gespräch → Zustellung/Antwort → blockieren/melden | Noch gesondert zu definieren | Nicht implementiert/abgenommen; Datenschutz, Moderation und Kosten zuerst |
| Ownerbetrieb | Inhalte/Accounts/Bestellungen pflegen → sichere Rückmeldung | Exakte Befugnisse statt pauschalem Adminbegriff | Konflikte, tatsächliche Mail/Push, Produktion/Tracking/Reconciliation |

## C. Priorisierte Befunde

Schweregrad bezeichnet Auswirkung/Risiko, nicht eine behauptete Live-Sicherheitslücke. P1 = Kernaufgabe/Vertrauen priorisiert; P2 = wesentliche Verständlichkeit/Wartbarkeit; P3 = Konsistenz.

| ID / Priorität | Quelle und konkrete Beobachtung | Wirkung / Verbesserung | Abhängigkeit und Abnahmekriterium |
| --- | --- | --- | --- |
| F01 P1 | ProjectInquiryDraftSheet erklärt local-only; ProjectInquiryCoordinator ist aus der UI nicht konstruiert (Quellsuche) | Projekt vorbereiten ist keine Anfrage senden. Keinen Abschluss suggerieren. End-to-end-Sendestrecke oder sichtbare Kontaktalternative planen | Empfänger, Datenschutz, Idempotenz, Fehler/Receipt; tatsächliche Empfangsbestätigung mit Betreiber |
| F02 P1 | ArtistPageTracksViewModel und MusicViewModel übernahmen Antworten ohne Requestidentität | Langsame frühere Anfrage kann neuere Artistwahl überschreiben. In diesem Paket requestgebunden abgesichert, Alttracks beim Start entfernt | Schnell A→B wechseln, A antwortet zuletzt; ausschließlich B bleibt sichtbar, kein falscher Fehler/Ladestatus |
| F03 P1 Prüfbedarf | CartViewModel beobachtet Sitzung, aktualisiert dort nur E-Mail; pendingHostedCheckoutItems ohne zugehörige UID | Kontowechsel-/Checkout-Rückkehrvertrag unklar. Kein bewiesener Datenabfluss, aber Ownerbindung und Produktentscheidung nötig | Explizit festlegen: Gastwarenkorb behalten vs. Kontowechsel löschen/isolieren; fremde Checkout-Rückkehr darf keine falsche Sitzung fortsetzen |
| F04 P1 | CartViewModel.addItem addiert Mengen unbegrenzt, updateQuantity begrenzt auf zehn | Unterschiedliche lokale Mengensemantik, spätere Ablehnung möglich | Gemeinsame Domainregel plus konkrete Fehlerrückmeldung; wiederholtes Hinzufügen/Stepper/Backend konsistent |
| F05 P1 Prüfbedarf | ArtistPagesService.save + NICMA-Spiegelmutation; renameAndSave speichert und löscht getrennt | Teilfehler/Paralleländerungen nicht als atomar ansehen; sauberer Use-Case mit Konflikt-/Receiptvertrag nötig | Originalreferenzen erhalten, Editorrechte prüfen, kein unbegründetes Cleanup bei fehlendem Gesamtabschluss |
| F06 P2 | MainTabView initial Home, Tabreihenfolge Merch/Musik/Home/Video/KI; zusätzliche Launch-Landing-Auswahl | Mehrere Orientierungsmodelle. Nicht automatisch falsch, aber Nutzertest nötig | IA-Alternative vorstellen, erst danach umsortieren; neuer Nutzer findet drei Kernaufgaben ohne Erklärung |
| F07 P2 | AuthEntryContext.music und Sprachdateien versprechen Favoriten/Verlauf; im gesichteten Musikweg nicht belegt | Vertrauen leidet bei nicht eingelöstem Nutzenversprechen. Texte gegen echte Fähigkeiten prüfen | Libraryimplementierung belegen oder alle Sprachtexte neutralisieren; Loginziel und Rückkehr bestätigen |
| F08 P2 | Typografie normal: Interface semantisch; custom-font-Fallback war feste Größe | Bei fehlenden Fonts kein gleichwertiges Dynamic-Type-Verhalten. In diesem Paket semantischen Fallback implementiert | Fehlender Font + große Schrift; Hierarchie bleibt lesbar, kein Überschneiden |
| F09 P2 | Hero-/Profilbausteine enthalten weiße Texte/Transparenzen; zusätzlich farb-/weltabhängige Flächen | Kontrast hängt von tatsächlichem Medien-/Themehintergrund ab. Keine gemessene Verletzung behauptet | Screenshot-/Pixelprüfung Hell/Dunkel und helle Medien, danach semantische Flächen/Scrims anpassen |
| F10 P2 | Mehrere dekorative Schriften: Awergy als Hero/Artist, Syne für Titel, System für Interface | Ausdruck vorhanden, Hierarchie/Lesbarkeit muss kuratiert statt überall verstärkt werden | Bildvergleich und große Schrift; funktionale Auswahltexte bevorzugt Interfacefont, Markenschrift gezielt |
| F11 P2 | Motiontokens und Reduce-Motion-Varianten existieren, lokale Übergänge ebenfalls | Mehr Animation nicht automatisch Verbesserung. Gemeinsame Zustands-/Motionmatrix fehlt | Dieselbe Aufgabe gleiches Feedback; keine blockierte Interaktion während Animation |
| F12 P2 | Quellgrößen: SettingsView 5.922, VideoHubView 3.564, Shell 1.715, functions/index.js 19.131 Zeilen | Große Änderungsradien, keine automatisch bewiesenen Bugs. Featurezustand/IO/Präsentation schrittweise trennen | Ein Nutzerweg pro Paket; Layer-/Buildchecks, keine Aufteilung nur fürs Zeilenlimit |
| F13 P2 Prüfbedarf | ArtistPagesService beobachtet vollständige Collection ohne sichtbares Querylimit; Singleton-Store | Listen-/Kostenverhalten bei Wachstum ungemessen | Datenvolumen, Listenerlebensdauer, Readanzahl messen; kuratierter öffentlicher Index/Pages bei Bedarf |
| F14 P2 | Neue deutsche Texte teils direkt in Komponenten, viele vorhandene Sprachdateien | Internationaler Standard nicht nur deutsche Oberfläche | Schlüssel-/Übersetzungsinventar, lange Strings, Fallbacks; keine Mischung unverständlicher Techlabels |
| F15 P2 | Android besitzt eigene Routes/Compose-Screens; jüngste Swiftpakete nicht automatisch portiert | Keine pauschale Plattformparität zusagen | Rollen-/Flowvertrag abgleichen; native 48dp-Ziele, Systemback, Foldables/DeX prüfen |
| F16 P1 Produktlücke | Nutzerchat nur geplant, KI bereits vorhanden | Häufiger Kommunikationsweg fehlt, nicht durch Umbenennung lösen | Moderation, Blockieren/Melden, Retention, Push/Zustellung, Kosten und Freigaben vor Build |

## D. Empfohlene Designrichtung: „Urban Cinema, Clear Control“

Dies ist eine eigene gestalterische Empfehlung, kein gemessener Befund und keine neue Markenfreigabe.

- **Struktur:** ein Hauptinhalt je Fokusfläche. Eine primäre Aktion, seltene Werkzeuge kontextuell. Keine Folge gleich gewichteter dekorativer Karten. Medien und Originalarbeiten schaffen Ausdruck, nicht wiederholte Statuszahlen.
- **Typografie:** Systemschrift für Lesen, Formulare, Preise und Auswahl. Syne als kontrollierte redaktionelle Hierarchie. Awergy für kurze markenprägende Aussagen, nicht für jede Bedienebene. Dynamic Type/Umbruch statt Schrumpfen. Tokenänderungen erst mit repräsentativen Screenvergleichen.
- **Farbe:** vorhandenes dunkles Blau/Graphit und warmes helles Papier als Ausgangspunkt; gedämpftes Blau für Markenaktion, warmer Akzent selten. Erfolgs-/Fehlerzustände semantisch und zusätzlich textlich/symbolisch. Spotify-/YouTube-Farben kennzeichnen Anbieter, nicht ganze Appbereiche.
- **Hell/Dunkel:** zwei bewusst abgestimmte Lesewelten, nicht dieselbe dunkle Filmfläche mit aufgehellter Schrift. Text benötigt zuverlässige Flächen/Scrims. Keine behaupteten Kontrastwerte ohne Messung am realen Hintergrund.
- **Bilder/Logo:** Originalvideos, echte Produktansichten und Künstlerbilder. Logo als Signatur oder dezentes Hintergrundmotiv; nicht hinter Formulare legen oder in zufällige Kästen zwingen. Zuschnitt pro Medienrolle definieren, Druckansichten nicht künstlich umfärben.
- **Komponenten:** ScreenHeading, Auswahlreihe, Medienfläche, StatePanel, ToolbarAction, Formfeld, primäre Abschlussaktion. Jeweils idle/pressed/selected/loading/disabled/error/success/focus definieren. Wiederverwendung nach Bedeutung, nicht jeder Screen dieselbe Karte.
- **Motion:** kurze direkte Auswahlrückmeldung; räumlich konsistente Navigation; Lade-/Erfolgswechsel unaufdringlich. Vorhandene microInteraction 0,16s und Screen-/Statuswerte als Ausgangspunkt, keine neue Dauerpalette. Reduce Motion ohne räumliche Effekte; Status bleibt auch ohne Bewegung verständlich.
- **Icons:** eindeutige Werkzeuge kompakt, Preise/Varianten/unbekannte Aktionen lesbar. Zugängliche Namen plus echte Touchflächen. iOS projektspezifisch mindestens 44pt; Android mindestens 48dp nach offizieller Composeempfehlung. Nicht beide Maße gleichsetzen.

### Strukturalternativen vor größerem Umbau

**A – Bestehende fünf Bereiche konsolidieren (empfohlen zunächst):** Navigation erhalten, Einstiege entrümpeln, globale Verwaltung trennen und Kernwege abschließen. Geringerer Migrationsaufwand; Home muss trotzdem deutlich fokussierter werden.

**B – Entdecken / Studio / Shop / Nachrichten / Konto:** Kommunikation und Leistungen prominent, Musik/Video unter Entdecken. Größere Änderung von Navigation, Deep Links, Loginresume und KI-Platzierung. Erst sinnvoll nach Chatentscheidung und aufgabenbezogener Abnahme. In diesem Paket ausdrücklich nicht umgesetzt.

## E. Arbeitspakete und Abschlusskriterien

1. **Evidenz vervollständigen:** Quellenindex manuell auf erreichbare Screens/Ziele abbilden; aktuelle Screenshots für Gast/Kunde/Artist/Owner in Hell/Dunkel und großer Schrift vom Betreiber oder nach ausdrücklicher visueller Prüffreigabe. Deliverable: Zustandsmatrix, nicht nur Dateiliste.
2. **Orientierung/Auth:** Launch/Home/Tab/Modal-Rückkehr als zusammenhängenden Weg; klare Texte und tatsächlicher Login-Nutzen. Keine Umordnung ohne IA-Entscheidung. Abnahme: Gast beginnt Aufgabe, loggt sich ein, setzt genau sie fort oder erhält verständlichen nächsten Schritt.
3. **Musik/NICMA/Anfrage:** requestgebundene Auswahl, Medienlebenszyklus, Zustandsfeedback, Kontakte und eindeutige Entwurf-vs.-Sendebestätigung. Abnahme inklusive langsamer Antworten und fehlender Preview.
4. **Rollen/Editor:** Ownerzuordnung → Accountwechsel → zugeordnete Seite → Speichern/Fehler/Verwerfen. Konflikte und Teilmutationen gesondert lösen, reale Rules nicht nur lesen. Keine breite Adminfreigabe.
5. **Video:** Clipauswahl → Player/Retry/Fallback → Kontext/Zurück. Zustand und Medienressourcen besitzen klare Verantwortliche; keine automatische Wiedergabe bei Auswahl behaupten.
6. **Kauf/Bestellungen:** Mengenvertrag, Konto-/Zahlungskontext, Variante bis Receipt, Abbruch/Retry/Support und manuelle Ownerabwicklung. Keine reale Zahlung ohne Freigabe.
7. **Konto/Settings/KI:** persönliche Aufgaben ohne Verwaltung, Kontowechsel und Datenfreigaben, KI-Abbruch/Limits/Teilen. Entitlements/Kosten serverseitig nachweisen. Danach Nutzerchat als eigenes Produktpaket.
8. **Visueller Systempass:** repräsentative Screens zunächst vereinheitlichen, dann alle Zustände über Komponenten. Accessibility-/Kontrast-/Motion-/Medienkostenabnahme pro Weg, nicht pauschal „gebrandet“ abhaken.

## F. Erste sichere Änderungen dieses Audits

Nachtrag: Der Home-Projektentwurf erhielt anschließend eine explizite manuelle ShareLink-Weitergabe mit Textvorschau, ohne Versand-/Empfangsbehauptung. F01 ist damit teilweise nutzbarer, bleibt für automatisches Senden und bestätigten Empfang offen. Siehe project-inquiry-user-handoff-2026-10-16.md.

- ArtistPageTracksViewModel aus View in ViewModels/Music ausgelagert, requestID plus Task-Cancellation-Checks; ältere Antworten/Fehler überschreiben neuere Auswahl nicht. Alter Trackinhalt wird bei neuer Anfrage entfernt, Empty-Artist setzt Zustand zurück.
- Dasselbe Requestprinzip in bestehendem MusicViewModel ergänzt. Keine Provider-/Berechtigungsänderung, keine neue Abhängigkeit.
- Typografie-Fallback auf dynamische semantische Systemstile statt fester Ersatzgrößen umgestellt. Geladene Markenschriften unverändert.

Nicht behoben: F01, F03–F07 und übrige offene Punkte. Kein Livekatalog-, Zahlungs-, Produktions-, Rules- oder Storeeingriff. Kein Commit/Push. Bestehende Änderungen erhalten.

## Primärquellen und kritisch verwendete Vorbilder

- [Apple Accessibility](https://developer.apple.com/design/human-interface-guidelines/accessibility): anpassbare, wahrnehmbare Bedienung und große Schrift. Konkrete Projektentscheidung: Fallback darf Systemskalierung nicht verlieren.
- [Apple Motion](https://developer.apple.com/design/human-interface-guidelines/motion): Bewegung dient Feedback/Orientierung und bleibt optional. Keine Forderung nach permanenten Filmeffekten.
- [Apple Typography](https://developer.apple.com/design/human-interface-guidelines/typography): Referenz für anschließenden Typografiepass; keine aktuelle visuelle Projektabnahme daraus ableiten.
- [Android Compose Accessibility defaults](https://developer.android.com/develop/ui/compose/accessibility/api-defaults): native Semantik, beschriftete Icons und mindestens 48dp-Touchziele. Kein Beleg, dass unsere Compose-Screens dies vollständig erfüllen.
- [Material Foundations](https://m3.material.io/foundations/): gemeinsame Foundations/Tokens als Referenz, kein Auftrag zum Kopieren des Materiallooks.
- [Samsung One UI](https://developer.samsung.com/one-ui): offizielle Ausgangsreferenz für geräteübergreifende Vertiefung; aus der zugänglichen Übersichtsseite keine spezifischen Layoutanforderungen abgeleitet.
- [Tesla Touchscreen](https://www.tesla.com/ownersmanual/models/en_us/GUID-518C51C1-E9AC-4A68-AE12-07F4FF8C881E.html): dokumentiert fokussierte Kontrollbereiche; kein universeller UX-Standard. Ableitung als eigene Empfehlung: komplexe Funktionen klar bündeln, nicht jede Interaktion verbergen. Fahrzeugbedienung ist kein Vorbild für mobile Shop-/Kontoaufgaben.

## Status und Nachweise

Untersucht: obiger Quell-/Quellenumfang. Umgesetzt: nur F02 und F08 sowie Quellenindex. Shop-/Settings-/Screen-Komponentengrenzen und `git diff --check` erfolgreich. Signierter iOS-Debug-Build erfolgreich (`/tmp/skyos-global-audit-initial-fixes-20261016.log`, `BUILD SUCCEEDED`). Nicht installiert, nicht funktional/visuell abgenommen, nicht veröffentlicht. Keine Testsuiten entsprechend Betreiberentscheidung. Keine Gesamtfreigabe; visuelle Zustände und dynamische Erreichbarkeit noch nicht vollständig erfasst.
