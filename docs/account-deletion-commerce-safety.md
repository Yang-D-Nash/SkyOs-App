# Konto und Commerce: zusammenhängende Sicherheitsiteration

Stand: 14. Oktober 2026. Nur lokaler Quelltext und lesende Inspektion. Keine Tests, Builds, Validatoren, Cloud-Aufrufe, Migrationen oder Veröffentlichungen ausgeführt. Kein Nachweis einer produktiv wirksamen oder vollständig geprüften Absicherung.

## Untersuchte Wege

Im lokalen Backend wurden `submitMerchOrder`, `startMerchCheckout`, Gratisbestellung, zentrale Bestands-/Finanzpersistierung, `deleteCurrentUserAccount`, dessen Datenbereinigung sowie direkte Auth-Löschstellen betrachtet. Die drei untersuchten Bestellerstellungsvarianten laufen durch `persistOrderWithFinancialSnapshot`. Spätere Zahlungs-/Versandupdates erzeugen hier keine unabhängige neue Bestellung. Der Registrierungs-Lockdown hat einen separaten Auth-Löschpfad, der von dieser Änderung nicht in einen vollständigen Kunden-Löschprozess umgewandelt wird.

Clientseitig wurden beide Auth-Repositories/-Services und die iOS-Sitzungsbereinigung betrachtet. Die bestehende Löschantwort wurde bisher nicht ausdrücklich auf `deleted: true` geprüft. Die vorherige Bestellprüfung war nicht mit neuer Bestellerstellung koordiniert. Das sind die in dieser Iteration bearbeiteten Lücken.

## Umsetzung

### Gemeinsame Transaktionsbarriere

Neues Sicherheitsmodul: `functions/src/security/account-commerce-lifecycle.js`. Serverinterne Collection: `accountCommerceLifecycle/{uid}`. Clients haben explizit weder Lese- noch Schreibzugriff. Es werden keine E-Mail, Adresse oder Request-Inhalte in diesem Statusdokument gespeichert; UID und Bestellreferenz bleiben gleichwohl personenbezogene/pseudonyme Zuordnungen.

Jede zentrale Bestellerstellung liest das Statusdokument vor Transaktionsschreibvorgängen und schreibt es gemeinsam mit Bestellung, Bestandsreservierung und Finanzsnapshot. Das gemeinsame Schreiben ist wesentlich: Ein bloßer vorheriger Status-Read außerhalb der Transaktion würde die Konkurrenz nicht zuverlässig koordinieren.

Kontolöschung liest dieselbe Barriere und prüft innerhalb ihrer Claim-Transaktion Bestellungen nach UID/aktueller E-Mail sowie Finanzbelege nach UID. Bei einem Treffer erfolgt keine neue Bereinigung. Bei leerem Befund setzt sie den Status `deleting`, bevor Profildaten entfernt werden. Bestehende Vorabprüfung im Cleanup bleibt zusätzlich erhalten. Der Codepfad zum automatischen Löschen von Bestellungen bleibt entfernt.

Erwartete Serialisierung, noch praktisch zu prüfen:

- Bestellung committed zuerst: Löschtransaktion muss bei Konflikt neu lesen und findet die Bestellung; Bereinigung wird abgelehnt.
- Lösch-Claim committed zuerst: Bestelltransaktion muss bei Konflikt neu lesen und lehnt die nicht aktive Barriere ab. Kein Inventar-/Finanz-/Bestellcommit; beim Hosted Checkout noch kein Stripe-Aufruf.
- Fehlgeschlagene Bestandsprüfung: keine Barriere/Bestellung wird separat committed.

Diese Aussage gilt für die integrierten zentralen Wege. Andere privilegierte Importer, Konsolenänderungen und noch laufende alte Backendinstanzen beachten die neue Barriere nicht automatisch.

### Zustände und Wiederaufnahme

| Status | Neue Bestellung | Löschfortsetzung |
| --- | --- | --- |
| Kein Dokument / active | Vorbereitet erlaubt; bestehende Checkout-Prüfungen gelten weiter | Nur ohne gefundene Bestell-/Finanzdaten |
| deleting | Gesperrt | Parallele Löschung abgelehnt; nach abgelaufener 5-Minuten-Lease neuer Claim möglich |
| cleanup_failed | Gesperrt | Neuer geprüfter Löschversuch kann Cleanup wieder aufnehmen |
| completed | Gesperrt | Wiederholung bestätigt bereits erfolgte Löschung |
| Unbekannt / beschädigt | Gesperrt | Supportprüfung, keine automatische Freigabe |

Die Lease ist länger als das konfigurierte 120-Sekunden-Callable-Limit und dient nur der Löschwiederaufnahme. Ihr Ablauf entsperrt niemals Bestellungen. Ein beschädigter Leasewert bleibt geschlossen. Aufruf-ID bindet Abschluss/Fehlerstatus an den jeweiligen Claim; alte Aufrufe sollen neuere Zustände nicht überschreiben. Wiederaufnahme benötigt weiterhin gültige Authentifizierung, frische Anmeldung und App Check gemäß bestehender Konfiguration. Nach bereits entfernter Authidentität ist möglicherweise nur privilegierte Supportklärung möglich.

Schlägt Cleanup oder Auth-Löschung fehl, wird `cleanup_failed` angestrebt; misslingt auch dessen Speicherung, bleibt `deleting` bestehen. Der Client erhält einen Hinweis auf mögliche Teilbereinigung, keinen Erfolg und keine bloße Aufforderung zur Neuanmeldung. Bereits fehlende Authidentität wird beim Abschließen als gelöscht behandelt.

Wenn Cleanup und Auth-Löschung erfolgreich waren, aber nur das finale Statusschreiben fehlschlägt, antwortet die Callable weiterhin `deleted: true` und zusätzlich `lifecycleStatus: completion_pending`. Die Sperre bleibt geschlossen und der Server loggt den notwendigen Abgleich. Eine erfundene erfolgreiche Statusfinalisierung oder Rückkehr zu `active` findet nicht statt. Der Statusmarker wird nicht automatisch gelöscht oder mit TTL entfernt, weil sonst ein noch gültiges altes Token wieder auf eine fehlende Barriere treffen könnte. Seine langfristige Aufbewahrung benötigt ein eigenes Konzept.

### Client-Rückmeldungen und Sitzungen

Neue DE/EN-Texte unterscheiden Bestell-/Finanzprüfung, bereits laufende Löschung, Teilbereinigung und unklaren Status. Beide Clients prüfen `deleted: true`, bevor sie die Löschung als bestätigt behandeln. Eine ungültige Antwort bedeutet unbestätigt, nicht sicher fehlgeschlagen; kein automatischer neuer Löschversuch.

Die Services erfassen die zu löschende UID und melden nicht absichtlich ein zwischenzeitlich anderes Firebase-Konto ab. iOS AuthManager löscht seinen Sessioncache nicht bedingungslos, wenn inzwischen eine andere Session aktiv ist. Android prüft nach dem asynchronen Google-Sign-out erneut die Firebase-UID. Das ist eine lokale Kontextprüfung, kein globaler Lock aller Login-/Logoutvorgänge; die gesamte Authwechselmatrix bleibt praktisch zu prüfen.

## Was nicht gelöst ist

### Abo-Prüfsperre vor Bereinigung · 15. Oktober (ungetestet)

Der Lösch-Claim liest nun innerhalb derselben Firestore-Transaktion zusätzlich den Root-User und `users/{uid}/entitlements/ai`. Neues Modul `account-subscription-review.js` prüft gespeicherte Abozustände, Referenzen und Laufzeiten, bevor der Status deleting geschrieben oder Cleanup gestartet wird. Nicht abgeschlossene/unklare Statuswerte, vorhandene Stripe-Checkout-/Abo- oder Store-Transaktionsreferenzen und zukünftige/fehlerhafte Laufzeiten führen zu `account_deletion_requires_subscription_review`. Beide Clients zeigen DE/EN einen eigenen Hinweis: Kontoentfernung kündigt kein Abo, Supportprüfung erforderlich.

Diese Sperre ist konservativ: Selbst eine historische Referenz bei bereits abgelaufenem Abo kann die automatische Löschung blockieren. Es gibt absichtlich keinen vom Client setzbaren „geprüft“-Schalter und keinen neuen automatischen Kündigungs-/Erstattungsaufruf. Ein fachlich freigegebener, auditierter Aufbewahrungs-/Kündigungsprozess muss den Übergang später ersetzen. Keine pauschale dauerhafte Kontolöschverweigerung als Endlösung oder Datenschutzkonformität behaupten.

Die lokalen Records sind kein autoritativer Providerabgleich. Ein externer Checkout, der bereits begonnen hat, aber noch keine Referenz persistiert hat, bleibt eine Konkurrenzlücke. Native Käufe können außerhalb des Servers entstehen. Betroffene Abo-Schreibtransaktionen verwenden bereits die gemeinsame Barriere; die externen Provideraktionen werden davon nicht atomar erfasst. Vor Freigabe deshalb externe In-flight-Vorgänge und beendete/aktive/grace-/pending-/fehlerhafte Zustände gemeinsam prüfen.

Geplante Nachweise: Konto ohne Aboangaben, aktiver/trial/pending Status, canceled mit zukünftiger Laufzeit, historische Referenz, fehlerhafter Status-/Zeittyp, gleichzeitiger nativer Sync/Stripe-WebHook und unveränderter Zustand bei abgelehntem Lösch-Claim. Nicht ausgeführt. Kein Abo gekündigt, keine Daten gelöscht, keine Tests/Builds oder Veröffentlichung.

### Fortschreibung: weitere Schreibwege im Quelltext abgesichert

Neueste Abo-Fortschreibung: Die eigenen Stripe-Abo-Webhooks verwenden jetzt ebenfalls eine transaktionale Lifecycle-/Existenzprüfung vor Profilupdates. Unbekannte/gesperrte/Konfliktkonten führen nach verifizierter Zustellung zu einem deduplizierten Prüfbeleg statt stiller Ignorierung oder Root-Profil-Wiederanlage. Details, fehlender operativer Reviewprozess und geplante Nachweise stehen in `subscription-event-review.md`. Die nachfolgenden älteren Hinweise zu unbehandelten Stripe-Schreibwegen beschreiben den vorherigen Zwischenstand; die übrigen Grenzen wie externe Aboverträge und laufende Jobs bleiben bestehen. Keine Tests oder Veröffentlichung.

Native Abo-/Berechtigungsfortschreibung: Android-/iOS-Abo-Sync und der Start eines neuen KI-Abo-Checkouts prüfen den Lifecycle vor ihren Aktionen. Profilupdates dieser drei Wege verwenden jetzt einen gemeinsamen Helper: Transaktion liest Lifecycle und vorhandenen User, schreibt die Barriere und aktualisiert den User ausdrücklich, ohne ihn bei Fehlen neu anzulegen. Die bisherigen Store-Verifikation-/Acknowledge-/externen Checkout-Schritte bleiben technisch außerhalb der Firestore-Transaktion. Wird erst danach gesperrt, kann eine externe Aktion schon erfolgt sein; keine automatische Rückabwicklung behaupten.

`saveCanonicalAiEntitlement` prüft Lifecycle und existierenden Root-User innerhalb seiner Transaktion, bevor Berechtigung und Eventjournal geschrieben werden. Vorzustand wird dort aus dem aktuellen kanonischen Dokument gelesen, nicht aus einer früheren unabhängigen Abfrage. Deduplizierungsflag wird für jeden Transaktionsversuch neu gesetzt. Damit sollen keine neuen Entitlement-Unterdokumente unter einem bereits entfernten Root-User aus diesen Aufrufen entstehen. Das betrifft auch den vorhandenen Owner-RevenueCat-Eingang, der denselben Helper nutzt: bei gesperrtem/fehlendem Konto wird abgelehnt, nicht still bestätigt; eine externe Wiedervorlage dafür ist noch nicht implementiert.

Weiter offen: Die Stripe-Abo-Webhooks haben eigene Profilupdates und können aktuell unbekannte Nutzer als ignoriert quittieren. Sie sind nicht durch die neuen nativen Sync-Helpers als erledigt zu betrachten. Vor Änderung ist ein persistenter, deduplizierter Review-/Wiederaufnahmeweg für verifizierte Events notwendig, damit weder Zahlungshistorie verschwindet noch Konten unerlaubt neu entstehen. Die fachliche Behandlung aktiver Abos bei Kontolöschung ist ebenfalls noch nicht entschieden; die neue Kontolöschsperre für Bestellungen ist keine Abo-Kündigung. Keine Tests/Builds oder externe Anbieteraufrufe in dieser Etappe.

Zusätzliche geplante Fälle: Löschbeginn zwischen Storeprüfung und Profilupdate, vor kanonischem Beleg, während externem Checkout, fehlender User, mehrfacher Berechtigungsabgleich und Transaktionsretry. Profilupdate und kanonischer Beleg sind weiterhin zwei Transaktionen, nicht eine atomare Gesamtänderung; Fehler-/Wiederaufnahmeanzeige muss dies berücksichtigen. Nicht ausgeführt.

Upload-Abschluss geprüft: Im untersuchten Backend ist kein eigener Storage-Finalize-Trigger für diese Profil-/Galeriewege vorhanden. Beide Clients schreiben die Metadaten selbst. Avatar-Update am Root-User und am öffentlichen Profil erfolgt nun gemeinsam in einem Firestore-Batch. Der Root-User wird ausdrücklich aktualisiert statt per Merge bei Bedarf neu angelegt; fehlt er inzwischen, soll der gesamte Batch scheitern. Konto-Kontext wird vor dem Commit auf beiden Plattformen erneut geprüft. Galerieabschluss prüft nach Ermittlung der Download-URL ebenfalls den Konto-Kontext; seine eigentliche Schreibberechtigung hängt weiter von den bereits ergänzten Rules ab.

Keine Atomarität zwischen Storage-Upload und Firestore-Metadaten: Eine zuvor hochgeladene Datei kann bei fehlgeschlagenem Abschluss verwaist bleiben. Es wurde kein blindes Dateilöschen im Fehlerpfad ergänzt, weil besonders der feste Avatarpfad eine inzwischen neuere Datei enthalten könnte. Kontoprüfung ist außerdem kein globaler Login-Lock. Download-Token, laufende Uploads, paralleler Avatarersatz und kontrollierte Orphan-Bereinigung bleiben separate Arbeiten. Vor Freigabe: fehlendes Userdokument, Löschsperre während Upload, Kontowechsel, Batchfehler und parallele Avatarwechsel prüfen. Nicht ausgeführt.

Zusätzlicher Reparaturpfad erfasst: `ensureAuthUserBootstrapDocument` (Auth-Create-Trigger und Fallback von `assertAiAccess`) liest das Nutzerdokument und die Lifecyclebarriere nun in einer Transaktion und schreibt berechnete Ergänzungen zusammen mit der Barriere. Alle Ergänzungen werden auf Grundlage des in der Transaktion gelesenen aktuellen Dokuments berechnet; ein Transaktionsretry verwendet nicht bloß einen vorher erzeugten Patch. Auch ein Aufruf ohne nötige Ergänzungen prüft den Lifecycle, schreibt aber keinen unnötigen Marker. `assertAiAccess` prüft zusätzlich vor seiner Reparatur-/Zugriffslogik. Das sichert einen zuvor verbliebenen Wiederanlageweg im Quelltext ab; laufende Autorisierungen/Provideraufrufe sind dadurch nicht nachträglich gestoppt.

Die aktuelle Selbst-Claimsynchronisation läuft über das bereits angepasste `setUserRoleClaims`; es wurde kein paralleler zweiter Claims-Schreibweg dafür ergänzt. Die Auth-Claim-/Firestore-Grenze aus der vorherigen Iteration bleibt bestehen. Neue Nachweise: fehlendes Userdokument bei deleting/completed, Bootstrap gleichzeitig mit Löschung, kein Ergänzungsbedarf, Transaktionsretry und Auth-Create-Ausführung nach Lifecyclewechsel. Nicht ausgeführt. Übersicht weiterer offener Risiken in `modernization-risk-register.md`.

Weitere lokale Fortsetzung: Owner-Schreibausnahmen für Texte, KI-Sessions/-Entries, Reminder, Aufgaben, Notizen, Push-Tokens, Memoryprofile, Ziele, Gewohnheiten und Moodlogs verwenden nun einen eigenen Helfer, der Lifecycle des handelnden Owners und Zielkontos prüft. Gleiches gilt für Owner-Updates am Root-User und öffentlichen Profil. Bestehende Lesewege bleiben unverändert; privilegiertes Löschen einzelner öffentlicher Profil-/Galeriedokumente ist damit nicht pauschal zu einer neuen Kontolösch-API geworden.

Die Rollensynchronisation prüft vor Auth-Claim-Änderung den Zielstatus und gegebenenfalls den alten Status eines zusammengeführten Kontos. Anschließend liegen Root-User-Update, Migrationsmarkierung und beide Lifecycle-Barrieren in einer Firestore-Transaktion. Die Quoten-/Berechtigungsableitung verwendet dabei das in der Transaktion gelesene kanonische Nutzerdokument. Ein durch Löschung gesperrtes Konto soll dadurch nicht aus einem verspäteten Firestore-Rollensync neu entstehen.

Auth-Claims werden weiterhin außerhalb dieser Transaktion gesetzt. Beginnt die Löschung nach der Vorabprüfung, kann die Claim-Änderung bereits erfolgt sein, während die folgende Firestore-Transaktion abgelehnt wird. Keine automatische Gegenänderung von Claims, weil diese eine neuere berechtigte Änderung überschreiben könnte. Ebenso bleibt das außerhalb der Transaktion ermittelte Legacy-Migrationsmaterial kein allgemein versionierter Snapshot. Vor Freigabe sind Claim-/Firestore-Teilfehler und Konflikte für Ziel- und Quell-UID zu prüfen. Keine Tests oder Builds ausgeführt.

Die nachstehenden Grenzen sind weiterhin maßgeblich, aber einzelne Einstiegspunkte sind inzwischen ergänzt:

- Firestore `regularUserWriteAllowed` und `registrationWriteAllowed` prüfen nun den Lifecycle des handelnden Kontos. Damit greifen die Sperren bei regulären eigenen Profil-, Galerie-, Aufgaben-/Notiz-/Reminder- und KI-History-Schreibwegen, die diese Helfer verwenden. Das Root-Userdokument darf kein Client mehr direkt löschen; dafür ist der serverseitige Kontolöschprozess vorgesehen. Aktualisierung des Root-Users und des öffentlichen Profils prüft zusätzlich den Lifecycle des Zielkontos. Leserechte wurden hier nicht allgemein entzogen.
- Storage `uploadsAllowed` prüft den Lifecycle des handelnden Kontos zusätzlich. Das betrifft die bestehenden eigenen Profil-/Galerie-/Asset-Uploads; auch ein vor der Sperre erteilter Slot soll dadurch keine neue Create-/Update-Freigabe mehr erhalten. Keine Garantie, dass bereits serverseitig akzeptierte/laufende Uploads zurückgerollt werden. Neue Firestore-Zugriffe aus Storage Rules müssen in Zielumgebung, Zugriffslimits und Abrechnung geprüft werden.
- Upload-Slot-Vergabe prüft früh den Status und liest/schreibt bei der finalen Reservierung dieselbe Lifecyclebarriere transaktional. Slot und 24-Stunden-Verbrauchszähler werden gemeinsam gespeichert; der Zähler wird in der Transaktion erneut gelesen und validiert. Ein bereits vorab erreichtes Limit behält die alte Ablehnungsantwort; ein erst im Transaktionskonflikt erreichtes Limit liefert `resource-exhausted`. Clientdarstellung dieses Falls noch praktisch prüfen. Die separate Galerie-Anzahl ist damit noch nicht zu einer atomaren Galerie-Platzreservierung geworden.
- Registrierungs-Bootstrap prüft den Status früh und erzeugt Root-User und öffentliches Profil gemeinsam mit der Barriere in einer Transaktion. Bereits vorhandene Nutzer werden nicht überschrieben. Vor nachgelagerter Rollensynchronisation wird erneut geprüft. Diese spätere Auth-/Rollenphase ist nicht Teil derselben Firestore-Transaktion; ein erneuter Lifecycle-Read ist kein atomarer Schutz ihrer gesamten Laufzeit.
- Serverseitige `generateAiText`, `generateAiVisual` und `skydownAgent` prüfen vor Beginn den Lifecycle. Das ist eine Einstiegssperre, kein Abbruch bereits laufender KI-/Agent-Verarbeitung. Der aktive direkte Firebase-AI-Textchat umgeht diese Serverentrypoints weiterhin. Sein Kosten-/Kontolöschverhalten bleibt offen.

Keine globale Sperre aller privilegierten Wege: Owner-Ausnahmen in weiteren Subcollections, Rollensynchronisation/Claims, andere Trigger, eingehende Abowebhooks und laufende Jobs müssen separat einbezogen werden. Auch ein bereits begonnener zulässiger Schreibvorgang ist nicht durch einen späteren Vorab-Read rückgängig gemacht. Deshalb ist die generelle Grenze „keine atomare Gesamtlöschung“ unverändert gültig. Keine Tests/Builds oder Veröffentlichung durchgeführt.

Zusätzliche geplante Nachweise: normale Registrierung und Rollenbootstrap, gleichzeitiger Bootstrap/Uploadslot gegen Lösch-Claim, zuvor erteilter Uploadslot nach Sperre, direkte SDK-Userlöschung, reguläre Schreibwege bei jedem Markerstatus, Owner-Ausnahmen, Rules-Zugriffslimits und direkte versus servergestützte KI. Auch diese Liste wurde nicht ausgeführt.

- Keine fertige Aufbewahrungs-/Anonymisierungsentscheidung. Auch abgeschlossene Bestellungen/zugeordnete Finanzbelege stoppen derzeit die automatische Löschung.
- Keine allgemeine atomare Löschung über Firestore, Storage und Auth. Ein abgebrochener Cleanup kann teilweise Daten entfernt haben; Wiederaufnahme und Supportprozess sind entscheidend.
- Keine globale Schreibsperre für jede andere Funktion während Cleanup. Profil-/Upload-/KI-/Abo- und sonstige Server-/Clientschreibpfade sind separat auf erneute Datenanlage zu untersuchen. Die neue Barriere koordiniert die integrierten Merch-Bestellungen.
- Kein Schutz für alte/privilegierte Writer ohne Barrierenintegration, direkte IAM-/Konsolenlöschungen oder vollständig verwaiste Altdaten ohne passende UID/aktuelle E-Mail.
- Neue Projektanfragen, andere lokale Caches und Gastentwürfe werden nicht durch diesen Backend-Cleanup automatisch mitbereinigt. Dafür fehlen noch explizite Datenkategorien und lokale Löschintegration.
- Keine neue sichere Stripe-/PODpartner-Wiederaufnahme und kein abgeschlossener KI-Budgetpfad. Diese Risiken bestehen unabhängig fort.
- Keine Betriebsüberwachung, Support-UI oder automatisch laufende Reparatur für Lifecyclemarker. Nicht manuell auf `active` setzen, solange Cleanup/Bestell-/Zahlungszustände unklar sind.

## Geplante Nachweise vor Freigabe

Erst nach erneuter Testerlaubnis ausführen; diese Liste ist kein Testbericht:

1. Bestehende normale, Gratis- und Hosted-Checkouts unverändert erfolgreich; Kosten/Bestand/Finanzbeleg atomar konsistent.
2. Beide Commit-Reihenfolgen von Kontolöschung gegen Checkout mit echten Emulator-Transaktionen erzwingen; Verlierer verursacht keine Teilbestellung und keinen Stripe-Aufruf.
3. Bestehende UID-/Legacy-E-Mail-Bestellung sowie verwaister UID-Finanzbeleg stoppen vor Cleanup.
4. Fehlende/unbekannte Marker, ungültige Lease, frische/abgelaufene Lease und konkurrierende Lösch-Claims prüfen.
5. Fehler vor erstem Löschen, nach Profilbereinigung, bei Storage, Auth-Löschung und finalem Markercommit injizieren. Keine stille Entsperrung, kein falscher Gesamt-Rollback.
6. Wiederholung nach `completed` und bereits fehlender Authidentität prüfen. Antwortkompatibilität für alte Clients dokumentieren.
7. Rules: kein Client kann Marker lesen/ändern/löschen; Owner-Finanzlesen bleibt möglich, Finanzschreiben bleibt verboten.
8. DE/EN-Fehlertexte, unbestätigte Antwort, Timeouts, Logout/Login während ausstehender Löschung und Sessioncache beider Plattformen prüfen.
9. Neue Transaktionsabhängigkeiten in vorhandenen Test-Fakes/Fixtures berücksichtigen; frühere grüne Tests belegen dieses Modul nicht.

## Rolloutgrenze

Vor Deploy: Rules und Backend gemeinsam planen, laufende alte Funktionsinstanzen/Requests berücksichtigen und neue Sperrwirkung auf Checkout prüfen. Alte Apps nutzen dieselben Endpunkte, erhalten die Sperre aber möglicherweise mit älteren generischen Fehlermeldungen. Keine Datenmigration oder initiale Marker-Massenerstellung erforderlich; fehlende Marker werden erst im jeweiligen Ablauf angelegt. Cloud-IAM, Backup/Restore, Supportentscheidung und Prüfergebnisse bleiben separate Freigaben. Diese Iteration hat keinerlei produktive Daten gelöscht oder Zahlungs-/Versandaktionen ausgeführt.
