# Skydown: sechs Referenzablaeufe

## Freigegebene lokale Rollen-/Membershiptests — 31.10.2026

Die anschliessend ausdruecklich erlaubten Speichertests wurden ausgefuehrt. Dafuer wurde keine Testkopie der eigentlichen Storelogik erstellt: iOS-Rollenstate wurde aus dem SDK-Adapter in `ViewModels/Settings/ManagedUsersStateStore.swift` getrennt; der Membershipstore bekommt `MembershipOpsServing` und UID-Quelle injiziert. SDK-Anbindung liegt im separaten `FirebaseMembershipOpsService`. Android-Rollenwrite und Membershiptransport verwenden die echte SDK-freie `OwnerOperationSession` fuer die gemeinsame Kontextpruefung.

- **Android:** `OwnerOperationSessionTest` mit fuenf Tests, alle bestanden: alte Erfolgsantwort nach A → B → A, Rechteentzug zwischen zwei Schritten (zweiter Dispatchzaehler bleibt 0), gleicher Account mit normalem Metadatenrefresh, unveraenderter Fehler ohne automatische Wiederholung, abweichende SDK-Identitaet vor Dispatch und alter Fehler nach Logout/gleichem Login. Metadaten-/Fehlerfaelle teilen sich einen Test. Getestet wird die produktiv verwendete Kontextgrenze mit kanonischem Sessionstore und simulierter UID-/IO-Quelle, nicht die vollstaendige Firebase-Rollenrepository-Integration. Statische Verdrahtung prueft die drei Kontextchecks im zweistufigen produktiven Rollenwrite.
- **iOS:** nativer Lauf mit echten `AdminUserManagementStore` und `MembershipOpsCommandCenterStore` erfolgreich. Spaete Listenercallbacks und alte Speicherbestaetigungen werden nach Invalidierung verworfen, alte Fehler ueberschreiben keine neue Liste. Ein altes A-Dashboard nach A → B → A kann weder Daten publizieren noch den Busyzustand der neuen Anfrage beenden. Aktuelle Antwort wird angenommen. Alte Hygiene-Speicherantwort erzeugt keinen Erfolg und keine privaten Daten; genau ein Dispatch. Logout verhindert Dispatch. Observerabbau/Listenerstop wird mitgezaehlt.
- Reproduzierbar: `bash scripts/tests/run-roles-membership-local.sh /Volumes/SkyOS-Workspace/IDE/CI-2026-10-31/roles-membership-tests`. Defaults der Testadapter brechen bei versehentlicher IO-Verwendung ab. Die vorhandenen `DocumentID`-/`Timestamp`-Compile-Shims sind kein Firebase-SDK-Verhalten. SDK-Fehlerklassifikation wird im Speicherlauf durch eine explizite Fixture ersetzt und ist dadurch nicht funktional bewiesen.
- Abschliessend iOS-Debugbuild erfolgreich, Android-Debugkompilation/Detekt und fuenf Tests erfolgreich, statischer Gesamtlauf sowie Whitespacepruefung erfolgreich. Bekannte Hinweise: iOS-DVTiPhonePlaceholder und Android-SDK-XML-Versionen. Protokolle auf SSD: `IDE/CI-2026-10-31/roles-membership-tests{,-android,-ios,-static}.log`.
- Grenzen bleiben: Der erste Rollenschritt kann bereits serverseitig erfolgt sein, obwohl die zweite Stufe lokal gesperrt wird. Kein atomarer Gesamtwrite, kein Rollback und kein kompletter iOS-Zweistufen-/Firebase-/Claims-/Rulesnachweis. Weitere Legacy-Settings-Callbacks sowie echte Kauf-/Restorewege bleiben offen. Keine Rollen-/Aboaenderungen, echten Requests, Cloud-/Storeaenderungen, Installation, Commit oder Push; lokal auf main/Yotta.

## Rollen-/Abo-Ownereditoren — weiterer lokaler Schritt 31.10.2026

Rollenlisten und Rollenwrites sind auf beiden Plattformen gegen veraltete Sitzungen abgesichert. Beobachtungs-Generationen verwerfen bereits eingereihte alte Listenercallbacks. Die zweistufige Aktualisierung (`setUserRole`, danach Profil-/Quotenfelder) prueft den Ausgangskontext vor dem zweiten Dispatch und nach Abschluss; eine abweichende Ziel-UID in der Serverantwort wird abgelehnt. Android prueft kanonische SessionLease, aktuellen Ownerstatus und aktuelle Firebase-UID; iOS prueft Ownerrevision und aktuelle Firebase-UID. Alte Speicherantworten duerfen kein neues Konto als erfolgreich gespeichert anzeigen. Die beiden Writes sind damit nicht atomar: Ein Teilerfolg oder verlorener Abschluss muss am Server nachgelesen werden, nicht blind wiederholt werden.

Das iOS-Membership-Singleton leert KPIs, Empfehlungen, Simulationen, Timeline, Hygiene und Busy-/Fehlerdaten bei Ownerkontextwechsel. Callables binden Erfolg und Fehler an die Ausgangssitzung; Entwuerfe werden ueber eine publizierte Zugriffsrevision geloescht. Android-Membership-Callables nutzen einen fokussierten Wrapper mit einem Dispatch, ohne automatischen Mutationsretry, und Session-/Owner-/Abbruchpruefung. Die zusammengesetzte Dashboardabfrage prueft zusaetzlich eine gemeinsame Ausgangslease, damit Resultate mehrerer Calls nicht aus verschiedenen Sitzungen gemischt werden. KPI-, Experiment- und Hygienedaten/Entwuerfe werden beim kanonischen Kontextwechsel zurueckgesetzt.

Read-only Zahlungsreview/Projekt-Outbox: iOS invalidiert den gebundenen Reader bei Kontextwechsel und markiert erneuten Zugriff als zu pruefen, Android erstellt dessen lokale Compose-Instanz pro Sitzungsepoche neu und prueft vor Datenuebernahme die Lease. Diese Oberflaechen erhalten keine neuen Finanzmutationen, Nachsendungen oder Provideraktionen.

**Verifiziert:** Androidkompilation/Detekt sowie statischer Gesamtlauf und Whitespacecheck erfolgreich. iOS-Debugbuild erfolgreich, bekannter generischer DVTiPhonePlaceholder-Hinweis bleibt. Protokolle auf SSD unter `IDE/CI-2026-10-31/roles-subscriptions-*`. Quellverdrahtungsschutz erweitert; keine funktionalen Rollen-/Abo-Tests in diesem Schritt ausgefuehrt, gezielte erneute Freigabe angefragt. Weder statische Guards noch Kompilation beweisen SDK-/Serverberechtigungen, Atomaritaet, echte Kauf-/Restorewege oder alle Legacy-Settings-Callbacks.

**Offen:** gezielte Zustands-/SDK-Integrationstests, serverseitige atomare Rollen-/Quotenmutation samt Konfliktprotokoll, vollstaendige Migration der grossen Membership-Settings-Orchestrierung und aller uebrigen Governance-/Kauf-/Restoreeditoren. Bereits abgesendete Writes koennen trotz lokal verworfener Antwort erfolgt sein. Keine echten Rollen-/Aboaenderungen, Modellaufrufe, neuen Kostenimporte, Cloud-/Storeaenderungen, Installation, Commit oder Push. Lokal auf main/Yotta.

## Katalog-/Finanzeditoren — weiterer lokaler Schritt 31.10.2026

### Schutzumfang

- Android: `ManualFulfillmentViewModel`, `MerchCatalogMaintenanceViewModel` und `FirestoreMerchPriceGateway` erfassen die kanonische SessionLease beim Oeffnen. Vor Verarbeitung von Ergebnissen und an den bestehenden Aktionsgrenzen werden Lease und Ownerstatus geprueft. Der Generationenbeobachter invalidiert den alten Editor dauerhaft; ein erneut angemeldetes A ist kein Fortsetzen der alten A-Sitzung.
- iOS: `OwnerSessionContext` ist eine rein lokale MainActor-Revision mit synchroner Aenderungsmeldung. `AuthManager` invalidiert sie bei UID-, E-Mail-, Rollen- oder Adminstatuswechsel. Normale Name-/Avataraktualisierung loest diese Grenze nicht aus. Katalog-/Finanzstore und Abwicklungsstore erfassen die Revision, beobachten die Meldung und entfernen ihren Observer beim Abbau. Alte Streamereignisse und Rueckantworten duerfen nach Invalidierung keine privaten Daten wiederherstellen.
- Katalogprivatdaten umfassen Produktkosten, Variantenkosten und Finanzuebersichten. Bestehende Katalog-UI-Invalidierung schliesst Editoren und entfernt den CSV-Exportentwurf. Bereits anderweitig gespeicherte/exportierte Dateien werden nicht geloescht und lassen sich nicht zurueckrufen.
- Permission-denied/unauthenticated werden in fokussierten SDK-Fehleradaptern erkannt. iOS-Katalogreads liefern dafuer `accessRevoked`, Schreibaktionen verwenden den Owner-Write-Rahmen. Abwicklung prueft auch Historie und Zustellstatus. Android-Preisgateway benachrichtigt den gebundenen Preiseditor; Android-Katalogpflege und Abwicklung setzen ihren Zustand geschlossen zurueck. Diese Fehler sind kein automatisches Aendern der echten Kontorolle und keine automatische Rechteerweiterung.
- Abwicklungsinvalidierung entfernt Referenzen, Tracking, private Kosten, geladene Revision, Historie, Versandprotokoll und Busyflags. Lokale Bestaetigungen werden verworfen. Gewoehnliche Netzwerkfehler bleiben davon getrennt; neue Schreibaktionen erfordern wieder gueltige Server-/Sitzungsdaten.

### Verifikation und Grenzen

- Android-Debugkompilation und Detekt erfolgreich. 28 lokale Tests bestanden: `MerchPriceEditorTest` 23 bestehende SDK-freie Repository-/Betrags-/Konfliktfaelle und `ProfileOwnerSessionTest` 5 Session-/Statefaelle. Die SDK-gekoppelten Abwicklungs- und Katalog-ViewModels wurden damit nicht vollstaendig funktional getestet.
- Abschliessender iOS-Debugbuild nach den Katalog-/Abwicklungsaenderungen erfolgreich (Exitcode 0); keine Installation oder Archiv-/Storeaktion.
- `xcrun swiftc 'Skydown App/Models/User/OwnerSessionContext.swift' scripts/tests/owner-session-context.swift -o /Volumes/SkyOS-Workspace/IDE/CI-2026-10-31/owner-context-checks` und anschliessender Binarylauf erfolgreich: echte synchrone Benachrichtigung, bleibend veraltete Revision nach Entzug/Wiederherstellung, Observerabbau. Keine echte Auth-/SDK-/Editorintegration im Test.
- Statischer Schutz erweitert um kanonische Rolleninvalidierung, Listenerabbau und SessionLeases. Statischer Gesamtlauf/Whitespacecheck bestanden. Kompilationsprotokolle auf SSD unter `IDE/CI-2026-10-31/finance-session-*`; bekannter generischer iOS-DVTiPhonePlaceholder-Hinweis bleibt.
- Weder lokal verworfene Antwort noch geschlossener Editor beweisen einen zurueckgerollten Serverwrite. Ein bereits abgesendeter Write kann erfolgt sein; keine automatische Wiederholung. Serverberechtigungen und bestehende CAS-/Revisionspruefungen bleiben massgeblich.
- Noch offen: echte schnelle Auth-/Rollenwechsel am SDK, verlorene Commitantworten ueber echte Transportadapter, alle weiteren Governance-/Abo-/Rollen-/Finanzeditoren und visuelle Gesamtparitaet. Keine neuen Kostenabfragen, Cloudkonfiguration, echten Bestellungen/Modellaufrufe, Installation, Commit oder Push.

## Ownereditoren und native Speicherpruefung — lokaler Folgeschritt 31.10.2026

**Umgesetzt:** Chatmoderation und Chat-Betriebseditor entfernen bei erkanntem Konto-/Zugriffswechsel ihre privaten Listen, Auswahl, Cursor und Betriebsdaten. Lokale Bestaetigungen und Notizentwuerfe werden verworfen. Generationen schuetzen neue Requests vor alten Antworten und verhindern eine alte Erfolgsbestaetigung. Android entwertet seine kanonische SessionLease jetzt auch bei Rollen-/Adminstatuswechsel; iOS-Owneradapter propagieren Authwechsel und serverseitige Zugriffsverweigerung. Bekannter Ownerverlust schliesst die iOS-Moderationsoberflaeche. Keine neue Moderation oder Betriebsfreigabe wurde live ausgefuehrt.

Die iOS-Profilbeobachtung hat eine SDK-freie Schnittstelle mit explizitem Entfernen der Registrierung. Der Firebaseadapter bleibt fuer echte Listener verantwortlich. Die echte Profil-ViewModel-Logik wird nun separat mit Speicheradaptern geprueft: gleicher Account behaelt Entwurf; anderer Account entfernt alten Zustand; spaete Galerie-/Uploadantworten setzen weder fremde Daten noch den neuen Busyzustand zurueck; fremde Galerieeintraege werden nicht geloescht.

Der echte iOS-Checkout-Resumestore nutzt mit der Keychainpersistenz denselben extrahierten Codec. Tests pruefen Reservierung vor Request, unbekannten Ausgang, ausdruecklich bestaetigte Schliessung ohne Bestellung, Wiederherstellung, Fremdkonto-/Schema-/Groessen-/Mengenfehler, A → B → A und fehlgeschlagene lokale Speicherung nach bestaetigter Zahlung. Bei letzterem wurde eine falsche Unbekannt-Meldung korrigiert: Die Serverbestaetigung bleibt benannt, waehrend Pending-/Speichersperre und der Schutz vor einem zweiten Kauf bestehen bleiben. Lokale Daten ersetzen keine serverseitige Zahlungspruefung.

### Reproduzierbar und tatsaechlich geprueft

```sh
bash scripts/tests/run-owner-profile-checkout-local.sh /Volumes/SkyOS-Workspace/IDE/CI-2026-10-31/native-memory-checks
```

- Drei native Swift-Laeufe erfolgreich: echte Ownerstores, echtes Profil-ViewModel, echter Checkoutstore samt Modellen/Codec. Ausschliesslich Speicheradapter; Standard-Netzwerkadapter in den Fixtures brechen bei versehentlicher Verwendung ab.
- Die Testmodule `DocumentID`/`Timestamp` sind ausdruecklich Compile-Shims, keine Firebase-Simulation. Im Profiltest ist AuthManager eine Speicherfixture, nicht der produktive AuthManager. Echte Firebase-SDK-Ereignisreihenfolge, Uploads, OS-Picker und Keychainzugriffe werden dadurch nicht bewiesen.
- Android: 15 Tests bestanden (OwnerEditorSessionTest 2, ProfileOwnerSessionTest 5, CheckoutRecoveryExecutionTest 5, CheckoutReturnLinkTest 3). Getestet wurden echter Owner-ViewModel/Sessionstore und vorhandene Checkout-Zustandslogik, keine echten Konten oder Zahlungen.
- Android-Debugkompilation und Detekt erfolgreich; iOS-Debugbuild erfolgreich. Bekannter generischer DVTiPhonePlaceholder-Hinweis bleibt. Statischer Gesamtlauf und Whitespacepruefung erfolgreich; Quellverdrahtungsschutz um Ownereditoren, Profilbeobachtung und Persistenzcodec erweitert.
- Protokolle auf SSD: `IDE/CI-2026-10-31/owner-editors-{android,ios}.log`, `native-memory-checks.log`, `owner-static.log`. Kein Commit/Push, keine Installation, kein Cloud-/Store-Rollout und keine echte Moderations-/Bestell-/Zahlungsaenderung.

**Offen:** Uebrige Owner-/Finanzeditoren sind nicht pauschal vollstaendig abgenommen. Echte SDK-/Berechtigungswechsel, vollstaendiger AuthManager, Provider-/Prozessrueckkehr, Keychainfehler und OS-Picker bleiben Integrations-/Geraetethemen. Die folgenden historischen Abschnitte beschreiben den jeweiligen damaligen Umfang; diese Speicherpruefungen erweitern ihn gezielt, ersetzen keine Gesamtfreigabe.

Lokaler Beginn 31.10.2026; kein Installations-, Push- oder Liveauftrag. Produktmuster werden kombiniert, keine fremde App wird zur Gesamtschablone.

Gemeinsame Richtung: eigene filmische Medienwelt, ausdrucksstarke Orientierung, vertraute Interaktion und ruhige Kontrolle. Vorbilder werden nach Aufgabe verwendet: Medienzusammenhang, respektvolle Kommunikation, uebersichtliche Verwaltung. Keine manipulativen Streaks, erfundenen Signale oder rein dekorativen Daueranimationen.

| Referenzablauf | Gestaltungsziel | Abnahmekriterien, noch offen |
| --- | --- | --- |
| Home → Werk entdecken | Eine aktuelle Geschichte vor dem Funktionskatalog; markante eigene Typografie und Raumstaffelung | Einstieg auffindbar, echte Inhalte, sinnvoller Leerzustand, keine Introblockade |
| Artist → Song → Video | Zusammenhaenge statt voneinander isolierter Listen | Herkunft und echte Zuordnung, Rueckweg/Auswahl erhalten, fehlendes Video ehrlich behandeln |
| Piece → Farbe/Groesse → Bestellung | Editoriale Produktdarstellung, sichtbare Auswahl und ruhige Kaufkontrolle | Variantenbild, Menge, Verfuegbarkeit und Preis konsistent; Fehler ohne Auswahlverlust |
| Chat → Nachricht → Fehlerbehebung | Vertraute Nachrichtenbedienung mit zurueckhaltender Markenpraesenz | Tastatur, Entwurferhalt, Wiederholung und echtes Sendesignal; kein erfundenes Online/Gelesen |
| KI → Ergebnis → naechster Schritt | Absicht erklaeren, Optionen nachordnen; Entwurf von Ausfuehrung trennen | Kosten-/Freigabegrenzen, keine falschen Werkzeugbestaetigungen, Rueckweg ohne Textverlust |
| Owner → aendern → pruefen → speichern | Konsistente Arbeitsoberflaechen, bestaetigte statt angenommene Ergebnisse | Private Daten getrennt, Konflikte, Kontowechsel, Abbrechen und unklare Antworten |

Erster Codebaustein: bestehendes Home-Horizontmotiv auf beiden Plattformen mit vorhandener Hero-Typografie, deckender Leseebene, gerichteter Farbgebung und Abschlusslinie als eigenstaendige Skydown-Signatur aufgewertet. Kein neues Asset, Dienst oder Loop, keine Navigations-/Daten-/Kauflogik veraendert. Der Text bleibt Markenpoesie, keine Tatsachenbehauptung.

Pruefung: iOS-Debugbuild und Android-Debugkompilation/Detekt (14 Aufgaben, 12 Sekunden) erfolgreich; kompletter lokaler statischer Qualitaetslauf und Whitespacepruefung bestanden. Keine funktionalen Tests. Protokolle: `/Volumes/SkyOS-Workspace/IDE/CI-2026-10-31/six-flows-{ios,android,static}.log`. Bekannter generischer iOS-DVTiPhonePlaceholder-Hinweis bleibt; keine globale Warnungsfreiheit behauptet.

Dies ist der Beginn der Umsetzung, nicht die abgeschlossene Umsetzung aller sechs Ablaeufe. Die uebrigen Sequenzen benoetigen weitere konkrete Screen-/Uebergangsarbeit. Fuer jeden Ablauf Normal-, Leer-, Lade-, Fehler- und bestaetigten Erfolgszustand getrennt auf beiden Plattformen abnehmen. Grosse Schrift, Hell/Dunkel, reduzierte Bewegung, Screenreader, Tastatur und Leistung gehoeren zur Abnahme; ein Build allein beweist das nicht.

## Konkrete Uebergangspruefung — 31.10.2026, lokal

Quellenpruefung der sechs Referenzpfade, keine Behauptung einer vollstaendigen Laufzeitabnahme aller Screens. Neue lokale Zustandstests vom Owner ausdruecklich freigegeben. Kein Installieren, Git-Push, Deployment oder echter Kauf/Modellaufruf.

### 1. Home → Werk entdecken

- iOS `HomeView` haelt ViewModel und Praesentationsqueue als State; initiales Laden ist gegen erneutes Erscheinen geschuetzt. Verlassen stoppt Medien, ein Rueckweg startet nichts automatisch. Bestehende Queue verhindert doppelte identische Ziele und uebergibt nach dem Schliessen das naechste Ziel.
- Android `HomeScreen` verwendet die vorhandenen Medien-/Artistcallbacks und begrenzte Medienpriorisierung. Diese Navigation wurde nicht durch neue Dienste oder globale Routen ersetzt.
- Lokal geprueft: echte Swift-Queue mit Artist → Video, doppeltem Ziel und Schliessen; vorhandene Android-Home-Medienpriorisierungstests. Kein neu belegter Queuefehler, deshalb keine spekulative Umstrukturierung.
- Offen: echter Offline-/Leerstart, Scrollposition nach Prozessneustart, schnelle Gesten und gerenderte Backstack-Paritaet. Der Queue-Test beweist keine SwiftUI-Sheetanimation.

### 2. Artist → Song → Video

- Behoben: iOS-Erstvideoaktion auf der Artistseite stoppt jetzt Audiovorschau und Hero-Video wie die alternative Videoauswahl. Zuvor waren die beiden Wege unterschiedlich verdrahtet.
- Behoben: zugehoerige Videolisten klappen nicht mehr bei jeder Aenderung/Reihenfolge ihrer IDs zu. Bei ueberlappenden Inhalten bleiben Aufklappzustand und begrenztes Fenster bestehen; bei vollstaendig anderer Liste werden sie zurueckgesetzt. Android verwendet speicherbaren lokalen UI-State.
- Behoben: Android-Songzeilen und Videogruppen sind an Artist-/Songidentitaet gebunden, nicht nur an ihre Schleifenposition. Listenaktualisierungen sollen keinen Aufklappzustand einem anderen Song zuweisen.
- Bestehende Fehler-/Leer-/Filterleerzustaende und explizites Katalog-Neuladen bleiben erhalten; Neuladen startet keine Wiedergabe.
- Vorhandener Artist-Test war veraltet: Adnan und J3r-ry sind gemaess Produktentscheidung Main Artists und stehen nun auch in der expliziten Testerwartung. Produktionskatalog nicht zum Test passend verkleinert.
- Offen: entfernte/private YouTube-Videos, externe Rueckkehr, Player-Netzfehler und Audio-Unterbrechung auf beiden laufenden Apps. Keine neue Live-Linkverifikation behauptet.

### 3. Piece → Auswahl → Bestellung

- Behoben: iOS initialisiert Farbe/Groesse/Menge nur fuer einen neuen Produkteinstieg statt bei jedem `onAppear`. Rueckkehr aus Unteransichten darf eine vorhandene Auswahl nicht zuruecksetzen.
- Behoben: verschwindet eine Farbe im aktualisierten Katalog, wird keine andere Farbe stillschweigend gewaehlt. Ungueltige Farbe/Groesse werden geleert; Kaufen erfordert eine gueltige Farbe, falls Farben existieren. iOS loescht auch eine inzwischen entfallene Groesse; Android hatte die Groessenpruefung bereits.
- Beide Produktgalerien behalten die sichtbare Bild-URL, wenn sie in der aktualisierten Bilderliste noch existiert; sonst Rueckfall auf die erste Ansicht. Android schliesst seine bisherige Vollbildgalerie bei einem Bilderlistenwechsel weiterhin kontrolliert.
- Vorhandene Checkout-Recovery trennt Statuslesen, Fortsetzen derselben Anfrage und bewusstes Schliessen einer unklaren Anfrage. Keine Zahlungsautoritaet, neuen Request-IDs oder automatischen Wiederholungen hinzugefuegt.
- Offen: Prozessende waehrend Providerzahlung, echter Checkout-Ruecksprung, fehlende Variantenbilder, Warenkorb-/Kontowechsel und geaenderte Serverpreise funktional abnehmen. Diese lokalen UI-Korrekturen sind kein Zahlungsnachweis.

### 4. Chat → Senden → Fehlerbehebung

- Behoben: Empfaengerfeld und Abbrechen sind waehrend einer ausstehenden Kontaktanfrage auf beiden Plattformen gesperrt; auch Wisch-/Backdismiss respektiert den Schreibzustand. Abbrechen vor dem Senden behaelt den Elternentwurf.
- Behoben: bestaetigte Kontaktanfrage und anschliessendes Neuladen werden getrennt. Ein Listenfehler nach Schreibbestaetigung fordert nur Listenaktualisierung, nicht erneutes Senden. Der Empfaengerentwurf wird erst nach bestaetigtem Schreiben geleert.
- Bestehende Nachrichtenentwuerfe bleiben pro Chat im Store/ViewModel; Loeschen nur bei zur Bestaetigung passendem Text. Bestehende Retry-Nachrichten-ID bleibt unveraendert. Keine erfundenen Gelesen-/Onlinebestaetigungen.
- 12 bestehende Backendtests mit reinem In-Memory-Firestore bestanden, darunter Idempotenz/konfligierende Nachrichten-ID, Limits und Zugriffsgates. Dies prueft nicht die neu geaenderten nativen Gesten oder den Anfrage-Refreshcallback.
- Offen: Tastatur/Backgesten, Kontowechsel waehrend laufender nativer Anfrage, Netzunterbrechung und Reconnect auf zwei laufenden Clients; kein neuer Rules-/Push-/Live-Rollout.

### 5. KI → Ergebnis → naechster Schritt

- Behoben: Welcome-Starter ueberschreiben auf beiden Plattformen keinen vorhandenen Entwurf ohne ausdrueckliche Bestaetigung. Ein beschaeftigter Bot laesst keinen Starterwechsel zu. Die bestehende Composer-Starterbestaetigung wird wiederverwendet; Bestaetigen sendet nichts.
- Behoben: automatisches Schliessen des Eingabefensters nur bei fertiger Antwort/FAQ-Antwort, nicht pauschal bei jedem Ende von Busy. Blockiert, wiederholbar, abgesichert und Diagnostik bleiben sichtbar. Neue identische Phasenentscheidung in beiden nativen Enums.
- Behoben: Text-/Visual-Ausnahme stellt den gesendeten Prompt wieder her, sofern der aktuelle Entwurf leer und der urspruengliche Konto-/Anfragekontext noch gueltig ist. Ein neuerer Text wird nicht ersetzt. Keine automatische Neugenerierung und keine neuen Kostenlimits.
- Android `openConversation` blockiert jetzt wie iOS einen Sessionwechsel waehrend der Anfrage statt diese implizit abzubrechen. Vorhandener Entwurf bleibt beim regulären Sessionwechsel erhalten.
- Geprueft: alle elf Phasen mit echtem Swift-Produktionscode sowie zwei Kotlin-Tests. Prompt-Restoration/Bindings zusaetzlich statisch bewacht, nicht mit echtem Provider verifiziert.
- Offen: Blockantwort ohne Exception, partielle Antwort plus Timeout, Kontowechsel und Wiederholung samt Kostenanzeige funktional durchspielen. Wiederhergestellter Text bedeutet nicht, dass eine vorherige Anfrage kostenlos war.

### 6. Owner → Aendern → Pruefen → Speichern

- Bestehende iOS-Produkt-/Kategorieeditoren geprueft: Snapshot-basierter Dirtyzustand, explizites Verwerfen, blockierter Swipe waehrend Dirty/Upload/Save und Fehler ohne automatisches Schliessen. Felder waehrend Save/Upload deaktiviert.
- Android-Preiseditor geprueft: eigene ViewModel-Lebensdauer, bestaetigtes Speichern, Dirty-/Reload-Verwerfbestaetigung, Kontoinvalidierung und Entwurfserhalt bei Fehler. Kein kosmetischer Erfolg aus `busy=false`.
- 23 vorhandene SDK-freie Preis-/Repositorytests pruefen u. a. parallele Editoren, Kontowechsel, verlorene Speicherantwort, Cent-/Waehrungsgrenzen sowie Trennung oeffentlicher Preise und privater Kosten. Keine echten Konten oder Firestore-Schreibvorgaenge.
- Kein neu belegter Fehler in diesen Save-/Discardpfaden; bestehende Schutzmechanismen nicht ersetzt. Volle Android-Katalogfunktionsparitaet bleibt ein separates offenes Thema, insbesondere Kategorie-Referenzprotokoll und Preisplanung.
- Offen: native Dialoggesten, Uploadabbruch, Rechtewechsel, mehrgeraetige Bearbeitung und alle weiteren Admineditoren. Die ausgewaehlten Ownerpfade sind keine vollstaendige Adminabnahme.

## Pruefnachweise und Grenzen dieses Schritts

- Android: 29 gezielte lokale Tests (Bot 2, Preise 23, Home 2, Artistkatalog 2); der erste Lauf fand die oben dokumentierte veraltete Artist-Erwartung, der korrigierte Lauf bestand.
- Swift: elf Botphasen plus Home-/Medien-Praesentationsqueue, SDK-frei mit Produktionsquellen kompiliert und ausgefuehrt.
- Chat-Backend: 12 In-Memory-Tests bestanden, keine Emulator-/Liveverbindung.
- Build-/Quellpruefprotokolle auf SSD: `IDE/CI-2026-10-31/flow-recovery-*`, `flow-chat-local.log`; neuer statischer Rueckfallschutz `scripts/check_reference_flow_recovery.mjs` im bestehenden Qualitaetslauf.
- Abschliessend bestanden: iOS-Debugbuild (bekannter generischer DVTiPhonePlaceholder-Hinweis bleibt), Android-Debugkompilation/Detekt (14 Aufgaben, 14 Sekunden), kompletter statischer Qualitaetslauf und `git diff --check`. Lokal auf `main`, kein Commit/Push in diesem Auftrag.
- Laufzeitsicherheit, echtes Bezahlen, Performance, Screenreader, dynamische Schrift und visuelle 1:1-Paritaet sind dadurch nicht bewiesen. Keine Installation, kein Push, keine Liveaenderung.

## Nachlauf: fachliche KI-Ablehnung und Chat-Verbindungszustand

- Zusaetzlich behoben: auch erfolgreiche Transporte mit Botphase `blocked`/`retryable` stellen einen leeren Eingabetext wieder her. Vorher griff die Wiederherstellung nur bei Exceptions. Gilt fuer Text und Visual auf beiden Plattformen, weiterhin erst nach gueltiger Konto-/Requestpruefung. Reine SDK-freie Phasenfunktion, keine neue Speicherung oder Anfrage.
- Die identische Wiederherstellungsregel belaesst neueren Text unveraendert; fertige Antworten, FAQ und brauchbare Fallbacks befuellen die Eingabe nicht neu. Es gibt keine automatische Wiederholung und keine Aenderung von Budget-/Quota-Freigaben.
- Chat: ein leerer Nachrichtenbereich beruecksichtigt jetzt den Livefehler und laufenden Verbindungsaufbau. Er behauptet bei einem Verbindungsfehler nicht mehr, dass ein neues leeres Gespraech vorliegt. Bestehendes sicherheitsorientiertes Leeren bei Listenerfehlern bleibt unveraendert; ohne Fehlerklassifizierung keine pauschale Wiederanzeige moeglicherweise entzogener Daten.
- Lokale Pruefungen erweitert: vier Kotlin-Tests sowie Swift-Matrix fuer elf Phasen mit leerem, nur aus Leerraum bestehendem und neuerem Entwurf. Im Swift-Lauf weiterhin die echte Home-/Medienqueue. Keine Provider-/Netzwerkaufrufe.
- Androidkompilation/Detekt und vier Tests bestanden (36 Aufgaben, 16 Sekunden); kompletter statischer Qualitaetslauf bestanden. Android-Werkzeughinweis zu SDK-XML v3/v4 vorhanden, kein Kompilierungsfehler; keine pauschale Warnungsfreiheit.
- Abschliessender iOS-Debugbuild ebenfalls erfolgreich; der bekannte generische DVTiPhonePlaceholder-Hinweis bleibt. Whitespacepruefung bestanden.
- Protokolle: `IDE/CI-2026-10-31/flow-rejection-{android,ios,static}.log`. Native Reconnect-/Tastaturgesten und echte Serverantworten bleiben eine Laufzeitabnahme, nicht Ergebnis der SDK-freien Tests.

## Nachlauf: Checkout-Abbruch, Reconnect und Kontobindung

Gezielte lokale Tests hierfuer erneut ausdruecklich freigegeben. Keine Installation, echten Nachrichten/Zahlungen, Liveaenderung oder Git-Push.

### Korrekturen

- Android `verifyPendingCheckout`: `finally` gibt den Recovery-Busyzustand auch bei Coroutine-Abbruch frei. Vorher konnte z. B. das Schliessen der Screen-Coroutine waehrend der Serverpruefung den aktuellen Account dauerhaft sperren. Die Freigabe erfolgt ausschliesslich fuer eine weiterhin gueltige `AppCartStore`-SessionLease; kein Zustand eines inzwischen anderen Kontos wird zurueckgesetzt.
- Android-Statuspruefung und Anfrageabschluss blockieren waehrend `isSubmitting`. Die drei zugehoerigen UI-Aktionen sind ebenso deaktiviert. Auch der Anfrageabschluss besitzt nun den leasegeschuetzten `finally`-Pfad. Gesicherter Pending-Datensatz, Request-ID und Zahlungsautoritaet bleiben unveraendert.
- iOS: Oeffnen der gespeicherten Checkout-URL ist waehrend Statuspruefung/Start deaktiviert. Rueckkehr ist weiterhin nur Anlass zur Serververifikation; weder `success` noch `cancel` setzt einen Zahlungsstatus oder storniert eine Bestellung.
- iOS und Android: Listenerfehler trennen nun die komplette Live-Verbindung mit neuer Generation, statt nur einzelne Listener zu beenden. Verspaetete Callbackdaten einer fehlgeschlagenen Verbindung koennen den Client nicht mehr irrefuehrend wieder als live markieren. Nachrichtenentwuerfe bleiben im Konto-/Chatstore erhalten; fehlerbedingt verworfene Inhalte werden nicht ungeprueft aus dem Cache zurueckgeholt.
- iOS zusaetzlich: synchroner Fehler waehrend Listenerregistrierung beendet auch den erst danach zurueckgegebenen Token. Kein zurueckgelassener Listener nach bereits invalidierter Generation.

### Gepruefte Kontobindung und Grenzen

- Checkout: iOS verwirft Antworten nach `sessionIdentity`-/Resume-Generationswechsel, Android prueft die SessionLease vor Wiederherstellung und Persistenz. Die neue Busyfreigabe verwendet denselben Schutz. Warenkorb und private Kontaktdaten werden in vorhandenen Aktivierungspfaden kontogebunden geladen/zurueckgesetzt.
- Chat: regulaere iOS-Ansicht `.id(uid)`, Android UI `key(uid)` und UID-spezifischer ViewModel-Key; Infrastruktur prueft UID vor/nach Callables und bei Snapshots. Diese Quellen wurden nachverfolgt, nicht als vollstaendiger Auth-Stresstest ausgegeben.
- Offen: schneller A → B → A-Kontowechsel mit ausstehenden Operationen und wiederverwendeten Android-ViewModels, Logout/erneuter Login desselben Kontos, Push-Deep-Link waehrend Kontowechsel und echte Browser-/Prozessrueckkehr. Keine pauschale Bestaetigung aller Kontowechselfaelle.

### Nachweise

- `scripts/tests/chat-reconnect-state.swift`: echter Produktions-`DirectChatStore`, injizierte reine Speicheradapter. Getestet: empfangene Nachricht, Inboxfehler, alte Nachricht nach Fehler, expliziter Reconnect, alter Fehler nach neuem Erfolg, Nachrichtenfehler mit altem Inboxcallback, Entwurferhalt und sofortiger Registrierungsfehler/Tokenabbruch.
- `scripts/tests/checkout-return-context.swift`: 15 Pruefungen des echten `HostedCheckoutReturnContext`, je fuer Erfolg/Abbruch, passende/unpassende Order-/Session-ID, fremder Kontext und fehlende IDs. Das ist Korrelation, kein Test echter Zahlung und kein Test der Android-Coroutine-Abbruchlogik.
- Android-Abbruchpfade, UI-Busyfreigaben und Listenerinvalidierung sind kompiliert und statisch bewacht; vollstaendige native ViewModeltests fuer Cancellation/Accountwechsel fehlen noch. Keine neuen Tests als blosse Nachbildung der Produktionslogik ausgegeben.
- iOS-Debugbuild erfolgreich (bekannter DVTiPhonePlaceholder-Hinweis), Android-Debugkompilation/Detekt erfolgreich (14 Aufgaben, 14 Sekunden), gesamter statischer Qualitaetslauf und `git diff --check` bestanden. Protokolle `IDE/CI-2026-10-31/checkout-reconnect-{ios,android,static}.log`; lokale Testausgaben in `checkout-return-local.log` und `chat-reconnect-local.log`.

## Nachlauf: Android-Abbruchtests und A → B → A

Expliziter lokaler Testauftrag vom Owner; weiterhin ohne Installation, Git-Push oder Liveaenderung.

### Umsetzung

- Die bereits eingebaute Android-Checkout-Busyfreigabe ist jetzt als fokussierter SDK-freier `CheckoutRecoveryExecution` ausgefuehrt und vom echten `CartViewModel.verifyPendingCheckout` verwendet. Er prueft die vorhandene SessionLease, setzt Busy und raeumt bei Erfolg, Fehler oder Cancellation nur die weiterhin aktuelle Sitzung auf. Eine bereits ungueltige Lease startet keinen Read und liefert kontrolliert kein Ergebnis. Request-/Orderdaten und serverseitige Zahlungsautoritaet bleiben ausserhalb dieses Bausteins.
- Fuenf Coroutine-Tests pruefen genau diesen Produktionsbaustein: Abbruch, Fehler, ungueltiger Start, alter A-Abschluss nach A → B → A sowie Cancellation der alten A-Operation bei inzwischen neuer Sitzung. Sie ersetzen keinen vollstaendigen CartViewModel-/Keystore-/Firebase-Integrationstest.
- Neuer identischer Chat-Sitzungsvertrag `DirectChatAccountEpoch` in Swift/Kotlin: beobachtete UID-Wechsel erhoehen die Generation, auch wenn spaeter wieder dieselbe UID aktiv wird. Wiederholte Benachrichtigung derselben UID erhoeht sie nicht; Logout und gleicher Login hingegen schon.
- Beide echten Chat-Callableadapter pruefen nun nicht nur UID, sondern auch die vor dem Aufruf erfasste Generation nach Erfolg und Fehler. Eine alte A-Antwort nach beobachtetem B-Wechsel wird auch dann verworfen, wenn inzwischen wieder A angemeldet ist. iOS entfernt den Authlistener beim Adapterende; Android registriert ihn nur fuer den laufenden Aufruf und entfernt ihn im `finally`. Keine zusaetzlichen Firestore-Abfragen/Modellaufrufe.
- Die Regel setzt beobachtete Auth-Lifecycleereignisse voraus. Tatsaechliche Firebase-Callbackreihenfolge, Token-/Netzwechsel und mehrgeraetige Sitzungen sind durch reine Speicheradapter nicht bewiesen.

### Konkrete Tests

- `CheckoutRecoveryExecutionTest`: 5 bestanden, reale Cancellation mit Coroutines und zurueckgehaltenen Antworten.
- `DirectChatAccountEpochTest`: 3 bestanden (A → B → A, Logout/gleicher Login, wiederholte gleiche UID/fremde UID).
- `DirectChatCancellationTest`: 2 bestanden am echten Android-Chat-ViewModel. Abgebrochene Profilabfrage gibt Busy frei und erlaubt erneutes Laden; Listenerfehler/Reconnect nimmt keine alten Streams an und behaelt den Entwurf. Reine Speicherrepositories, virtueller Scheduler, keine Android-Installation.
- Swift-Prueflauf erweitert: gleicher Epochvertrag mit A → B → A und Logout/gleichem Login sowie die bestehenden Reconnect-/spaeten Callbacktests am echten `DirectChatStore` bestanden. Keine Firebaseverbindung.
- `kotlinx-coroutines-test:1.10.2` ausschliesslich als Testabhaengigkeit; vorhandener SSD-Cache/offline verwendet. Kein neues Laufzeitframework oder externer Dienst.
- Beide Builds erfolgreich, Android-Detekt sowie kompletter statischer Qualitaetslauf und Whitespacepruefung bestanden. Android: 36 Aufgaben, 13 Sekunden. iOS: bekannter generischer DVTiPhonePlaceholder-Hinweis bleibt. Protokolle `IDE/CI-2026-10-31/account-aba-{android,ios,static}.log` und `chat-account-aba-local.log`.

### Noch nicht als abgeschlossen behauptet

- Vollstaendiger CartViewModel mit echten Infrastrukturadaptern, Prozessende/Keystore, Provider-Rueckkehr und echter A → B → A-Authereigniszustellung.
- Wiederverwendung von Android-ViewModels nach Logout/gleichem Login einschliesslich vollstaendiger privater UI-Zustandsbereinigung. Der neue Generationstest verhindert alte Callableantworten, beweist nicht diese gesamte UI-Lebensdauer.
- Alle anderen privaten Featureadapter (KI, Support, Owner) pauschal mit diesem Chat-Sitzungsvertrag umzustellen waere ein eigener Umfang. Bestehende Checkout-/KI-Kontextpruefungen wurden hier nicht durch eine globale Sicherheitsbehauptung ersetzt.

## Nachlauf: private Zustaende wiederverwendeter Chatmodelle und Checkout-Tests

### Zustandsbereinigung

- Beide echten Chatadapter melden beobachtete Authkontowechsel an den Store/das ViewModel. Normales Navigieren und Hintergrundwechsel loesen diese Meldung nicht aus. Es entstehen keine zusaetzlichen Firestore-/KI-Aufrufe; der Authlistener ist lokal und wird entfernt, wenn sein Besitzer endet.
- Android: `clearPrivateState` cancelt die ausstehende Operation, invalidiert Listener, loescht Profil, Gespräche, Nachrichten, Entwuerfe, Auswahl, Cursor, Retryreferenz sowie Fehler-/Ladezustand. Eine neue Operationsgeneration verhindert, dass ein altes `finally` den neuen Ladevorgang beendet. `SessionBoundDirectChatRepository` prueft Generation/Cancellation nach jeder suspendierenden Repositoryantwort, auch bei fehlerhaften oder cancellationignorierenden Testadaptern.
- iOS: dieselben privaten Storefelder werden geloescht; jede lesende/schreibende Rueckantwort wird vor der Zustandsuebernahme gegen die Storegeneration geprueft. Alte Erfolge zaehlen nicht mehr als Erfolg der aktuellen Sitzung; alte Sendedefer duerfen keinen neuen Sendezustand zuruecksetzen.
- Beide Oberflaechen reagieren auf eine Kontorevision: Empfaenger-/Profil-/Suchfelder und Dialoge werden verworfen; ein vorheriger Notification-Einstieg wird nicht erneut geoeffnet. iOS baut den privaten NavigationStack neu auf, Android leert die ausgewaehlte Unterhaltung. Das ist im Code verdrahtet, nicht auf einem laufenden Geraet visuell abgenommen.
- Beide Produktionsmodelle wurden mit reinen Speicheradaptern geprueft. Neu: Privatdaten nach Authwechsel leer, normale Navigation behaelt Entwurf, wiederverwendetes Modell kann erneut laden, alter abgebrochener bzw. trotzdem erfolgreich spaet antwortender Profilread kann weder altes Profil einsetzen noch die neue Busyphase beenden.

### Checkout-Tests und Plattformkorrektur

- Android-Rueckkehrparser aus dem Android-Uri-Adapter in SDK-freie `CheckoutReturnLink`-Validierung ausgegliedert. Kundenpfad bleibt unveraendert; vorhandene Kotlin-Imports bleiben durch Typaliase kompatibel. Wie iOS werden fremdes Schema, Credentials, Ports, zusaetzliche Pfade, doppelte Referenzen und Referenzen ueber 256 Zeichen abgewiesen. URL-Decodierung erfolgt vor Doppelparameterpruefung.
- Drei JVM-Tests mit mehreren Faellen pruefen die echte Parserlogik, einschliesslich kodiertem doppelten Parameternamen und kaputtem Escape. Erfolg/Abbruch liefern nur ein Rueckkehrereignis, keine Zahlungsbestaetigung.
- Swift-Lauf nutzt jetzt zusaetzlich den echten `HostedCheckoutRedirectStore`: sechs ungueltige Linkformen werden verworfen, zugeordnete Erfolg-/Abbruchereignisse erkannt und `clear` getestet. Bestehende 15 Kontextkorrelationspruefungen bleiben enthalten. Keine nachgebildete Parserimplementierung im Test.
- 14 vorhandene lokale Merch-Backendtests bestanden: u. a. Zahlung erst mit passendem gespeichertem Session-/Betrags-/Waehrungskontext, konkurrierende Bestaetigung, abgelaufener Checkout und spaete Zahlung. Reine VM-/Speicherfixtures, keine Stripe-/Firebase-Netzverbindung.

### Pruefung und verbleibende Grenzen

- 16 gezielte Androidtests bestanden (Checkout-Lifecycle 5, Rueckkehrparser 3, Accountepoch 3, echtes Chat-ViewModel 5). Swift-Chatstoretests und echter Rueckkehrparser/Kontext bestanden. Androidkompilation/Detekt (36 Aufgaben, 14 Sekunden), iOS-Debugbuild, gesamter statischer Qualitaetslauf und `git diff --check` bestanden. Bekannter generischer iOS-Platzhalterhinweis bleibt.
- Protokolle `IDE/CI-2026-10-31/private-state-{android,ios,static}.log`, `private-chat-local.log`, `private-checkout-local.log` und `checkout-local.log`.
- Nicht dadurch bewiesen: kompletter nativer Checkout-Store/ViewModel mit Keychain/Keystore und Provider, Prozessende, tatsaechliche Firebase-Authzustellung oder visuelles Schliessen aller Dialoge. Vollstaendige Kontobereinigung anderer Bereiche wie KI/Support/Owner ist kein Ergebnis dieser Chatkorrektur.
- Lokal auf `main`; keine Installation, Commit/Push, Store- oder Liveaenderung.

## Nachlauf: KI/Agent, Support und Checkout-Anfrageabschluss

Fuer diesen Schritt erneut gezielte lokale Tests freigegeben. Kein Modellaufruf, kein echter Kontowechsel/Kauf, keine Installation und kein Live-/Git-Push.

### KI und Agent auf beiden Plattformen

- Belegter Fehler: beim Identitaetswechsel wurde der Verlauf neu gebunden, aber der Eingabetext und alte Usage-/Diagnostikdaten konnten stehen bleiben. Bot und Agent leeren jetzt privaten Eingabetext, sichtbare Nachrichten, Nutzungs-/Fehler-/Ergebnisanzeigen im Identitaetswechselpfad. Gespeicherte eigene Verlaeufe werden nicht geloescht; die bestehende kontogebundene Wiederherstellung bleibt erhalten.
- Agent setzt die unmittelbare Workflow-Ausloesefreigabe zurueck. Es wird kein neuer Workflow gestartet. Android leert ausserdem die alte Task-/Notizliste schon vor der Beobachtung des neuen Kontos, statt sie bis zur neuen Serverantwort sichtbar zu lassen. Alte Task-/Notizcallbacks werden mit eigener Kontogeneration abgewiesen; normales Wechseln eines KI-Chats invalidiert diese Konto-Beobachter nicht.
- Native UI schliesst kontobezogene Eingabe-/Verlaufs-/Notizdialoge und entfernt lokale Anhangsreferenzen. Dateiauswahl-Ergebnisse tragen die Startgeneration und werden nach einem Kontowechsel nicht mehr uebernommen. Android verwirft auch einen ausstehenden Bildspeicherentwurf. Keine Quelldateien, Fotos oder gespeicherten Nutzerverlaeufe geloescht.
- Android verwendet getestete reine `forAccountChange`-Abbildungen in den beiden bestehenden UI-State-Modellen. Drei Tests pruefen private Felder, zurueckgesetzte Automationsfreigabe, unveraenderte Feature-Sperre und stabile Revision bei erster Bindung. Das ist kein vollstaendiger Test der SDK-gekoppelten KI-ViewModels. Swift-KI-Verdrahtung ist statisch geprueft und kompiliert, nicht mit einem Modell ausgefuehrt.

### Support auf beiden Plattformen

- Belegter Fehler: Android-Support-ViewModel und beide Swift-Supportstores besassen keinen expliziten Authreset fuer zurueckgehaltene Instanzen. Accountlistener loesen jetzt das Entfernen von Ticketliste, ausgewaehltem Ticket, Nachrichten, Sendeerlaubnis, Cursor, Status, Retryreferenzen und Fehler-/Busyzustand aus. UI entfernt zugehoerige Entwuerfe/Dialoge bzw. verlaesst die alte Unterhaltung.
- Android cancelt die ausstehende Arbeit und prueft alle Repository-Rueckantworten in einem SDK-freien Support-Sitzungsadapter. Swift prueft die Storegeneration nach suspendierenden Aufrufen und vor Fehler-/Ladeabschluss. Alte Ergebnisse koennen keine neue Sitzung befuellen oder entsperren. Normales Schliessen der Eingabe ist kein Authreset.
- Zwei Tests am echten Android-Support-ViewModel bestanden, einschliesslich cancellationignorierendem altem Listenread und neuer paralleler Busyphase. Swift-Lauf an beiden echten Supportstores mit Speicheradaptern prueft Reset, Wiederverwendung, alte Listenantwort und Busyisolation. Kein Firebase-/Support-Netzwerkzugriff.
- Bestehende Support-Create-/Send-ID-Wiederverwendung bleibt erhalten. Ein unklarer Schreibausgang wird nicht in einen automatischen erneuten Schreibversuch umgewandelt.

### Zusaetzliche gemeinsame Checkout-Tests

- Neuer lokaler Test der echten `merch-checkout-request-closure`: unbekannte V2-Anfrage schliessen und idempotent wiederholen; bestehende bezahlte Bestellung nicht aendern; fremden Owner ablehnen; vorbereitete Anfrage ohne Bestellung ungeklaert lassen; verwaiste Finanzdaten nicht als Nichtbestellung interpretieren; altes Protokoll nicht schliessen.
- Alle sechs bestanden. Der verwendete In-Memory-Transaktionsadapter bekam die fehlende `create`-Semantik inklusive Existenzpruefung/Rollback. Deshalb wurden auch die betroffenen bestehenden Chat-/Supporttests erneut ausgefuehrt: insgesamt 27 bestanden. Das ist kein Firestore-Emulator und kein Nachweis echter Transaktionsrennen.
- Die zuvor geprueften nativen Checkout-Parser und Recovery-Lifecycle bleiben im gezielten Android-Prueflauf enthalten. Keine neue Checkout-/Zahlungsautoritaet und kein Backend-Rollout.

### Nachweise und noch offene Punkte

- 18 gezielte Androidtests bestanden: KI-State 3, Support-ViewModel 2, Chat-ViewModel 5, Checkout-Lifecycle 5, Rueckkehrparser 3. Androidkompilation/Detekt erfolgreich (36 Aufgaben, 19 Sekunden), iOS-Debugbuild erfolgreich, kompletter statischer Qualitaetslauf und `git diff --check` bestanden. Bekannter generischer iOS-DVTiPhonePlaceholder-Hinweis bleibt; Android meldet weiterhin den SDK-XML-Werkzeughinweis v3/v4.
- Protokolle `IDE/CI-2026-10-31/feature-reset-{android,ios,static}.log`, `support-reset-local.log`, `feature-checkout-local.log`. Neuer statischer Verdrahtungsschutz `scripts/check_feature_session_reset.mjs` im Gesamtlauf.
- Offen bleiben echte Firebase-Authereignisreihenfolge, komplette SDK-gekoppelte KI-ViewModels, sichere Checkout-Persistenz mit Keychain/Keystore, Provider-/Prozessrueckkehr und sichtbare Dialog-/Pickerabnahme. Owner-/Profil-/sonstige private ViewModels wurden nicht pauschal fuer fertig erklaert.

## Nachlauf: Profil und Owner-Briefing

Gezielte lokale Profil-/Owner-Pruefungen erneut ausdruecklich freigegeben. Keine echten Profile, Uploads, Loeschungen, Reports oder Serveraufrufe ausgefuehrt.

### Belegte Luecken und Korrekturen

- Android-Profil hielt Bearbeitungs-/Upload-/Ergebnisflags bei Kontoersatz teilweise fest; Galeriecallbacks und suspendierte Profilaktionen besassen keinen passenden Generationstest. `ProfileUiState.forSession` setzt private Form-/Lade-/Ergebnisdaten bei Sitzungswechsel zurueck, behaelt aber einen ungesendeten Entwurf bei normaler Aktualisierung desselben Kontos. Antworten und Galeriecallbacks pruefen Kontogeneration und aktuelle Identitaet.
- Der kanonische Android-`AppSessionStore` besitzt nun eine rein lokale, nicht persistierte Sitzungsgeneration und `SessionLease`. A → B → A bzw. Logout/gleicher Login entwerten alte Leases; normale Metadatenaktualisierung derselben Identitaet tut das nicht. Profilbeobachtung kombiniert Nutzer und Generation, damit sie auch nach zusammengefassten StateFlow-Emissionen einen neuen A-Kontext erkennt.
- Android-Profil-/KI-Zugriffsaktualisierung in `AndroidAuthRepository` publiziert keine alte Rueckantwort mehr in den globalen Sessionstore. `currentUser()` publiziert nicht mehr neben seinem einzigen Aufrufer: `AppContainer.refreshCurrentUser` besitzt diese Publikation und verwirft alte/cancelled Reads. Fehlgeschlagene Abfrage bedeutet nicht mehr automatisch `update(null)`/Logout. Die vorhandene Profil-Synchronisation/Serverautoritaet wird damit nicht als atomarer End-to-End-Vorgang bewiesen.
- iOS-`UserProfileViewModel` bindet Galeriecallbacks, Save/Upload/Delete-Abschluesse, Fehler und Busy-Defer an die Profilgeneration. Neue Identitaet leert alte Statusanzeigen und beendet den alten Bearbeitungsmodus; gleichbleibende Identitaet setzt einen offenen Entwurf nicht mehr bei jeder Profilaktualisierung zurueck. Konkurrierende gleiche Upload-/Saveaktionen werden lokal abgefangen.
- iOS-`AuthManager` prueft bei Profil-/KI-Zugriffsantworten sowie Profilrefresh die urspruengliche Sitzung, bevor er `userSession` und Cache ersetzt. Das verhindert den belegten ungeschuetzten spaeten UI-/Cacheaustausch; es ist keine Gesamtverifikation saemtlicher AuthService-Beobachter.
- Beide Profiloberflaechen verwerfen private Galerieauswahl/Loeschbestaetigung und ausstehende Bildauswahl bei Kontorevision. Spaete Bildergebnisse/aufbereitete Daten duerfen nicht ins neue Profil gelangen. Vor einer Galerie-Loeschaktion muss das gewaehlte Item zudem zum aktuellen Profil gehoeren. Keine bestehenden Nutzerbilder oder Projektdateien wurden geloescht.
- Android-Owner-Briefing verwirft alte Berichte und Fehler anhand SessionLease, aktuellem Ownerstatus und lokalem Requesttoken. Bei Konto-/Ownerstatuswechsel werden Praesentation und ausstehender Token invalidiert. Der Token schuetzt auch eine neue Anfrage nach Statuswechsel vor einem alten Abschluss. iOS hatte diesen Store-Token bereits; sein Verhalten wurde gezielt lokal geprueft.

### Tatsaechliche Pruefung

- Vier Androidtests bestanden: A → B → A-Lease, Metadatenrefresh/Logout, Profilreset mit Busy-/Feedbackdaten und Entwurferhalt beim normalen Refresh. Getestet werden der echte Sessionstore und die echte reine Profil-Stateabbildung, nicht der vollstaendige Firebase-gekoppelte ProfileViewModel.
- Swift-Lauf am echten `HomeFounderBriefingStore`: alter A-Bericht nach Invalidierung wird verworfen, neue A-Anfrage bleibt busy, neue Antwort wird angezeigt; Nichtowner startet keinen Request. Einzige Lokalisierungsfixture liefert Fallbacktext; Service ist rein im Speicher.
- Androidkompilation/Detekt und vier Tests erfolgreich (36 Aufgaben, 19 Sekunden), iOS-Debugbuild erfolgreich, kompletter statischer Qualitaetslauf und Whitespacepruefung bestanden. Bekannter generischer iOS-DVTiPhonePlaceholder-Hinweis bleibt. Protokolle `IDE/CI-2026-10-31/profile-owner-{android,ios,static}.log` und `owner-briefing-local.log`.
- Statischer Verdrahtungsschutz `scripts/check_profile_owner_session.mjs` im Gesamtlauf. Dieser ersetzt keine SDK-/Upload-/Loesch-/Pickerabnahme.

### Weiterhin offen

- Vollstaendige Profil-/AuthManager-Tests mit austauschbarer Infrastruktur, echte Authcallbackreihenfolge und sichere Upload-/Loesch-Rueckwege einschliesslich Betriebssystempicker.
- Uebrige Ownereditoren/Rollen- und Finanzansichten nicht pauschal geprueft; bestehende serverseitige Rollen-/Zahlungsautoritaet bleibt unabhaengig erforderlich.
- Native Checkout-Persistenz/Provider-/Prozessrueckkehr bleibt offen; in diesem Profil-/Owner-Schritt keine weiteren Checkouttests als erledigt ausgegeben.
- Lokal auf `main`, ohne Commit/Push, Installation, Cloud- oder Storeaenderung.
