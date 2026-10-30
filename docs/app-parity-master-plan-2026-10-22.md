# Gesamtplan: iOS und Android auf denselben Produktstand bringen

## Fortschreibung 26.10.2026: Nutzerchatkern

Fortsetzung: Android-Supportqueue und Gespräche sowie Owner-Moderation/Betriebsoberfläche inzwischen ebenfalls lokal implementiert, jeweils erfolgreicher Android-Debug-APK-Build und statische Prüfungen. Keine Geräteabnahme/Installation/Cloudfreigabe. [Supportumfang](android-support-parity-2026-10-26.md), [Ownerumfang](android-chat-owner-parity-2026-10-26.md). Frühere Missing-Listen unten sind historische Befunde, kein Beweis vollständiger oder visueller Gleichheit nach dem Nachziehen.

Das früher fehlende Android-Nutzerchatziel ist jetzt lokal vorhanden: Home-/Settings-Einstieg, Inbox, Profil, Anfrage, Gespräch, Sendebestätigung, Block/Meldung, FAQ und foregroundgebundene Livefenster. Android-Debug-APK und iOS-Debugbuild erfolgreich; keine native Geräte-/Funktionsabnahme oder Auslieferung. Support-Tickets, Owner-Moderation/Operations und Realtime-Kosten-/Rulesrollout bleiben offen. [Feldgenauer Paketumfang und Restpunkte](android-messenger-parity-2026-10-26.md). Die historische Zeile „Android-Ziel fehlt“ weiter unten ist durch diesen begrenzten Nachweis ersetzt, nicht durch eine Gesamtfreigabe.

## Verbindliche Fortschreibung 24.10.2026 – Gesamtüberarbeitung

Der Owner erweitert den Auftrag ausdrücklich um High-End-Art-Direction, Dramaturgie, native Mikrointeraktion und eine visuell zusammenhängende Gesamtwelt. Die frühere Einschränkung „keine weitere allgemeine Modernisierung“ weiter unten wird dadurch aufgehoben; keine Funktionsreduktion und kein Frameworkwechsel ohne begründeten Nutzen. Dieser Plan bleibt der gemeinsame Abschlussplan, nicht ein weiterer unabhängiger Neustart. „100 Prozent“ ist ein Ziel über alle vereinbarten Bereiche, kein bereits gemessener Status.

### Abdeckungsstand und Quellen

- Shell-Routen erneut gelesen: fünf iOS-Tabs plus Chat/Settings/Profil/Cart/Login-Modals; Android neun NavHost-Ziele plus zustandsbasierte Dialoge. Das ist noch keine vollständige Unterseiten-/Rollenaufnahme.
- `app-source-coverage-2026-10-24.json` indexiert 142 Swift-Dateien unter Views und 27 Kotlin-Dateien unter ui/screen. Dateizahl ist nicht Screenzahl: Unterkomponenten, Hilfsdateien, tote Quellen und mehrere Oberflächen je Datei sind möglich. Andere Komponenten-/Serviceordner werden davon nicht vollständig erfasst. Indexierung ist ausdrücklich kein Audit aller 169 Inhalte.
- Vorhandene Routenmatrix und Funktionslücken aus `parity-route-inventory-2026-10-22.md` und `parity-functional-status-2026-10-22.md` bleiben offen, bis Quell-/Build-/Abnahmenachweis sie konkret ersetzt.
- Neue Content-/Brand-/Motion-/Layout-Pakete stehen chronologisch in `modernization-execution-checklist.md`. Sie sind nicht automatisch im Store-Build 10057 enthalten. Der verworfene HTML-Designentwurf ist keine visuelle Produktreferenz.

### Bereichsbezogene Abschlussliste

Alle Bereiche sind **offen**, bis Daten-/Funktionsvertrag, native Darstellung, relevante Builds und versionsbezogene Betreiberabnahme vorliegen. Bestehender Code ist teilweise umfangreich vorhanden; „offen“ bedeutet nicht „neu bauen“.

| Bereich | Vollständiger vertikaler Abnahmeumfang | Bekannter Schwerpunkt |
| --- | --- | --- |
| Start/Shell | OS-Splash, Arrival, Gast/Auth, fünf Tabs, Deep Links, Back, Wiederaufnahme | aktuelle installierte Referenz erfassen; keine erdachten Screens |
| Home/Entdecken | Hero, Medien, Servicekapitel, People, Ownerworkflow, leere/fehlerhafte Daten | Android Musik-/Video-Direktziele in diesem Paket korrigiert; Gesamtabnahme offen |
| Musik | Künstlerleiste, Suche, Fokus, Songs, Clips, Player und Rückweg | kontinuierliche Leiste neu; Player-/Rückkehrverhalten prüfen |
| Artist/Mitwirkende | Profil, Credits, Releases, Videos, Kontozuordnung, Bearbeitung | Artist, gefilmte Person und Geschäftspartner nicht gleichsetzen; Blank/Angelique/Lisa korrekt einordnen |
| Film | Kategorien, Suche, Seiten, Player, Vollbild, Original, Equipment, Kooperation, Ownereditor | alle erreichbaren Unterflächen und Rechte feldgenau vergleichen |
| Studio | Nicma-Profil, Angebote, Beats, Projektanfrage, Upload, Rückwege | keine zusätzliche Sackgasse oder doppelte Angebotsseite |
| Käufer-Shop | Kollektion, Detail, Farb-/Größenbild, Menge, Guide, Lieferhinweise | tatsächliche Farbansicht und verkäufliche Auswahl bis Warenkorb abnehmen |
| Owner-Shop | CRUD, Kategorien, Medien, Varianten, private Kosten, Kalkulation, Readiness, Öffnen/Schließen | Android-Privatkosten und Freigabe nicht vollständig; keine unbekannten Kosten als null |
| Checkout | Kontakt, Versand, MwSt.-Darstellung, Serverquote, Provider, Abbruch, Recovery | keine doppelte Bestellung, Zahlung nur aus verifiziertem Serverstatus |
| Bestellungen | Kundendetail, Mail, Belege, Ownerbenachrichtigung, manueller POD-Auftrag, Tracking | Rechnungs-/Steuerangaben und Shopfreigabe weiterhin echte Voraussetzungen |
| Nutzerchat | Einstieg, Inbox, Empfänger, Thread, Block/Melden, Verlauf, Rechte | Android-Ziel fehlt; Push/Ungelesen und Backendfreigabe separat offen |
| KI/Agent | Hub, Streaming, Verlauf, Quoten, Anhänge, Export, Retry, Kontowechsel | kein allgemeiner Rechnungskosten-Cap aus 15-EUR-Policy ableiten |
| Profil | Stammdaten, Links, Avatar, Galerie, Upload, Teilen, Speichern/Verwerfen | Datenschutz, Medienrechte und Uploadreste |
| Settings | Appearance, Benachrichtigungen, Konto, Tools, Membership/Restore, Legal, Support | nicht nur Root-Seite, jedes Untermenü und jede Rolle erfassen |
| Owner/Administration | Hub, Rollen, Artistzuordnung, Systemeinstellungen, Reviews, Moderation | serverseitige Rechte und sichere Kontobindung |
| Systemzustände | Offline, Fehler, leer, Laden, Konflikt, Berechtigungsentzug, Tastatur, große Schrift | pro Flow statt einer generischen globalen Erfolgsmeldung |

### Durchgängige Qualitätsgates

1. **Bedeutung:** Aktionen nennen tatsächliche Ziele; Metapher, belegte Fakten und öffentliche Credits sind getrennt.
2. **Gestaltung:** vorhandene Skydown-Logos/Wolkenwelt weiterführen; semantische Tokens, Typografie und Ebenen auf beiden Plattformen; echte aktuelle App-Aufnahmen statt Fremdmockup als Nachweis.
3. **Interaktion:** native kurze Reaktionen, kein Autoplay beim Browsen, kein Warten auf dekorative Animationen; Reduce Motion/Transparency und Screenreader berücksichtigen.
4. **Layout:** große Schrift, lange Texte, Safe Areas, kurze Fenster und Tastatur; horizontale Artist-/Medienlisten bewusst erhalten; iPhone-Landscape nicht ungeprüft global aktivieren.
5. **Daten/Sicherheit:** accountgebundener State, Rechte/Backendautorität, bestätigte Geldbeträge, keine privaten Kosten im öffentlichen Katalog; kein automatischer Live-Rollout.
6. **Leistung:** tatsächliche Bildrate, Speicher, Energie, Listener-/Playerlebensdauer und Medien-Traffic noch zu messen. Statische Vereinfachung ist kein Messergebnis.
7. **Abnahme:** Source-Commit, beide Buildnachweise, betroffene Backendversion und visuelle/funktionale Owner-Abnahme getrennt protokollieren. Tests bleiben gemäß Owner-Vorgabe beim Owner; Installieren und Veröffentlichen benötigen entsprechenden Auftrag.

### Erstes Ausführungspaket dieser Fortschreibung

Android-Home-Musik-/Videoaktionen hatten gegenüber iOS kein eigenes Bereichsziel: beide scrollten zum selben Mediencluster. Neue optionale Callbacks werden in der Shell auf music/video verdrahtet; Home stoppt beide lokalen Player und setzt ihre aktiven Kennungen vor dem Wechsel zurück. Hero, Utility-Einstieg und Musik-Fallback im People-Bereich verwenden dieselben Ziele. Standalone-Verwendungen ohne Callback behalten den bisherigen lokalen Scrollfallback. Keine neue Route, kein Autoplay, keine Änderung der Kontorechte. Native End-to-End-Abnahme bleibt offen; dieses Paket schließt nicht den gesamten Home-Bereich ab.

Nächste inhaltliche Arbeit: P0-Unterseiten-/Rollenaufnahme weiter vertiefen, P1/P2-Zuverlässigkeitslücken vor Verkaufsfreigabe schließen und P3-Medienfluss vollständig abgleichen. Vorhandene dokumentierte Implementierungen prüfen, nicht blind erneut bauen. Alle übrigen Bereiche bleiben im obigen Umfang verpflichtend.

Stand: 22.10.2026. Referenzcommit vor diesem Plan: `eda43a2` auf `main`.
Arbeitskopie: `/Users/yangd.nashblank/SkyOs-App-local-20261021`.

## 1. Ziel und verbindliche Regeln

Beide Apps sollen dieselbe Marke, Inhalte, Navigation und nutzbaren Funktionen
für dieselben Kontorollen bieten. iOS ist die bestehende Produkt-/Designreferenz,
nicht die Rechtfertigung dafür, einen bekannten Fehler auf Android zu kopieren.
Gemeinsame Fehler werden auf beiden Seiten korrigiert.

1:1 bedeutet hier dieselben App-Screens, Informationshierarchie, Aktionen,
Zustandsübergänge, Rollenrechte und Datenverträge. Betriebssystemdialoge,
Tastatur, Safe Areas, Systemschrift-Rasterung und Store-Zahlungsdialoge bleiben
nativ. Diese unvermeidlichen Unterschiede werden dokumentiert, nicht versteckt.

- Keine weitere allgemeine Modernisierung oder neue Frameworks während des Abgleichs.
- Ein Bereich ist nicht fertig, weil Farben gleich sind oder ein Build erfolgreich ist.
- Der visuelle Betreibercheck wird anerkannt. Er ist nicht pauschal zu wiederholen;
  die zugehörige Version und offene/neue Screens müssen aber zuordenbar werden.
- Neue Änderungen gelten nicht automatisch als visuell oder funktional abgenommen.
- Betreiber führt Funktionstests durch; keine automatischen Funktionssuiten ohne
  erneute Freigabe. Statik und Kompilierung bleiben erlaubt.
- Quelltext, GitHub, Installation, Firebase-Rollout und Storefreigabe sind getrennte
  Schritte. Keine automatische Shopöffnung, echte Zahlung oder Produktionsbestellung.
- Auf `main` arbeiten, bestehende Daten/Referenzen erhalten. Keine Shopify-Rückkehr.

## 2. Abschlussstatus statt pauschaler Prozentzahlen

Jeder Bereich erhält fünf getrennte Nachweise:

1. **Verglichen:** tatsächliche iOS- und Android-Einstiegspunkte, Unterseiten,
   Dialoge, Rollen und Datenadapter erfasst, keine übersehene vorgeschaltete Seite.
2. **Implementiert:** alle festgestellten Unterschiede geschlossen oder ausdrücklich
   als notwendige native Abweichung akzeptiert.
3. **Technisch geprüft:** relevante Statik und beide betroffenen Plattformbuilds
   erfolgreich; Backend-/Indexabhängigkeiten bekannt.
4. **Abgenommen:** Betreiber bestätigt die betroffene Version visuell/funktional;
   fehlende Szenarien bleiben sichtbar.
5. **Ausgeliefert:** konkrete installierte bzw. veröffentlichte Version dokumentiert.

Aktuell ist kein Gesamtabschluss nach diesen Kriterien nachgewiesen. Bestehende
Implementierungen werden weiterverwendet; nicht alles wird neu gebaut.

## 3. Reihenfolge der zusammenhängenden Arbeitspakete

### P0 — Bestandsaufnahme und gemeinsamer Vertrag

- [ ] Alle tatsächlich erreichbaren Routen aus iOS-Shell und Android-Shell erfassen:
  Tab, Home-Kachel, Deep Link, Profil, Settings, Owner, Dialog und Rückweg.
- [ ] Pro Route Gegenstück und Rollenzugang notieren: Gast, Kunde, zugeordneter Artist,
  freigeschalteter Creator, Owner. Zugeordneter Artist ist nicht automatisch Admin.
- [ ] Verwendete Firebase-Felder, Callable-Namen, Featureflags und Storeprodukte
  vergleichen; notwendige Index-/Rules-/Backendversionen als Releaseabhängigkeit führen.
- [ ] Zuvor visuell geprüfte Version/Screens soweit bekannt übernehmen; unklare
  Version als unklar markieren, nicht den Betreibercheck verwerfen.
- [ ] Die unten stehende Bereichsmatrix mit konkreten Screens/Unterseiten vervollständigen.

Abschluss: Jede erreichbare Oberfläche hat einen Vergleichseintrag; keine
generischen Restpunkte wie „Settings usw.“ ohne einzeln auflösbare Aufgaben.

### P1 — Commerce-Zuverlässigkeit vor weiterer Verkaufsfreigabe

Vorhanden: Android sichert Anfrage-/Bestell-/Sessionreferenzen verschlüsselt,
prüft Serverdaten und sperrt ungeklärte Vorgänge. Das ist noch keine vollständige
iOS-Wiederaufnahme.

- [ ] Minimale Warenkorb-/Varianten-/Mengenauswahl accountgebunden persistent sichern;
  keine privaten Kosten oder lokale Zahlungsautorität speichern.
- [ ] Vor Netzaufruf Auswahl und Anfrage-ID atomar sichern. Keine zweite Anfrage
  bei Responseverlust, Neustart, Doppeltipp oder unklarem Vorgang starten.
- [ ] Gesicherte Auswahl aus aktuellem Katalog revalidieren: IDs, Farbe/Größe, SKU,
  Währung, Menge, Sichtbarkeit, aktuelle Preise und Liefer-/Versandbedingungen.
- [ ] Unterschied zwischen Checkout fortsetzen, Auswahl erneut prüfen und
  unangenommene Anfrage schließen auf beiden Plattformen identisch machen.
- [ ] Account- und Sessiongenerationen gegen verspätete Antworten prüfen, auch
  Abmelden/erneutes Anmelden mit derselben UID berücksichtigen.
- [ ] V2-Backendkompatibilität separat lesend verifizieren; fehlende Deployments
  benennen. Kein Legacy-Fallback zur Umgehung unbekannter Statuswerte.
- [ ] Bestellliste/Detail, Zahlungsstatus, Lieferstatus, Belege, Benachrichtigungen
  und manueller POD-Fulfillment-Flow auf gemeinsame Verträge bringen.

Abschluss: Keine Zahlung aus Redirect ableiten, keine Bestellung still duplizieren,
keinen Warenkorb bei Absturz verlieren. Operatorabnahme für Responseverlust,
Abbruch, Neustart, Konto-/Schlüsselwechsel und verspäteten Webhook bleibt erforderlich.

### P2 — Vollständige Owner-Katalog- und Preisverwaltung

Vorhanden: Entwürfe, Texte, Kategoriepflege/-zuordnung, bestehende und zusätzliche
Varianten, Produkt-/Farbbilder, Titelbild, Archivierung und Größentabellen.

- [ ] Feldgenauen Abgleich mit iOS-Editor abschließen: Reihenfolge, Featured,
  Badge, Collab-Zuordnung, Liefer-/Bestandsfelder und Quellenhinweise.
- [ ] Private Kostendokumente getrennt laden/speichern; Originalversionen von
  öffentlichem Produkt und privater Kalkulation gemeinsam prüfen.
- [ ] Gleiche monetäre Rechenregeln übernehmen: Währung/Rundung, Kundenbrutto,
  Nettobasis, MwSt., Lieferantenkosten, Versand je Stück/Mehrstück, Gebühren und
  Reserven. Unbekannte Ansätze blockieren Freigabe statt Nullannahmen.
- [ ] Deckungsbeitrag als Deckungsbeitrag bezeichnen, nicht als garantierten Gewinn.
  Historische Bestellbeträge bleiben unverändert.
- [ ] Preis-/Verkaufsfreigabe an dieselben Readinessbedingungen binden; Owner kann
  den Shop bewusst öffnen/schließen, aber fehlende Voraussetzungen nicht verstecken.
- [ ] Tabellenstruktur bestehender Guides ändern können; keine automatische
  Verifikation oder erfundene Maße.
- [ ] Kategorieausblendung/-löschung erst mit konfliktfestem Produktreferenzprotokoll.
  Bis dahin Sperre als bekannte Einschränkung führen.
- [ ] Uploads operationsgebunden bereinigen; nie gemeinsam verwendete Bilder
  anhand einer URL blind löschen. Fehlversuch, Retry und Abbrechen vollständig halten.
- [ ] Ownerrechte bei Entzug/Kontowechsel invalidieren; Serverdaten statt Cache als
  Bearbeitungsgrundlage. Offene Entwürfe nicht unbemerkt überschreiben.

Abschluss: Derselbe Owner kann auf beiden Plattformen denselben Katalog vollständig
pflegen und nachvollziehbar freigeben, ohne private Finanzdaten öffentlich abzulegen.

### P3 — Musik, Artist und Video als ein zusammenhängender Flow

- [ ] Musik direkt ohne Althub; gleiches Masthead, Künstlerseiten, Fokus, Suche,
  Paginierung und Auswahlfeedback. Studio bleibt von dort erreichbar.
- [ ] Suche auf denselben Artist-/Songfeldern; gleiche Leer-/Lade-/Fehlerzustände
  und Rückwege. Artistzuordnung und Editorrechte identisch.
- [ ] Song-/Videoverknüpfungen nach denselben stabilen IDs/Metadaten statt nur
  zufälligem Titelgleichklang auflösen; Titel-Fallback ausdrücklich begrenzen.
- [ ] Gleiche Kategorie-/Kanal-/Artist-/Song-/Formatfilter, Ergebniszählung,
  Reset, Sortierung und Sechserseiten auf den jeweiligen Seiten.
- [ ] Videoreihenfolge, Hero, Player, ausklappbare Filmliste, Rechner, Equipment,
  Kooperationen und Ownereditor einschließlich Save-/Fehlerverhalten abgleichen.
- [ ] Immer nur ein aktiver Player; Wechsel, Hintergrund, Dialog und Rücknavigation
  beenden/pausieren Audio konsistent. Spotify/YouTube-Fallbacks verständlich machen.
- [ ] Lokalisierte Texte, Vorschaubilder, Mikrofeedback und Reduce Motion abschließen.

Abschluss: Artist → Song → zugehöriges Video → zurück funktioniert gleich;
Katalogwachstum führt nicht zu endlosen ungefilterten Listen.

### P4 — Nutzerchat und KI

- [ ] Android-Nutzerchat an vorhandene iOS-/Backendverträge anbinden: Einstieg,
  Inbox, Suche/Empfängerwahl, Thread, Versandstatus und Paginierung.
- [ ] Blockieren/Melden, Moderationsgrenzen, Lösch-/Aufbewahrungsverhalten und
  fehlende Rechte vollständig darstellen; keine allgemeine Owner-Mitlesefunktion.
- [ ] Featureflags und Zugriffskontrolle angleichen; keine Liveaktivierung allein
  durch Sichtbarkeit eines Buttons. Push/Ungelesen als eigene Restfunktion erfassen.
- [ ] KI: gleiche Einstiege, Verlauf, Cursorseiten, Streaming, Abbruch/Retry,
  Anhänge, Freigaben, Quoten und Budgetmeldungen.
- [ ] Agent und Bot trennen, accountgebundene Historie und Operationen nicht
  zwischen Konten mischen. Gleiche Export-/Teilenfunktionen.
- [ ] Owner-KI-Budget aus vorhandener Policy übernehmen; nicht als globale
  Firebase-/Providerrechnungskostenobergrenze darstellen.

Abschluss: Featureumfang und Schutzverhalten entsprechen iOS; Abweichungen wie
noch fehlende Pushzustellung bleiben explizit, nicht als „Chat fertig“ versteckt.

### P5 — Home, Profil, Settings, Auth, Studio und übrige Screens

- [ ] Home: Hero, Medien, Servicekapitel, Direktziele, Owner-Workflow und
  bekannte Route-/Back-Zustände angleichen.
- [ ] Settings: Bereichsmenü, Reihenfolge, Profil, Mitgliedschaft, Restore,
  Berechtigungen, Datenschutz, Support, Owner-/Creatorwerkzeuge feldgenau abgleichen.
- [ ] Profil: Identität, Links, Bearbeitung, Avatar, Galerie, Aktivität,
  Uploadstatus, Bestätigungen und Rechte; bereits umgesetzte Acht-Medien-Seiten und
  Großschriftanpassungen berücksichtigen.
- [ ] Anmeldung/Registrierung/Passwort- und Kontoaktionen: Validierung,
  Ladefehler, Sessionwechsel, Zustimmungen und Destruktivbestätigung.
- [ ] Artistkonten ausschließlich über Owner-Zuordnung; Nicma-Artistprofil und
  Studio-Angebote/Beats/Anfragen nicht in falsche Einstiege duplizieren.
- [ ] Produktionsrechner, Projekte/Anfragen, Ownerhub, Subscription Review,
  Legalansichten und externe Links/Teilen vollständig aufnehmen.
- [ ] App-Arrival und OS-Splash unterscheiden; gleiches Logo/Markenlayout im
  steuerbaren Appbereich, native Splashgrenzen dokumentieren.

Abschluss: Keine zusätzliche Android-Zwischenseite, kein verwaister Button,
keine nur optisch dargestellte, aber unverdrahtete Aktion.

### P6 — Gemeinsame Komponenten, Qualität und Hygiene

- [ ] Tokens für Typografie, Abstände, Radius, Farben, Iconflächen und Motion
  auf tatsächliche Verwendung prüfen; vorhandene Guards weiterführen.
- [ ] UI-Komponenten ohne Firebase-/Paymentlogik; Fokusmodule statt weitere
  Catch-all-Dateien. Tote Hub-/Editorhelfer nach Verwendungsprüfung entfernen.
- [ ] Texte lokalisieren, echte Iconlabels/Lesereihenfolge und Mindesttouchflächen
  prüfen; lange Namen, große Schrift, Light/Dark und Reduced Motion berücksichtigen.
- [ ] Lade-/Leer-/Fehler-/Offline-/Speicher-/Konfliktzustände pro Feature abschließen.
- [ ] Upload-/Listener-/Playerlebensdauer, Account-Cleanup, geringe Medienlast und
  paginierte Datenwege prüfen. Keine neuen Dauerlistener ohne Bedarf.
- [ ] Aggregate Statik, Android Releasebuild und vollständigen iOS-Build ausführen;
  verbleibende Warnungen/Abhängigkeiten dokumentieren. Keine ungefragten Testsuiten.

Abschluss: Keine bekannte Buildblockade oder neu eingeführte Schichtverletzung;
„kompiliert“ wird weiterhin nicht als Sicherheits- oder Funktionsnachweis verkauft.

### P7 — Betreiberabnahme, Installation und Release

- [ ] Ein eindeutig versioniertes Prüfpaket für beide Plattformen herstellen.
- [ ] Frühere visuelle Freigaben auf zugehörige Bereiche übernehmen; nur neue,
  veränderte oder noch unklare Bereiche gezielt erneut prüfen lassen.
- [ ] Operatorcheckliste für kritische Rollen-/Zahlungs-/Upload-/Chatabläufe
  bereitstellen und Ergebnisse aufnehmen; ungeprüfte Punkte nicht abhaken.
- [ ] Backend-/Rules-/Indexrollout separat freigeben und danach Versionen prüfen.
- [ ] Android/iOS passend installieren, erst bei entsprechendem Auftrag.
- [ ] GitHub/Buildnummern/Release Notes und bekannte native Abweichungen angleichen.
- [ ] App-Store-/Play-Update erst nach bewusster Freigabe; keine automatische
  Ersetzung laufender Reviews oder Shopöffnung aus diesem Plan ableiten.

Abschluss: Keine offenen kritischen Paritätsfehler; beide freigegebenen Versionen
sind identifiziert. Erst dann „1:1 im vereinbarten Umfang“ melden.

## 4. Vollständige Bereichsmatrix für die Abarbeitung

Alle Zeilen sind initial **teilweise/unvollständig**, nicht „nicht vorhanden“.
Die bestehende Implementierung und bisherigen Betreiberchecks werden übernommen.

| Bereich | Zu erfassende Unterflächen | Hauptrestpunkt |
| --- | --- | --- |
| Start/Shell | OS-Splash, Arrival, Intro, Tabs, Deep Links, Back | tatsächliche Einstiege/Zustandswiederkehr |
| Home | Hero, Medien, Servicekapitel, Owneraktionen | verbleibende Komposition/Workflow |
| Musik | Artistwahl, Suche, Fokus, Songs, Clipmenü | Verknüpfung/Player-/Suchverhalten |
| Artist | Profil, Releases, Videos, zugeordneter Editor | Rechte/Editor-/Medienparität |
| Video | Hero, Filter, Player, Ausklappbereiche, Ownerbibliothek | Feld-/Save-/Playbackdetails |
| Studio | Nicma, Angebote, Beats, Upload, Anfrage | gleicher Einstieg/End-to-End-Flow |
| Shop Käufer | Kollektion, Suche, Details, Farbe/Größe/Menge, Guide | Readiness/Detail-/Statusgleichheit |
| Shop Owner | Produkte, Varianten, Bilder, Kategorien, Kosten, Freigabe | private Kalkulation/Publikationsschutz |
| Warenkorb | Auswahl, Versand, Formulare, Checkout, Recovery | vollständige Persistenz/V2-Abnahme |
| Bestellungen | Liste, Detail, Zahlung, Belege, Fulfillment | native-/serverseitiger Statusabgleich |
| Nutzerchat | Inbox, Empfänger, Thread, Meldung, Blockierung | Android-Umsetzung/Schutzvertrag |
| KI/Agent | Hub, Bot/Agent, Verlauf, Anhänge, Export, Budget | Android-History/Streaming/Recovery |
| Profil | Identität, Bearbeiten, Medien, Aktivität, Links | verbleibende Detail-/Uploadzustände |
| Settings | Konto, Werkzeuge, Verwaltung, Appearance, Notifications | restliche Felder/Aktionen |
| Auth/Membership | Login, Registrierung, Kontoaktionen, Abo/Restore | Provider-/Session-/Entitlementgleichheit |
| Sonstige | Legal, Produktion, Projekte, Ownerhub, Reviews, Share | lückenlose Route-/Endzustandsaufnahme |

## 5. Arbeitsweise ab jetzt

Ein Arbeitspaket wird möglichst als vertikaler Flow umgesetzt: Datenvertrag →
Adapter/State → Oberfläche → Fehler-/Rückwege → Statik/Build → dokumentierter Rest.
Nicht nach jedem einzelnen Button stoppen. Verhindert eine reale Abhängigkeit
den Abschluss, werden unabhängig umsetzbare Punkte fortgesetzt; fehlende
Veröffentlichungsautorität wird nicht durch lokale Annahmen ersetzt.

Jeder Zwischenstand nennt: abgeschlossenes Paket, konkrete verbleibende Lücken,
Prüfnachweis, Commit und Installations-/Deploymentstatus. Keine erfundene
Gesamtprozentzahl und keine Behauptung, dass dieser Plan bereits umgesetzt sei.

Nächster Ausführungsblock: **P0-Routenvertrag und P1-Auswahlpersistenz**; danach
P2-Privatkosten/Readiness vor einer Verkaufsfreigabe, anschließend P3–P6.
P7 ist ein separates Auslieferungsgate, kein automatisch autorisierter Rollout.
