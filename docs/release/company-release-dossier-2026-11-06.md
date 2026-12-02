# Unternehmens-Releaseakte - 06.11.2026

Ziel: ein betreibbares, verständliches und nachvollziehbar freigegebenes Skydown-Update.
Diese Akte enthält den tatsächlichen lokalen Stand und offene Entscheidungen. Sie ist weder
Storefreigabe noch Rechts-, Steuer- oder Sicherheitszertifizierung. Aktueller Gesamtentscheid:
**NO-GO für Veröffentlichung**. Dokumentation wird nicht mit Produktfreigabe verwechselt.

Aktueller lokaler Nachfolger **22.11.2026**:
[34 Zahlungsflows im isolierten Emulatorlab bestanden](local-payment-flows-2026-11-22.md).
Checkout-Recovery, gemeinsame Kaufsperren, atomarer Anbieterabgleich und simulierte
Google-RTDN-/ACK-Fälle geprüft; Netzprofile und 10060-Originalpakete unverändert.
Die 37 echten Anbieterfälle bleiben `not_run`; keine neue Cloud-/Storeabnahme.

Aktueller lokaler Nachfolger **09.11.2026**:
[Zahlungs-/Releaseprüfung erneuert](local-payment-recheck-2026-11-09.md).
342 gezielte Node-Zahlungsfälle und 86 lokale Sandboxclient-Fälle bestanden; vier Quellguards,
139 Backend-Syntaxmodule und unveränderte 10060-Pakete geprüft. Der Nachfolger unter
[Node 22.23.4](local-payment-node22-2026-11-09.md) bestätigt alle 342 Zahlungsfälle auch
unter der deklarierten Hauptversion. Keine neue Emulator-/Anbieter-/Cloud-/
Storeprüfung, 37 echte Anbieterfälle weiterhin nicht ausgeführt. Ältere Zahlen unten bleiben
historische Nachweise und werden nicht zu einer aktuellen Gesamtfreigabe zusammengezählt.

## 1. Umfang und Verantwortung

| Perspektive | Arbeitsmittel | Verantwortlichkeit |
| --- | --- | --- |
| Nutzer | Deutsche/englische App- und KI-Bücher, Apphilfe | Verständliche Schritte, sichere Bestätigung, Support und reale Verfügbarkeit |
| Entwicklung | Technikbuch, Architektur, Modulgrenzen, Prüflogs | Korrekte Zustands-/Datenverträge, Reproduzierbarkeit und technische Nachweise |
| Owner / Unternehmen | Betriebs- und Kostenbuch, diese Akte | Angebot, Kostenfreigabe, Rechts-/Steuerprüfung, Support, Veröffentlichung |

Einzelunternehmen, Kontakte und gesetzliche Anbieterangaben in den zuständigen geprüften
Rechtstexten pflegen. Fehlende Registrierungs-/Steuerangaben nicht erfinden oder diese Akte
als Ersatz dafür verwenden. Keine zusätzliche personenbezogene Datenkopie in öffentliche Handbücher.

## 2. Belegte Vorbereitungen

- [x] 72 ursprüngliche Detektfunde und neun Android-Lintwarnungen lokal bereinigt.
- [x] Zwei weitere unnötige Safe-Call-Hinweise entfernt; kombinierter Androidlauf grün.
- [x] Frühere begrenzte Nachweise: 475 JVM-Tests / 92 Suiten, 87 Nodefälle und 20 Emulatorfälle.
  Die damalige pauschale statische Gesamtaussage wurde im Nachfolger korrigiert; aktuelle Zahlen folgen unten.
- [x] Drei fehlende Commerce-Endpunkte lokal samt Abhängigkeiten und Wiederholbarkeit vorbereitet.
- [x] Server-/Zahlungsnachfolger: atomarer Apple-/Stripe-Aboabgleich, transaktionaler Merch-Webhook und gezielte Tests. Aktueller Nachweis: 162 Nodefälle, 34 Emulatorfälle, 100 Quellguards, Syntax von 132 Modulen. [Änderungen, Korrektur früherer Guardaussagen und Grenzen](payment-compatibility-2026-11-06.md).
- [x] Sieben neue PDF-Ausgaben aus gepflegten Quellen erstellt; Layout-/Textprüfung protokolliert. Die frühere pauschale 99-Guard-Aussage ist im Zahlungsnachfolger korrigiert; kein rückwirkend grünes Altlog.
- [x] Originale 1.0.8/10060 per SHA256 unverändert geprüft; kein neues Kandidatenpaket erzeugt.
- [x] Kompatiblen Rollout konkret vorbereitet: zehn Ziele / vier Gruppen, Offline-Vertragsprüfung und Quellenfingerprint, sichere Pause/Rücknahme sowie 37 noch nicht ausgeführte Anbieterfälle. [Rolloutplan](compatible-server-rollout-runbook-2026-11-06.md), [Anbieter-Abnahme](payment-provider-acceptance-2026-11-06.md), [konkreter Vorbereitungsnachweis](payment-rollout-preparation-2026-11-06.md). Keine neue Cloudinventur oder Bereitstellung.
- [x] Stripe-Periodenadapter lokal korrigiert: 77 gezielte Stripefälle, enthalten in 232 lokalen Zahlungsfällen, 100 Quellguards und Syntax von 133 Modulen erfolgreich. [Kompatibilitätsvertrag, Node-Runtimegrenze und Nachweise](stripe-period-adapter-2026-11-06.md). Echte Anbieterabnahme weiterhin offen.
- [x] Aktuellen Apple-Statusvertrag lokal samt Callablespeicherpfad abgesichert: 81 Applefälle, enthalten in 301 lokalen Zahlungsfällen, 101 Quellguards und Syntax von 137 Modulen erfolgreich. [Status-/Grace-/Widerrufsvertrag und offene Quellbindung](apple-current-status-2026-11-06.md). Keine neuen echten Anbieter- oder Emulatorfälle.
- [x] Nachfolger 07.11.: authentifizierten Apple-Reader lokal gebunden, neuer funktionsgebundener Secretvertrag und ES256-Signierung vorbereitet. 53 Authfälle innerhalb von 122 Apple-/342 Zahlungsfällen, 101 Guards und Syntax von 139 Modulen grün. [Nachweise und noch fehlende echte Freigaben](apple-status-auth-source-2026-11-07.md). Keine echten Schlüssel oder Cloudressourcen angefasst.
- [x] Frische Read-only-Vorabprüfung 07.11.: Apple-Account-Holder-Label/Zielapp bestätigt, IAP `Active (0)`, benötigtes Serversecret HTTP 404/ohne Livebindung. Runtime Node 22, maximal 20 Instanzen und breite direkte Editorrolle ermittelt; keine Änderungen. [Rechte-/Credentialbefund und echte Abnahmevorbereitung](apple-provider-preflight-2026-11-07.md).
- [x] Anschließend gesondert genehmigt: genau einen IAP-Key erstellt, private Sicherung außerhalb des Projekts und `APPLE_STATUS_CREDENTIALS` Version 1 sicher gespeichert/rückgelesen. Anwendung `enabled: false`, kein Runtime-/IAM-/Deployeingriff. [Einrichtung und offene Freigaben](apple-iap-secret-provisioning-2026-11-07.md). Original-10060-Artefakte unverändert.

Primärnachweise: [Hygiene](local-hygiene-lint-2026-11-06.md),
[Endpointvorbereitung](commerce-endpoint-preparation-2026-11-06.md),
[Handbuchprüfung](../handbooks/verification-2026-11-06.md).
Ein historischer iOS-Build ist keine neue Abnahme des seitdem geänderten Gesamtstands.

## 3. Freigabegates mit Zuständigkeit

Neuester [Runtime-/Aktivierungsnachfolger](apple-runtime-access-2026-11-07.md): Funktions-/Runidentität
abgeglichen, keine Payloadfreigabe in den geprüften Policies/acht Rollen; 75/76 regionale Functions
teilen das Konto. Dedizierte Apple-Runtime empfohlen, nicht angelegt. IAM-Troubleshooter deaktiviert,
kein effektiver Runtime-/Providerzugriff bewiesen. Keine Rechte, Secretversion oder Revision geändert.

Danach gesondert genehmigt [eigene Apple-Identität eingerichtet](apple-dedicated-runtime-2026-11-07.md):
Vier-Rechte-Rolle bedingt auf Standarddatenbank, einzelner Secretgrant, keine weiteren Schlüssel,
alte Bindings erhalten. Noch keine Funktionszuweisung, Aktivierung oder echte Rechte-/Anbieterabnahme.
Der Quellenrolloutplan bleibt unverändert und gesperrt; IAM-Konfiguration ist kein Release-GO.

Neuester [Ankersuchnachweis](apple-owner-anchor-check-2026-11-07.md): ausschließlich eigenes
verifiziertes Ownerkonto/Canonical und begrenzte eigene Applehistorie geprüft, ohne passenden
Appleanker. Der einmalige Anbietercheck war damit bedingt genehmigt, konnte aber nicht gestartet
werden. Keine Secretreads oder Providerrequests, keine echte Anbieterabnahme; 37 Fälle unverändert offen.

Nachfolgend [Sandbox-Testkauf nur vorbereitet](apple-sandbox-purchase-preparation-2026-11-07.md):
Build 10060 und genehmigte Monatsprodukte lesend in Apple bestätigt, Gate-Endpunkt weiterhin 404.
Separater StoreKit-Belegclient ohne Firebase erforderlich, noch nicht umgesetzt. Bestehendes
Reviewbootstrap wegen Klartextpasswort/globalen Runtimewrites nicht verwenden; gezielte Rotation
und Bereinigung offen. Keine Konto-/Produkt-/Kauf-/Deploymentänderung oder Ausführungsfreigabe.

Neuester [isolierter Testclientnachfolger](apple-sandbox-client-2026-11-07.md): eigenes Target ohne
Firebase/Pakete, sechs Module, Einmaljournal und geschützter Belegpfad. Drei geschlossene arm64-
Builds grün, Artefaktmetadaten/Linkage geprüft, keine Laufzeit-/Funktions-/Geräte-/Kaufabnahme.
Kein Appstart/Install/Cloudwrite; 10060 unverändert, kein Release-GO aus dem lokalen Testclient.

Neuester [lokaler Zustands-/Speichernachweis](apple-sandbox-client-local-tests-2026-11-07.md):
86 synthetische Fälle bestanden, elf getrennte Policy-/Port-/Geräteadaptermodule und drei erneute
gesperrte Builds grün. Darunter tatsächliche temporäre SSD-Dateitests, aber keine Geräte-Keychain,
iOS Data Protection, echte Crash-/StoreKit-/Kaufabnahme. Kein Kauf oder Cloudzugriff; 10060 unverändert.

Danach [eigenen Sandboxkäufer angelegt, Signierung inaktiv vorbereitet](apple-sandbox-account-signing-2026-11-07.md):
ein eigenes DEU-Konto/Passwort im lokalen Schlüsselbund, sichere Konto-Rücklese bestätigt.
Bestehendes Developmentprofil/Zertifikat/Nash-Gerät passen zusammen; externe minimale Einstellungen
geprüft, kein Client signiert/installiert oder gekauft. Vertragshinweis durch Owner prüfen; Anbieterabnahme offen.

Aktuell [separaten gesperrten Client development-signiert und geprüft](apple-sandbox-client-signed-sealed-2026-11-07.md):
ein sauberer arm64-Debugbuild, strenge Signaturprüfung/Signerpinning, Profil-/Entitlementabgleich
und konstantes false-Kaufgate im tatsächlichen Binary. Kein Kauf, Installieren oder Appstart;
lokales Signiergate abgeschlossen, Geräte-/Provider-/Gesamtreleasefreigabe weiterhin offen.

Aktueller [Nash-Vorabcheck und Datenerhaltplan](apple-sandbox-device-preparation-2026-11-07.md):
installierte App 1.0.6 (10058), Container nicht zugänglich. Backupauflistung macOS-seitig gesperrt,
deshalb keine bestätigte aktuelle verschlüsselte Sicherung oder genaue Rückkehr zur alten App.
Nur lesender Check/Plan/Vorlage fertig; keine Installation/Backuperstellung oder Geräteabnahme.

Danach [Rückweg/Ablage konkret geklärt](apple-sandbox-backup-resolution-2026-11-07.md): normale
App 1.0.6 / 10058 weiterhin veröffentlicht, Finder zeigt nach Owner-USB-Verbindung 0 lokale Backups
und Verschlüsselung aus. Separat nur leere verschlüsselte Yotta-Ablage erstellt/geprüft/geschlossen,
noch keine Systemspeicherpfad- oder Backup-Einstellungsänderung. Datensicherung weiterhin offen.

| Gate | Aktueller Befund / benötigter Beleg | Zuständig |
| --- | --- | --- |
| Quellencheckpoint | Umfangreiches lokales WIP; kein neuer Commit/Push beauftragt. Geprüften vollständigen Quellenumfang und Commit bestimmen. | Entwicklung + Owner |
| Serverkompatibilität | Zehn-Ziele-Plan v2 lokal geprüft. Apple-Sync-Metadaten nach Secretanlage unverändert: Node 22, neue Secretbindung fehlt, Maximalinstanzen live 20/lokal geplant 3. IAP-Key und Secretversion 1 vorhanden, Anwendung deaktiviert. Runtimeidentität/Projektrollen bekannt, effektive Rechte und neuer Code noch nicht abgenommen. Drei Callables in früherer Gesamtinventur fehlend, jetzt nicht erneut vollständig inventarisiert. | Entwicklung; Livefreigabe Owner |
| Produktangebot | Android-/Jahreskennungen unvollständig im letzten Readback. Nur tatsächlich konfigurierte geprüfte Angebote veröffentlichen. | Owner + Entwicklung |
| Zahlungsabnahme | Am 09.11. 342 gezielte lokale Zahlungsfälle unter Node 24 und anschließend Node 22 bestanden; zusätzlich 86 lokale Sandboxclient-Vertragsfälle aus dem ersten Prüfblock. Kein gesamtes Backend-/Clienttestgate. Frühere 34 Emulatorfälle nicht erneut ausgeführt. 37 echte Anbieterfälle vorbereitet, 0 ausgeführt. Key-/Secretstand nur aus den früheren Nachweisen, keine neue Liveprüfung. Runtimezugriff, echten Readcheck und isolierte vollständige Anbieterabnahme gesondert freigeben. | Entwicklung + Owner |
| Recht / Rechnung | Aktuelle Anbieter-, Datenschutz-, Verkaufs-/Abo-/Widerrufsangaben und Rechnungsprozess fachlich prüfen. Ungeklärte Angaben sind kein erledigter Punkt. | Owner + Fachberatung |
| Kosten / Betrieb | Echte Kostenquelle/Alter, genehmigte Grenzen, Support, Moderation und Incidentprozess bestätigen; kein garantierter Gesamtdeckel belegt. | Owner |
| Native Kandidaten | Neuen Stand kompilieren/signieren; bewusst neue Identität festlegen. Abnahmeentscheidung des Owners für genau diesen Kandidaten protokollieren. Keine Installation in diesem Auftrag. | Entwicklung + Owner |
| Storezustand | Apple-/Google-Konsole frisch prüfen; aktuelle Review-/Veröffentlichungslage ist in dieser Dokumentationsarbeit nicht gelesen. | Owner / Releaseverantwortung |
| Nutzerhandbücher | Verfügbare Funktionen, UI-Bezeichnungen und Bedingungen mit freigegebenem Kandidaten abgleichen; öffentliche PDF-Weitergabe ausdrücklich freigeben. | Produkt + Owner |

Der separate SDK-XML-v3/v4-Toolinghinweis ist bekannt. Er ist nicht mit einem behobenen Kotlinfehler
gleichzusetzen; Releasefähigkeit daraus weder ableiten noch pauschal verneinen.

## 4. Ausgeschaltete oder nicht zugesagte Umfänge

- Neue Nettoimport-/Poolfinanzierung und Owner-Nettofreigabe: lokal vorbereitet, nicht live geöffnet.
- Google RTDN bei geschlossener App: gesonderte Topic-/IAM-/API-/Betriebsfreigabe erforderlich.
- Vollständiger Billingexport/aktuelles Kostenbriefing: keine neu aktivierte echte Quelle.
- Gruppenchats, Ende-zu-Ende-Verschlüsselung und vollständiger WhatsApp-Funktionsumfang: nicht zugesagt.
- Automatische PODpartner-Produktion, automatischer Carrierabgleich und allgemeine 3D-Merchmodelle: nicht vorhandenes Produktversprechen.

Solche Umfänge entweder geschlossen lassen und klar kommunizieren oder separat fertigstellen
und abnehmen. Keine Freigabe durch ansprechende Oberfläche oder Handbuchtext vortäuschen.

## 5. Nächste Arbeitspakete in Reihenfolge

1. Dokumentationsprüfung abschließen und den tatsächlich beabsichtigten Releaseumfang bestätigen.
2. Vollständigen Quellenstand lokal sichern und seine Änderungen reviewen; Gitpush bleibt gesondert.
3. Cloud- und Rechts-/Angebotslücken einschließlich Stripe-Periodenvertrag und Apple-Statuspolitik klären. Für die Anbieter-Abnahme zunächst isoliertes Ziel und Versand-/KI-Sperren ausdrücklich freigeben; nichts aus der Vorbereitung automatisch anlegen.
4. Genehmigte Sandbox-/Provider-/Kandidatengates nach der neuen Abnahmevorlage durchführen; danach Produktionsänderungen separat entscheiden und gegebenenfalls vierstufig gezielt bereitstellen. Befunde, Altclientverträglichkeit und Restrisiken protokollieren.
5. Neue signierte Kandidaten mit passender Versionsidentität und Hashes erzeugen.
6. Stores getrennt vorbereiten, Review und öffentliche Veröffentlichung separat entscheiden.

Ein blockiertes Gate nicht als erfüllt markieren, nur weil es außerhalb des lokalen Auftrags liegt.
Keine kostenpflichtigen Actions, Installation, Cloudmutation oder Veröffentlichung aus dieser Akte ausführen.

## 6. Definition einer belastbaren Freigabe

Für jeden freigegebenen Kandidaten festhalten: Quellencommit, Server-/Rulesrevisionen, Version und
Build, Artefakthashes, Datum/Person der Abnahme, tatsächliche Prüfungen, bewusst ausgeschlossene
Funktionen, Rechts-/Kosten-/Supportverantwortung und Rücknahmeplan. Unbekannte Werte offen lassen,
statt ein voreiliges „100 % fertig“ zu erzeugen. Die App darf erst als freigegeben bezeichnet werden,
wenn genau diese relevanten Gates geschlossen oder der Umfang ausdrücklich passend reduziert wurde.
