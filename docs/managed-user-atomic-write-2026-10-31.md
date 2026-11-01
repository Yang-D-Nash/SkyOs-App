# Rollen und Kontingente: atomarer Profilwrite

Stand 31.10.2026, ausschliesslich lokal auf Yotta/main. Kein Deployment, keine Installation,
kein Commit/Push. Dies ist keine globale Auth-/Abo-/Releasefreigabe.

## Fuer Owner und Nutzer

### Dauerhafte Projektionssperre — lokaler Folgecheckpoint

Managed- und Legacywriter reservieren vor dem Claimsversand transaktional
`managedRoleProjections/{uid}`. Pro Zielkonto existiert ein privates Fence-Dokument
mit Modus, Auftragskennung, eindeutigem Versuch und Zustand. Default-deny-Rules
verwehren Clientzugriff einschliesslich Ownerclient; getesteter Admin-SDK-Code
allein schreibt diese Betriebsdaten. Es gibt keine Hintergrundabfrage oder TTL.

- `running`: Der Versuch kann noch laufen. Identische und andere Requests duerfen
  keine weiteren Claims senden. Die Sperre wird niemals automatisch wegen Alters gestohlen.
- `confirmed`: Der Auth-Aufruf hat erfolgreich geantwortet, der Profilabschluss
  ist aber fehlgeschlagen. Nur derselbe Auftrag darf den Firestoreabschluss nachholen,
  ohne einen erneuten Auth-Aufruf. Abschluss prueft Fence-Versuch/Modus/Auftrag,
  Profilrevision/Rolle und Lifecycle. Eine alte Antwort darf keine andere Sperre schliessen.
- `uncertain`: Der Provideraufruf hat keinen sicher bestaetigten Ausgang. Kein
  automatisches Neuversenden oder Entsperren. Bei Prozessabbruch kann auch `running`
  stehenbleiben. Diese Faelle erfordern manuelle Ownerdiagnose, nicht Loeschen der Sperre.
- `complete`: Profilabschluss und Fence-Abschluss wurden gemeinsam transaktional
  bestaetigt. Spaetere andere revisionierte Auftraege koennen beginnen.

Ein erfolgreicher Legacyabschluss schreibt `managedSettingsRevision=1` und `synced`.
Schon die Reservierung markiert das Legacyprofil als `pending`, damit alte Adminrechte
waehrend des Claims-/Profilzwischenraums nicht ueber die kanonischen Gates weitergelten.
Damit wird der betreffende Account an die verwaltete Versionsgrenze uebergeben;
spaetere andere Rollenbefehle ueber den alten Endpoint werden abgelehnt. Profile/
Kontingente bleiben erhalten. Das ist vor einem spaeteren Rollout mit alten Clients
und Bootstrap-/Loginpfaden zu pruefen und keine hier ausgefuehrte Live-Datenmigration.

iOS unterscheidet blockierte Projektionen anhand Fehlerdetails; Android erhaelt
die eindeutige Servermeldung. Beide Oberflaechen sprechen nun vom Pruefen des
Abgleichs statt blindem Abschliessen/Wiederholen. Es wird kein Gesamterfolg gemeldet,
solange ein externer Ausgang unbekannt ist.

**Pruefung:** 65 ausgewaehlte Node-Tests einschliesslich Security-Untertests bestanden.
Neue Faelle: identischer Parallelaufruf genau ein Dispatch, fremder Fence bleibt
unberuehrt, bestaetigter Abschlussretry ohne zweiten Authwrite, Legacy-in-flight
blockiert Managedwrite und uebergibt eine Revision. Acht echte Firestore-Emulatorfaelle
bestanden, darunter parallele identische Providerdispatches und private Fence-Regeln.
Auth bleibt simuliert, keine echten Konten/Rollen/Abos. Beide Plattformbuilds,
Detekt und statische/Syntax-/Whitespacepruefung erfolgreich. Protokolle auf SSD:
`IDE/CI-2026-10-31/claims-fence-{local,emulator-tests,ios,android,static}.log`.

**Grenzen:** Auth und Firestore sind nicht gemeinsam transaktional. Bei unbekanntem
Ausgang ist sichere Verfuegbarkeit nicht automatisch herstellbar: Ein aktueller
Claims-Snapshot beweist nicht, dass keine alte Provideranfrage mehr nachkommt.
Diagnose-/Freigabeoberflaeche, Nachweis der Quieszenz, Aufbewahrung/Loeschkoordination
privater Fences und weitere privilegierte Schreibpfade bleiben offen. Alte bereits
laufende Serverrevisionen ohne dieses Protokoll werden nicht nachtraeglich gefenced;
vor Deployment separat auslaufen lassen/pruefen. Keine unsichere Reparaturautomatik
oder TTL-Freigabe hinzugefuegt. Ausschliesslich lokal auf Yotta/main, kein Push,
Commit, Deployment oder Installation.

### Lokaler Folgecheckpoint: Legacy-/Abo-Races

Die Aboquelle wurde im folgenden Schritt von alten `users`-Abofeldern auf den kanonischen
`users/{uid}/entitlements/ai`-Eintrag umgestellt. Der passende Plan muss aktiv/trialend sein
und ein bekanntes noch nicht abgelaufenes Periodenende besitzen. Initiale Pruefung und
Profilwrite lesen diese Quelle gemeinsam in der Firestoretransaktion. Fehlt sie, wird
kein bezahlter Plan aus alten Profilfeldern rekonstruiert.

Vor der Abschlussbestaetigung werden Operator-/Ziellebenszyklus, Auftragskennung, Rolle,
Revision und erforderliches Abo erneut innerhalb der Abschluss-Transaktion geprueft.
Ist das Abo inzwischen beendet, wird die Rollenprojektion abgeschlossen, aber das
Profil auf Free mit maximal 30 Text-/4 Bild-/18 Agentanfragen und 3 Tagen Historie
begrenzt (bereits kleinere Werte bleiben kleiner). Ein eigener Fehler mit
`claimsSynced=true, entitlementChanged=true` verlangt Reload, statt Gesamterfolg zu
melden oder den Account dauerhaft im Pendingzustand zu lassen. Das kanonische Abo,
Kaeufe, Zahlungsbetraege und Provider werden dabei nicht veraendert. iOS bildet diesen
Fehler ausdruecklich ab; Android zeigt die Servermeldung.

Legacy-Rollensync prueft dieselbe kanonische Aboquelle in seiner Transaktion, wenn ein
bezahltes Kontingent erhalten werden soll. Bestaetigte Paidkontingente normaler Nutzer
werden nicht mehr pauschal beim Rollensync auf Free zurueckgesetzt. Alte aktive Profilfelder
allein bewahren kein Studio-Kontingent. Alte Subadmin-Rollenvorschlaege/Defaults sind davon
nicht global migriert; das ist keine neue Abo-/Preispolitik oder Freischaltung.

61 gezielte Node-Tests einschliesslich Security-Untertests und sieben echte Firestore-
Emulatorfaelle bestanden. Neue Faelle pruefen veraltete Legacy-Abofelder, kanonisches
Paid bei Admin/normalem Nutzer, abgelaufene Quelle, Aboende waehrend Claimswartezeit und
Operatorloeschung vor Abschluss. Auth bleibt simuliert. iOS-Debugbuild, statische/Syntax-
und Whitespacepruefung erfolgreich; Android wurde mangels Androidaenderungen nicht neu
kompiliert. Protokolle `IDE/CI-2026-10-31/roles-legacy-{race-tests,emulator-tests,ios,static}.log`.
Lokaler Emulator danach beendet. Keine Live-/Rollen-/Abo-/Zahlungsaenderung.

Der folgende Fence-Schritt sichert parallele identische Projektionen inzwischen ab.
Weiter offen bleiben manuelle Diagnose unbekannter Providerantworten sowie weitere read-check-write-Pfade mit bereits
erteilter Autorisierung, Providerereignisreihenfolge und echte SDK-/Mehrgeraeteabnahme.
Eine End-to-End-Atomaritaet ueber Auth und Firestore bleibt ausgeschlossen.

Die Rollenverwaltung beider Apps verwendet jetzt einen einzigen Serverbefehl
`setManagedUserSettings`. Rolle, Staffstatus, Kontingent, KI-Tageslimits, Aufbewahrung und
Katalogrechte werden gemeinsam gespeichert. E-Mail, Registrierung, Zahlung und
Abostatus sind keine vom Editor beschreibbaren Felder dieses Befehls.

Bei einer zwischenzeitlichen Aenderung muss der Editor neu laden. Eine abgeschlossene
identische Wiederholung erzeugt keine weitere Profilrevision. Eine andere Aenderung
bleibt gesperrt, solange der vorherige Rollenabgleich aussteht.

Die Apps lesen `managedSettingsRevision` und `managedRoleSyncStatus`. Bei `pending`
bleibt der Button trotz unveraenderter Werte nutzbar und heisst **Rollenabgleich
pruefen**. Der Hinweis unterscheidet bereits gespeicherte Profilwerte von der noch
unbestaetigten Rollenfreigabe. Nur bei bestaetigtem Auth-Erfolg kann derselbe Profilabschluss
nachgeholt werden. Bei laufendem/unklarem Provideraufruf keine neue Rolle versuchen,
keine Sperre loeschen und keine Produktion, Zahlung oder Aboaktion wiederholen.

Ein bezahlter Plan braucht einen bereits bestaetigten aktiven/trialenden Aboeintrag.
Eine Rollenaenderung erzeugt kein bezahltes Abo. Fuer unbezahlte Teamkonten muss ein
passendes freies/Teamkontingent gewaehlt werden; alte Subadmin-Vorschlaege mit
Creator-Kontingent koennen deshalb eine bewusste Korrektur verlangen.

## Technischer Vertrag

- Der Einstieg prueft Callable-Sicherheit/App Check und Ownerautorisierung. Das injizierbare
  Modul `functions/src/security/managed-user-settings.js` prueft zusaetzlich die feste
  Owneridentitaet und validiert die vollstaendige Feldliste vor Mutationen.
- Auth-Zielkonto wird anhand UID gelesen, nicht automatisch anhand einer alten E-Mail migriert.
  Fester Owner bleibt Owner. Nichtowner koennen keine Ownerrolle/Ownerquote bekommen;
  Katalogrechte werden fuer Nichtadmins entfernt.
- Erste Firestoretransaktion liest Zielprofil und Lebenszyklusbarrieren fuer Operator/Ziel,
  prueft erwartete Revision und Aboquelle, schreibt Rolle und Einstellungen zusammen sowie
  `managedRoleOperation`, `managedSettingsRevision` und `managedRoleSyncStatus=pending`.
- Der deterministische Auftragshash bindet Operator, Ziel und normalisierte Einstellungen,
  nicht die erwartete Revision. Ein identischer Abschluss kann nur mit bestaetigtem Auth-Erfolg
  fortgesetzt werden, nicht bei laufendem/unklarem Provideraufruf. Ein alter anderer Auftrag
  kann eine neuere Revision nicht ueberschreiben.
- Erst nach Profilcommit folgt die Auth-Custom-Claims-Projektion, unter Erhalt fremder Claims.
  Eine zweite Transaktion bestaetigt denselben Auftrag als `synced`. Erst dann antwortet die
  API mit `settingsApplied=true` und `claimsSynced=true`.
- Claims-/Abschlussfehler melden `profileCommitted=true, claimsPending=true` als Fehlerdetails,
  keinen Gesamterfolg. Keine automatische Wiederholung unklarer Mutationen.
- Clients pruefen Ausgangssitzung und Ziel-UID vor Erfolg. Der alte direkte Profil-/Quotenwrite
  nach `setUserRole` ist entfernt; es gibt keinen Fallback auf das zweistufige Clientverfahren.
- Alte Rollen-/Bootstrap-Synchronisierung darf verwaltete Profile nicht zuruecksetzen. Sie
  prueft den Verwaltungsmarker vor Claimsdispatch und nochmals innerhalb der Profiltransaktion.
  Abweichende Rolle oder Pendingstatus wird zurueckgewiesen. Ein bereits vorher gestarteter
  Legacy-Claimsdispatch ist dadurch nicht rueckholbar; diese Grenze wird eigens getestet.
  Die alten serverinternen Pfade fuer noch unverwaltete Profile bleiben bestehen.
- Rules verbieten Clientaenderungen der Betriebsmarker und der verwalteten Rollen-/Limitfelder,
  auch fuer Ownerclients. Nur der Admin-SDK-Handler schreibt diese Felder. Eigene Profil- und
  Einwilligungsupdates bleiben moeglich. Ihre Allowlist verwendet `affectedKeys`, damit auch
  unerlaubte neue/entfernte Felder erfasst werden.
- Firestore behandelt eine ausstehende Rollenprojektion als normale Nutzerrolle, ausser beim
  fest verifizierten Owner. Ein Adminclaim allein gibt im getesteten Pendingfall keine
  Firestore-Adminleserechte. Das ist keine Garantie fuer alle anderen Backendautorisierungen.

## Tatsaechliche lokale Pruefung

- 21 Node-Speichertests bestanden: zehn neue Handlerfaelle plus elf bestehende/erweiterte
  Rollensyncfaelle. Commitabbruch ohne Teilwrite/Claims, Claimsfehler, Wiederholung,
  verlorener Abschluss, konkurrierender Pendingauftrag, veraltete Revision, feste Ownerrolle,
  Feldvalidierung, Lifecycle, Aboquelle und Legacy-Umgehung einschliesslich Aktivierungsrace
  zwischen Claimsdispatch und Profiltransaktion sind abgedeckt.
- Fuenf echte Firestore-Emulatorfaelle bestanden: parallele Revisionen am produktiven Handler,
  simuliertes Authversagen mit echter Profiltransaktion/Recovery, gesperrte direkte
  Rollen-/Markerwrites, Pending-Adminzugriff trotz Adminclaim sowie erlaubtes eigenes Profil/
  Einwilligung. Auth ist injiziertes Speicherdouble, nicht Auth-Emulator oder echtes Konto.
- Emulator ausschliesslich `127.0.0.1:8189`, Projekt `demo-skydown-managed`. Test verweigert
  andere Endpunkte. Kein echter Cloud-/Auth-/Paymentzugriff. Vorhandener Emulator-JAR und
  Java auf SSD verwendet, kein Download oder kostenpflichtiger Dienst aktiviert.
- Fuenf Android-Kontexttests und nativer Swift-Rollen-/Membership-Speicherlauf bestanden.
  Androidkompilation/Detekt und iOS-Debugbuild erfolgreich. Quellverdrahtung, JS-Syntax und
  statischer Gesamtlauf erfolgreich. Bekannte generische SDK-/DVT-Hinweise bleiben.
- Protokolle auf SSD unter `IDE/CI-2026-10-31/managed-user-*`.

Reproduzierbare gezielte Node-Speichertests:

```sh
node --test functions/tests/managed-user-settings.local.test.js functions/tests/roles.sync.test.js
```

Bei bereits laufendem, ausschliesslich lokalem Testemulator:

```sh
FIRESTORE_EMULATOR_HOST=127.0.0.1:8189 GCLOUD_PROJECT=demo-skydown-managed node --test functions/tests/managed-user-settings.emulator.test.js
```

## Verbleibende Grenzen und Rollout

Firestore und Firebase Auth bilden **keine gemeinsame Transaktion**. Der Profilwrite ist
atomar; Claims sind eine nachgelagerte, beobachtbare Projektion. Bereits ausgestellte
Tokens werden dadurch nicht universell sofort ungueltig. Alle privilegierten Callables/
anderen Admin-SDK-Schreibpfade muessen separat auf kanonische Rolle, Pendingstatus und
Konfliktverhalten auditiert werden. Das ist noch keine vollstaendige globale Absicherung.

Der anschliessende lokale Schritt hat den bisherigen Budgethinweis im gezielten
Metadaten-Manipulationsfall durch eindeutig getrennte Self-/Staffzweige behoben. Derselbe
Emulatorlauf mit fuenf positiven/negativen Faellen besteht ohne den 1000-Ausdruecke-Hinweis.
Das ersetzt keine globale Rulesregression oder Budgetgarantie fuer alle Payloadgroessen.

Die gemeinsamen Backendgates verwenden inzwischen `canonical-privileged-access.js`:
Admin/Staff brauchen aktuelle Profildaten, verwaltete Profile eine bestaetigte Projektion.
Ein altes Admin-Token ueberschreibt keine kanonische Herabstufung; fehlende Profile oder
Lesefehler geben keine Claimfallback-Rechte. Der feste Owner braucht verifizierte E-Mail
und behaelt damit den Projektions-Recoverypfad ohne zusaetzlichen Profilread.
KI-Burstprivilegien, Ownerdiagnose/Agent-Ownerflow und Uploadslots nutzen dieselbe Policy.
Unverifizierte Owner-Logins oder blosses Ownerclaim reichen in diesen Pfaden nicht mehr;
Provider-/E-Mail-Verifikation vor einem spaeteren Rollout ist daher erforderlich.

56 ausgewaehlte Node-Tests inklusive Security-Untertests bestehen. Fuenf Emulatorfaelle
und statische/Syntax-/Whitespacepruefung bestehen. Protokolle:
`IDE/CI-2026-10-31/roles-access-{hardening-tests,emulator-tests,static}.log`.
Es gab keine nativen Aenderungen und keine erneute native Kompilation in diesem Folgeschritt.
Nichtowner verursachen je kanonischer Pruefung gegebenenfalls einen zusaetzlichen Profilread;
es gibt absichtlich keinen globalen Rollen-TTL-Cache. Kein garantierter Gesamt-Eurodeckel.
Read-check-write-Zeitfenster, weitere direkte Profilauswertungen, Kontoloesch-Lifecycle und
Tokenwiderruf sowie andere Admin-SDK-Pfade sind dadurch nicht global geprueft.

Die neue Funktion und Rules muessen vor bzw. koordiniert mit dem Clientupdate separat
freigegeben werden. Auf dem unveraenderten Livebackend funktioniert dieser neue Editorpfad
noch nicht; er faellt absichtlich nicht auf den alten Teilwrite zurueck. Vollstaendige
Auth-SDK-/Mehrgeraete-/Store-/Abo-Kauf-/Restoreabnahme bleibt offen. Lokale Testartefakte
ersetzen diese Freigaben nicht und rechtfertigen kein eigenmaechtiges Deployment.
