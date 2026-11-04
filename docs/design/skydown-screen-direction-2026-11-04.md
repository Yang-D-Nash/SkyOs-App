# Skydown: Screen-Regie und selbstsprechendes Design

Stand: 04.11.2026. Lokale Weiterentwicklung auf Yotta, kein Releaseauftrag.
Dieser Plan führt die bisherigen Einzelpässe zusammen. Eine inventarisierte oder durch eine
gemeinsame Komponente veränderte Ansicht ist **nicht** automatisch vollständig überarbeitet,
visuell abgenommen oder auf beiden Geräten identisch.

## Produktziel

Eine eigene, filmische Welt, deren Bedienung ohne technische Vorkenntnisse verständlich ist.
Reale Arbeiten, transparente Markenlogos, Bildführung und Licht tragen Skydown. Titel, Auswahl,
Preise, Formulare und Rückwege erklären sich selbst. Dramaturgie darf Interaktion verstärken,
aber keinen Weg verlängern, Ergebnisse vortäuschen oder Inhalte hinter Dekoration verstecken.

Jeder Screen muss beantworten:

1. **Wo bin ich?** Lesbarer Titel und erkennbare Bereichsidentität, nicht ausschließlich Farbe.
2. **Was kann ich hier tun?** Eine vorrangige nächste Aktion; eindeutige Nebenaktionen.
3. **Was ist passiert?** Tatsächliches Laden, Auswahl, Entwurf, Fehler oder bestätigtes Ergebnis.
4. **Wie komme ich zurück?** Klarer Rückweg ohne verlorene Auswahl, Texte oder Medienposition.

Das ist eine Gestaltungsentscheidung für dieses Produkt, keine behauptete psychologische
Wirkungsstudie oder Garantie auf Umsatz, Nutzerbindung oder Markenwert.

## Verbindliche Gestaltungsregeln

### Bild, Licht und Text

- Acht vorhandene Lichtwelten behalten ihre gemeinsame Materialität: Home, Musik, Video,
  Merch, Intelligence, Verwaltung, Verbindung und Identität. Kein erneuter beliebiger Neonmix.
- Echte Motive lösen sich in die jeweilige Welt auf. Keine neuen harten Fotokästen, generischen
  Stockfiguren, zufälligen Künstlerbilder oder dekorativen 3D-Produkte ohne passendes Asset.
- Die Marke spricht in Headline und Bild. Die Bedienung verwendet kurze Alltagssprache:
  etwa „KI-Chat“, „Aufgaben planen“, „Konten & Rechte“ und „Versand & Rechnungen“.
- Große Schrift erhält Platz, nicht kleinere Buchstaben. Ein Symbol ergänzt einen verständlichen
  Namen; wichtige unbekannte Aktionen werden nicht zu unbeschrifteten Icons.
- Editoriale Bühnen dürfen inszeniert sein. Konto-, Zahlungs- und Owneraufgaben bleiben
  ruhige Arbeitsflächen mit klarer Rangfolge und vollständig lesbaren Warnungen.

### Drei getrennte Aufgaben für Bewegung

| Technik | Aufgabe | Begrenzung |
| --- | --- | --- |
| Native SwiftUI / Compose | Drücken, Auswahl, Auf-/Zuklappen, Rückwege, Tastatur, Navigation | Gleiche Zustandsbedeutung; kein dauerndes Federn oder doppelter ausgehender Featurebaum |
| Vorhandene lokale Lottie-Eigenassets | Kurzer Lichtauftritt; echte Lade-/Medienaktivität; Hilfe; Fehler; ausdrücklich bestätigte lokale Aktion | Kein erfundener Prozentwert, keine Chatpräsenz oder Zahlungs-/Cloudbestätigung aus einer Animation |
| Vorhandener Rive-Home-Pilot | Auf echte Berührung und Theme reagierende Lichtbühne | Debug-Pilot; kein ungeprüfter öffentlicher Release, Editorabo oder appweiter Grafikcanvas |

LottieFiles ist nicht die Runtime der gesamten App. Wir verwenden sechs eigene gebündelte
Lottie-kompatible Vektordateien mit den vorhandenen Airbnb-Runtimes. Kein Marketplace-Download,
Abo, CDN oder neues Animationspaket wurde für diesen Pass eingerichtet.

Rive ist im aktuellen Quellstand auf beiden Plattformen **nur in Debug aktiv**. Auf Android ist
die Runtime release-seitig ausgeschlossen; auf iOS bleibt das Paket im Targetgraph, obwohl der
Pilot dort per DEBUG abgeschaltet wird. Ein vollständiger SDK-Ausschluss aus der Release-IPA ist
nicht bewiesen. Der Free-Editorexport hat laut aktueller Rive-Dokumentation einen Vorspann;
der vorhandene unsigned lokale CLI-Pilot ist keine Freigabe seiner öffentlichen Verteilung.
Die Veröffentlichungs-/Exportentscheidung bleibt separat. Keine Brandingbeschränkung umgehen.

Bewegungsregeln:

- Kurze Editorial-Cues laufen endlich. Workspace-Orientierung bleibt statisch.
- Nur ein tatsächlicher Aktivitätszustand erlaubt einen Loop; keine permanente Schmuckaktivität.
- Vorhandene Lottie-/Rive-Policies pausieren unsichtbare bzw. Hintergrunddarstellung und bieten
  reduzierte Bewegung/Energiesparen bzw. statische Alternativen. Neue Consumer nutzen diese,
  statt eigene Timer oder dauernde Shimmer zu erfinden.
- Keine nachladenden Fonts/Bilder/Sounds in neuen Animationsdateien. Native Texte, Hit-Tests,
  Fokus und Screenreadersemantik bleiben außerhalb der Grafik zuständig.
- Erst reale Framezeiten, Energie, Appgröße und Startzeiten erlauben eine Performanceaussage.
  „Nur Vektoren“ oder „30 fps“ beweist keine vernachlässigbaren Betriebskosten.

## Start: drei unterschiedliche Dinge

1. **OS-Launchscreen:** Sofortige native Fläche. Hell `#E8EAF0`, dunkel `#0C1119`, passend zur
   oberen Home-Lichtebene. iOS verwendet ein benanntes Farbasset, Android die entsprechenden
   Day/Night-Ressourcen und ab API 31 den System-Splashhintergrund. Keine künstliche Haltezeit.
2. **App-Einstieg:** Die bestehende fotografische Bühne mit endlichem Lichtauftritt, sofort
   erreichbarem Home und direkten beschrifteten Wegen zu Musik, Video und Merch.
3. **Optionales Intro:** Nur ausdrücklich starten; überspringbar/schließbar, keine verpflichtende
   Videowiedergabe. Fehlendes lokales Video darf nicht still scheitern. Unterbrechung darf weder
   ungefragt wieder Ton starten noch eine unerklärlich eingefrorene Introfläche hinterlassen.

Der OS-Start folgt zunächst dem Systemtheme. Eine abweichend gespeicherte App-Farbwahl kann
erst in der App berücksichtigt werden; eine vollständig unsichtbare Themeübergabe ist dadurch
nicht nachgewiesen. Android besitzt eigene System-Iconmechanik; „gleich“ bedeutet hier dieselbe
Gestaltungs- und Bedienungsbedeutung, nicht ein ersetztes iOS-/Android-Betriebssystemverhalten.

## Vollständiger Screen-/Flowplan

„Erster Pass“ bezeichnet nur die unten konkret beschriebenen Änderungen. „Nächster Detailpass“
ist noch auszuführen, auch wenn der Bereich bereits Komponenten aus älteren Arbeiten verwendet.
Zu jeder Zeile gehören beide nativen Implementierungen, nicht nur ein Figma-/HTML-Mockup.

| Reihenfolge | Screen / Flow | Nächster vollständiger Abnahmevertrag | Aktueller neuer Pass |
| --- | --- | --- | --- |
| 1 | OS-Launch, App-Einstieg, optionales Intro | Sofort bedienbar; klare Ziele; Intro freiwillig und unterbrechbar; kein stiller Fehler | Startfarben, kompakte Zielzugänge und Introhinweis umgesetzt; native Abnahme offen |
| 2 | Home und persönliche Kurzaktionen | Ein primärer Einstieg; Ziele und Erstellen unterscheidbar; große Schrift ohne Quetschen; Funktionen erreichbar | Neue beschriftete Ziel-/Capture-Blätter und responsive Anordnung; native Abnahme offen |
| 3 | Musik | Künstler → Song → zugehöriges Video ohne redundante Zwischenseite; Play/Pause/Fehler verständlich | [Medienpass](skydown-media-discovery-direction-2026-11-04.md): Künstleridentität, lesbare Aktion und tatsächliche feste Statusanzeige; native Abnahme offen |
| 4 | Künstlerseite / Kollaborationen | Identität, Songs, Videos, Credits und Socials klar getrennt; ausgewählter Künstler bleibt erhalten | [Katalogfortsetzung](skydown-artist-catalog-workspace-2026-11-04.md): Songs-/Video-Bereich, erhaltene Filter/Fenster, wahrheitsgemäßer Lade-/Fehler-/Leerzustand und aktuelle Quellaktionen angeglichen; lokale Zustandstests grün, native Abnahme offen |
| 5 | Studio / Nicma / Leistungswahl | Studio am Katalogeinstieg auffindbar; Leistung und Zuständigkeit klar; Kontakt ist keine Buchungsbestätigung | [Medienpass](skydown-media-discovery-direction-2026-11-04.md): Profilwahl, lesbare Preise/Details und endlicher Lichtauftritt; native Abnahme offen |
| 6 | Video, Suche, Kategorien, Reels, Player | Kategorien sinnvoll; Fokus auf ausgewähltem Werk; Rückweg und Medienübernahme erhalten Zustand | [Medienpass](skydown-media-discovery-direction-2026-11-04.md): Kategorien, Filterwahrheit und Ergebnisübergabe; bestehende Playerpolicies erhalten, native Abnahme offen |
| 7 | Shop / Kollektion | Eigenständiger Merchauftritt; Shop offen/geschlossen und Produktstatus klar; kurze Wege | [Produktpass](skydown-shop-product-selection-2026-11-04.md): aktuelle eindeutige Produktquelle, Sichtbarkeit/Kontokontext und erklärter Rückweg bei entferntem Produkt; native Abnahme offen |
| 8 | Produkt, Farb-/Größen-/Mengenwahl, Bildzoom | Tatsächlicher Preis und verfügbare Auswahl vorrangig; Bilder zur gewählten Variante; Warnung nur wo relevant | [Produktpass](skydown-shop-product-selection-2026-11-04.md): kanonisch erhaltene Auswahl, gleiche Farbbild-/Vorschau-/Mengenregeln und klare Nichtverfügbarkeit lokal geprüft; keine vorgetäuschten 3D-Modelle, native Zoomabnahme offen |
| 9 | Warenkorb und Checkout-Rückkehr | Auswahl erhalten; Abbruch/Fehler/unbekannte Zahlung unterscheiden; genau eine sinnvolle nächste Aktion | [Checkoutpass](skydown-cart-checkout-return-2026-11-04.md): accountgebundene Form-/Reviewwege, korrelierte Rückkehr und explizite Check/Resume/Restore/Discard-Aktionen mit bestätigter Speicherreihenfolge lokal geprüft; nativer/Provider-Nachweis und direkte Nicht-Hosted-Idempotenz offen |
| 10 | Kundenbestellungen / Tracking | Aktuell bestätigter Status, Sendungsnummer und direkter Hilfeweg; keine privaten Lieferantenkosten | Nächster Detailpass |
| 11 | Chatliste / Anfragen / Gespräch | Sofort erkennbare Messengerfläche; Verbinden von Zustellung unterscheiden; Entwurf und Wiederholen erhalten | Orientierung erbt neuen Header; Erststartlatenz separat offen |
| 12 | Support / Anfrage / Gespräch | Nutzerchat und Support unterscheidbar; Ticketstatus klar; keine erfundene Live-Verfügbarkeit | Orientierung erbt neuen Header; Detailpass offen |
| 13 | KI-Chat / Agent / Workflows | Gespräch im Vordergrund; Modus nach Zweck; Antwort, Ausführung, Freigabe und Cloudspeicherung getrennt | Verständlichere Modusbeschriftung; Headerlicht; weitere Hierarchiearbeit offen |
| 14 | Erinnerung / Aufgabe / Notiz und Listen | Tastatur/Fokus/Datum sinnvoll; Eingaben erhalten; echter Speicherfehler mit Rückweg; Erfolg erst nach Bestätigung | Klarere Home-Zugänge; Formulardetailpass offen |
| 15 | Benachrichtigungen | Gelesen/ungelesen und Ziel nachvollziehbar; nicht verfügbare Inhalte mit Hilfeweg | Neuer Orientierungsbaustein; Detailpass offen |
| 16 | Profil / Login / Registrierung / Recovery | Accountkontext offensichtlich; Bearbeitung, Upload und Abbruch verständlich; kein Entwurfsverlust | Detailpass offen |
| 17 | Persönliche Einstellungen | Alltagsthemen statt verschachtelter Technik; Konto, Privatsphäre und Löschen trennscharf | Gemeinsame Orientierung; weitere Vereinfachung offen |
| 18 | Owner / alle Editorbereiche | Task-first statt Effektdichte; Rechte-/Kontowechsel, Entwurf, Speichern und Konflikt nachvollziehbar | Neun Bereichstitel/-erklärungen lokalisiert; Editoren nicht pauschal abgeschlossen |
| 19 | Tour / Hilfe / FAQ | Optional; ein leichter Anfang; kontextbezogene Erklärung ohne Bedienelemente zu verdecken | Detailpass offen |
| 20 | Rechtliches / Abos / Kaufwiederherstellung | Ruhige Lesefläche; echte Preise, Status, Dokumentversion und Support; keine Erfolgserfindung | Detailpass offen |

### Ownerbereich: kein Editor wird durch einen schöneren Titel abgehakt

Separat nachzuarbeiten: Zahlungsdienste; Konten/Rollen/Limits; Künstlerpflege; Titelbilder;
Versand/Rechnungen/Steuer; Bildvorlagen; Activepieces-/Workflow-Verbindungen; KI-Anweisungen;
Abos/Kennzahlen. Dazu gehören Katalog/Kategorien/Preise, Bestellbearbeitung/Sendungsdaten,
Chatbetrieb/Moderation und rechtliche Inhalte. Finanzielle oder sicherheitsrelevante Bedeutung
bleibt unverändert; Anzeigeübersetzungen dürfen gespeicherte Routen nicht umbenennen.

## Zustandscheck pro Screen, nicht nur ein schöner Standardzustand

- Hell/Dunkel, schmale Breite, Querformat wo unterstützt und große Schrift.
- Tastatur geöffnet, erste/letzte Eingabe, Fokuswechsel und zugängliches Schließen.
- Anfang, leer, tatsächliches Laden, Teildaten, Offline/Reconnect, blockiert, Fehler und Wiederholen.
- Auswahl, Entwurf, Mehrfachantippen, Abbruch, Zurück und erneutes Öffnen.
- Appwechsel/Unterbrechung und Ende der Sichtbarkeit: keine verdeckte Wiedergabe oder Motion.
- Konto-/Rechtewechsel und verspätete Antworten: keine privaten Daten des vorigen Kontexts.
- VoiceOver/TalkBack: lesbare Titel, benannte Aktionen, Auswahl-/Fehlerstatus; Deko ohne eigene Ziele.
- Erfolg nur entsprechend echtem Featurebeleg. Keine Null statt unbekannter Kosten/KPI.
- Nutzer-, Entwickler- und Ownerperspektive getrennt dokumentieren.

## Dieses Umsetzungspaket

### Für Nutzer

- Drei kompakte, lesbare Zielzugänge statt langer Zielzeilen im Einstieg. Schmale Breite oder
  große Schrift stellt auf untereinander angeordnete Zeilen um.
- Das optionale Intro kehrt bei Hintergrund-/Audio-Unterbrechung zum Einstieg zurück. Der
  aktuelle Versuch wird beendet; erneutes Abspielen bleibt eine ausdrückliche Auswahl.
- Home trennt „dorthin gehen“ (Richtungspfeil im Zeilenlayout) von „etwas erstellen“ (`+`). Film,
  Pieces und Studio sowie Erinnerung/Aufgabe/Notiz haben kurze Zweckbeschreibungen. Kein
  Schrumpfen/Abschneiden der Capture-Beschriftungen.
- Bereichsüberschriften behalten lesbare Namen und erhalten ergänzende native Symbole.
  Editoriale Orientierung nutzt den vorhandenen einmaligen Horizon-Cue; Arbeitsflächen bleiben
  ohne diesen zusätzlichen Motionakzent. Dies ist keine neue Ladeanzeige.
- KI- und Verwaltungsbeschriftungen DE/EN stimmen inhaltlich überein. „Bildvorlagen“ behauptet
  keinen nicht vorhandenen Farbpaletteneditor. Gespeicherte Routen behalten ihre Identitäten.

### Für Entwickler

Fokussierte Leaves `HomeDestinationButton` und `SkydownWorldIdentity` pro Plattform; vorhandene
Tokens, Lottie-Playbackpolicy, native Controls und Featurecallbacks bleiben zuständig. Keine
Verlagerung von Geschäftslogik, Firebaseautorität oder Kontostate in Animationskomponenten.
Quellbudgets und ein neuer statischer Vertrag ergänzen die bestehenden Prüfungen.

Die native iOS-Hintergrundfarbe ist ein neues Asset; der Android-Themestil trennt gemeinsame
Fenstereigenschaften von der API-31-Splashfarbe. Keine neue Activity, Mindestanzeigedauer oder
Netzwerkanfrage vor dem ersten nutzbaren Screen.

### Für Owner

Keine neue kostenpflichtige Aktivierung, keine neuen Animationsdownloads zur Laufzeit, keine
zusätzlichen Firebase-/KI-/Activepieces-Aufrufe durch dieses Paket. Bestehende Medien- und
Backendkosten bleiben davon unabhängig. Cache-/Buildspeicher bleibt auf der SSD; die bereits
vorhandene Android-SDK-Installation wird nur zum Kompilieren verwendet.

## Prüfstatus

Nachweise auf SSD: `/Volumes/SkyOS-Workspace/IDE/CI-2026-11-04/self-explanatory-world/`.

- Vollständiger unsigned iOS-Debugbuild nach dem letzten Introfix erfolgreich:
  `ios-build-final.log`. Bekannter nicht blockierender AppIntents-Metadatenhinweis bleibt.
- Android offline: Debug-/Release-Kotlin, beide Ressourcenverarbeitungen und die
  Unit-Testquellen erfolgreich kompiliert, 45 Tasks: `android-compile-final.log`.
  Das ist **keine** Ausführung der Unit-Tests und kein signiertes Releasepaket.
- Der erste Androidversuch ohne SDK-Umgebung scheiterte an der fehlenden SDK-Pfadangabe
  (`android-build.log`). Der dokumentierte vorhandene SDK-Pfad wurde danach nur als
  Prozessumgebung gesetzt; kein SDK installiert oder Projektpfad neu gespeichert.
- Gesamt-Detekt bleibt bei **28 bestehenden Befunden** in Künstleridentität, Künstlerwriter,
  KI-Titelwriter, einer leeren Else-Verzweigung und Wildcard-Testimports blockiert:
  `android-build-final.log`. Keine Ausblendung, Suppression oder angehobene Regelgrenze.
- Alle 66 gezielten Quellguards und Apple-Ressourcensyntax im lokalen statischen Runner
  sowie `git diff --check` bestanden: `source-checks-final.log`. Neu ist
  `scripts/check_self_explanatory_world.mjs`; zusätzliche fokussierte Dateibudgets.
- Unabhängiger Quellenreview fand den eingefrorenen Intro-Rückkehrzustand. Nach dessen
  Korrektur im begrenzten Review keine weiteren konkreten P1/P2-Befunde; kein Laufzeittest.

Statische Prüfung und Kompilierung sind keine Funktions-, Screenreader-, Rendering-,
Leistungs- oder native Geräteabnahme. Für diesen neuen Pass wurden keine funktionalen
Tests pauschal aus älteren Freigaben abgeleitet. Main bleibt `4e619d36` mit lokalem WIP,
ohne neuen Commit/Push, Installation, bezahlte Aktivierung oder Cloud-/Store-/Rulesrollout.

Noch separat: Chat-Erststart mit echten Timingdaten aufteilen (Auth/App Check → Profil → erste
autorisierte Listenerseite). Die beobachteten ungefähr zehn Sekunden beim ersten Öffnen sind
kein behobener Designfehler; Lottie/Rive darf sie nicht als scheinbar fertige Verbindung tarnen.
Keine kostenpflichtige warmgehaltene Serverinstanz eingerichtet.

## Primärquellen erneut geprüft am 04.11.2026

- [Apple: Launching](https://developer.apple.com/design/human-interface-guidelines/launching):
  OS-Launch und Onboarding trennen; keine künstliche Verzögerung. Daraus folgt unsere Trennung
  von statischer Systemfläche, sofort nutzbarem App-Einstieg und freiwilligem Intro.
- [Google: Splash screens](https://developer.android.com/develop/ui/views/launch/splash-screen):
  Systemmechanik und eigene Animationsmöglichkeiten; kein Grund für einen zweiten wartenden Screen.
- [Google: Compose Animation](https://developer.android.com/develop/ui/compose/animation/quick-guide):
  Eigenschafts-/Layoutänderungen und Sichtbarkeitssemantik. Transparenz allein entfernt kein
  zugängliches Interaktionsziel; native Controls bleiben daher maßgeblich.
- [Material 3: Motion](https://m3.material.io/styles/motion): gemeinsame Bewegungsrollen und Tokens.
  Nicht als Nachweis ausgegeben, dass federnde Effekte pauschal zu Skydown passen.
- [Rive: Reduced Motion](https://rive.app/docs/editor/accessibility/reduced-motion): Die App muss
  reduzierte Bewegung selbst weiterreichen/behandeln. Rive entscheidet das nicht automatisch.
- [Rive: Preise und Export](https://rive.app/docs/account-admin/pricing): Runtime, Editorplan und
  Exportbedingungen sind getrennt. Kein Abo oder öffentlicher Export durch diesen Auftrag.
- [Airbnb: Lottie Compose](https://github.com/airbnb/lottie/blob/master/android-compose.md):
  lokale Vektoren, Playback und dynamische Farben; keine Gleichsetzung mit allen LottieFiles-Produkten.

Herstellerdokumentation begründet technische Entscheidungen, nicht gemessene Wirkung unserer App.
Zukunftsfähigkeit heißt gepflegte Verträge und nachvollziehbare Abnahme, nicht ein erfundenes
„2027-zertifiziert“-Label.
