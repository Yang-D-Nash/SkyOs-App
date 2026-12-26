# SKYDOWN · Projektstand

## Schnellzugriff

- **Für Nutzer:** [Anleitung auf Deutsch](handbooks/de/nutzung.md), [English guide](handbooks/en/user.md) und [Leistungen und Preise](skydown-leistungen-und-preise.md).
- **Für Entwickler:** [Entwicklerhandbuch](handbooks/de/entwicklung.md), [Architektur](architecture.md) und [Beitragsleitfaden](../CONTRIBUTING.md).
- **Für Product Owner:** [Entscheidungen und Freigabe](product-owner.md), [Owner-Runbook](owner-admin.md) und [Angebotsbetrieb](skydown-angebotsbetrieb.md).
- [Sprachstatus und Abnahme in zehn Sprachen](localization-roadmap.md)
- [Release-Checkliste](release-checklist.md) und [private Sicherheitsmeldungen](../SECURITY.md)

GitHub `main` ist die Source of Truth für App, Website-Quellcode, Backend und Dokumentation.
Der lokale Arbeitsbaum auf Yotta dient der Entwicklung. Nicht eingecheckte Entwürfe,
Build-Ausgaben, private Ablagen und ältere Release-Kopien sind keine zweite Quellbasis.
Die öffentliche Website, bereitgestellte Serverfunktionen, Storeversionen und aktive
Sperren werden getrennt geprüft und freigegeben.

Der [Matrix-Abgleich](skydown-platform-sync.md) ist der aktuelle Einstieg für
Branding, Medien, Videoangebote, Merch, Godai und Chat. Er trennt umgesetzte Änderungen
von offenen Geräte- und Freigabeprüfungen. Ältere Übergaben dienen als Historie.

## Vom Angebot zur Anfrage

Der [SKYDOWN-Angebotsbetrieb und Produktionsstandard](skydown-angebotsbetrieb.md) ist der fachliche
Einstieg: Firmenfundament, Preisbasis, Angebotsprüfung, Produktionsqualität und Übergabe.
Öffentliche Pakete, interne Kalkulation und bereits versendete Kundenangebote bleiben getrennt.

Die [Leistungsübersicht](skydown-leistungen-und-preise.md) zeigt 15 Videopakete für Dreh oder
Postproduktion mit Preisbasis, Lieferumfang, Grenzen und Korrekturen. Die Website bereitet eine
E-Mail vor, die App nutzt im aktuellen Quellstand die serverseitige Paketanfrage. Beides ist
unverbindlich. Der [Serverkatalog](../functions/src/requests/production-packages.json) bestimmt
den gespeicherten Preis- und Leistungsstand. Ein späterer Katalogwechsel verändert bestehende Anfragen nicht.

## Vor der nächsten Freigabe

1. **Builds:** Projektvorgaben 1.1.0 (10062) nicht mit dem separaten Apple-Artefakt 1.1.1 (10063) verwechseln. Vor einer neuen Signierung beide Konsolen abgleichen.
2. **Zugang:** [Mindestversion](release/app-minimum-build.md) und [serverseitige Nachweise](release/store-build-admission.md) getrennt prüfen. Keine Sperre vor bestätigter Verfügbarkeit für die jeweilige Zielgruppe.
3. **KI:** [Godai-Abnahme](release/godai-parity-acceptance.md) auf beiden Plattformen dokumentieren. Die [lokale Zeitmessung](../scripts/godai-timing-probe/README.md) ersetzt keine Prüfung des produktiven Gateways.
4. **Stores:** [Metadaten und Screenshots](release/skydown-next-store-refresh.md) je Kandidat belegen. Geschlossene Alpha ist keine öffentliche Android-Freigabe.
5. **Anbieterangaben:** Die angekündigte USt-Angabe liegt noch nicht vor. Erst den exakten amtlichen Wert und seinen Verwendungszweck bestätigen. Keine Platzhalter, keine Änderungen an Impressum, Rechnungen oder Checkout auf Verdacht.

Ältere Berichte und Handbücher können noch die Namen 22kydwn und Skydown x 22 tragen. Sie beziehen sich auf ihren jeweiligen Versionsstand.

## Orientierung

SKYDOWN verbindet Filmproduktion und Postproduktion mit Website, nativer App und dem Musikbereich
ZweiZwei. Zur App gehören Creator-Medien, Merch, Godai, Konto und Support; das Firebase-Backend
steuert die geschützten Abläufe. Historische technische Namen und Kennungen bleiben bestehen.

Die wichtigsten Prinzipien:

- Nutzer sollen verstehen, was sie tun können und was sie erwarten dürfen.
- Entwickler sollen erkennen, welche Backend-Flüsse, Rollen, Limits und Sicherheitsgrenzen gelten.
- Owner und Betrieb sollen wissen, wo Live-Konfiguration, Release-Checks und Notfallsteuerung liegen.
- Recht, Datenschutz, Billing und AI-Nutzung sollen nicht in stillen Annahmen versteckt sein.

## Historische Übergaben vom 05.12.2026

- [Übergabe 07](handoffs/2026-12-05-uebergabe-07.md): neuer Einstieg (an Codex), Mehrsprachigkeit, offene Punkte.
- [Übergabe 06](handoffs/2026-12-05-uebergabe-06.md): Gesamtstand, Regeln, Builds, KI-Betrieb auf dem
  Owner-Rechner, Bereinigung und offene Punkte. Ersetzt als Einstieg alle älteren Übergaben.
- [KI-Gateway (LiteLLM vor FreeLLMAPI)](../ops/ai-gateway/README.md): Start, Limits, Kostensperre,
  Nutzung pro Nutzer und Umzug.
- [Ausführungscheckliste](modernization-execution-checklist.md): fortlaufender Nachweis aller Schritte.

Die folgenden Einstiege sind historisch.

## Einstieg vom 06.11.2026 (historisch)

Die [Unternehmens-Releaseakte](release/company-release-dossier-2026-11-06.md) trennt Quellcode,
lokale Prüfungen, Cloudfreigabe und Storestand. Eingetragene Quellen-/Originalartefaktidentität:
**1.0.8 (10060)**; das ist kein neu signierter Kandidat des aktuellen WIP und keine Bestätigung
der öffentlichen Version. Der neue Gesamtstand bleibt bis zu den dokumentierten Gates NO-GO.
Der [Gesamtstand vom 01.11.](project-status-2026-11-01.md) ist historisch.
Neuester lokaler Servernachweis: [atomare Zahlungsflows und offene Anbieter-/Cloudgates](release/payment-compatibility-2026-11-06.md).
Nachfolger: [Stripe-Periodenadapter, 77 gezielte Fälle und 232 lokale Zahlungsfälle](release/stripe-period-adapter-2026-11-06.md);
keine echte Anbieter- oder Cloudabnahme.
Aktueller Nachfolger: [Apple-Status-/Grace-/Widerrufsvertrag, 81 Applefälle in 301 lokalen Zahlungsfällen](release/apple-current-status-2026-11-06.md).
Neuester Nachfolger vom 07.11.: [authentifizierte Applequelle lokal angebunden, 53 Auth-/122 Applefälle innerhalb von 342 Zahlungsfällen](release/apple-status-auth-source-2026-11-07.md).
Echte Runtimeberechtigung und Anbieterabnahme sind weiter offen; vor deren Freigabe den neuen Apple-Sync nicht deployen.
Frisch lesend geprüft am 07.11.: [Apple-Zugänge, Rollen und konkrete Abnahmevorbereitung](release/apple-provider-preflight-2026-11-07.md).
Damals fehlten IAP-Schlüssel und Zielsecret. Anschließend ausdrücklich genehmigt:
[IAP-Schlüssel erstellt, Secretversion 1 sicher gespeichert und rückgelesen](release/apple-iap-secret-provisioning-2026-11-07.md).
Anwendung bleibt deaktiviert (`enabled: false`), keine Live-Funktionsbindung, kein Deployment oder echter Anbieterfall.
Neueste [Runtimezugriffsprüfung und konkrete Aktivierungsfolge](release/apple-runtime-access-2026-11-07.md):
keine Payloadfreigabe in den geprüften Policies/Rollen; 75 von 76 regionalen Funktionen teilen das
Runtimekonto. Eigene Apple-Identität empfohlen, nicht angelegt; Troubleshooter deaktiviert, keine
effektive Runtimeabnahme oder Rechteänderung. Begrenzter echter Lesecheck nur vorbereitet.
Danach separat genehmigt: [eigene Apple-Identität und zwei Minimalgrants eingerichtet](release/apple-dedicated-runtime-2026-11-07.md).
Vier Datenrechte nur für `(default)`, Secretzugriff nur am Zielsecret; keine aktiven Funktionszuweisungen,
keine Aktivierung/Anbieterabnahme. [Freigabevorlage für einen echten isolierten Lesecheck](release/apple-provider-readcheck.request.template.json).
Danach [eigene Apple-Ankersuche tatsächlich ausgeführt](release/apple-owner-anchor-check-2026-11-07.md):
verifiziertes Ownerprofil/Canonical ohne Appleanker, eigene Apple-Kaufhistorie leer. Bedingt genehmigter
Einmal-Lesecheck bleibt deshalb blockiert; keine Secretreads, echten Apple-Statusaufrufe oder Cloudwrites.
Neuester Schritt: [kontrollierten Sandbox-Testkauf vorbereitet](release/apple-sandbox-purchase-preparation-2026-11-07.md),
mit [leerer separater Freigabevorlage](release/apple-sandbox-purchase.request.template.json). Produkte/Build
lesend bestätigt; Testkonto/isolierter Client/Kauf noch nicht eingerichtet. Sandbox ersetzt keine
Firebaseisolation; unsicheren alten Reviewbootstrap nicht verwenden.
Nachfolgend [isolierten StoreKit-Client lokal umgesetzt und in drei gesperrten Varianten kompiliert](release/apple-sandbox-client-2026-11-07.md).
Eigenes Target ohne Pakete/Firebase, Einmaljournal und geschützte Belegaufnahme vorbereitet;
Standardfreigabe bleibt geschlossen. Keine Appausführung, Funktions-/Geräte-/Kaufabnahme oder Installation.
Aktuell danach: [86 gezielte lokale Zustands-/Speichertests plus drei erneute Builds bestanden](release/apple-sandbox-client-local-tests-2026-11-07.md).
Elf Module mit getrennten Testports/Geräteadaptern. Nur synthetische Daten und temporäre
Mac-Dateien; keine echte Keychain-/iOS-Dateischutz-/StoreKitabnahme. Keine Installation oder Aktivierung.
Danach [eigenen Sandboxkäufer angelegt und vorhandene Development-Signierung konkret vorbereitet](release/apple-sandbox-account-signing-2026-11-07.md):
Passwort nur im lokalen Mac-Schlüsselbund; Konto/DEU zurückgelesen. Profil/Zertifikat/Nash-Gerät
passen lokal zusammen, minimale externe Konfiguration eingelesen, aber Signierung/Kaufgate aus.
Apple-Vertragshinweis durch Owner prüfen; kein Kauf, signierter Client oder Installation.
Neuester Schritt: [isolierten Client tatsächlich development-signiert und streng geprüft](release/apple-sandbox-client-signed-sealed-2026-11-07.md).
Vorhandenes Xcode-verwaltetes Profil lokal gewählt, drei Binärsignaturen/Entitlements geprüft,
kompiliertes Kaufgate konstant aus. Kein Kauf oder Appstart/Installation; gleicher Quellenstand,
Original-10060 unverändert, keine Freigabe aus dem Signiernachweis.
Aktuell [Nash-Geräteabnahme mit Datenerhalt vorbereitet](release/apple-sandbox-device-preparation-2026-11-07.md):
auf Nash tatsächlich 1.0.6 (10058), Containerzugriff gesperrt; keine direkte Containersicherung.
Backupmetadaten durch macOS-Datenschutz nicht lesbar, Bestand/Verschlüsselung unbekannt.
Sicherungs-/Rückwegplan und rein lesender Gerätecheck vorhanden; **keine Installation**, bis Belege und separate Freigabe vorliegen.
Danach [normalen App-Rückweg 1.0.6 / 10058 bestätigt und verschlüsselte Yotta-Ablage vorbereitet](release/apple-sandbox-backup-resolution-2026-11-07.md).
Finder nach USB-Verbindung: 0 lokale Backups, Verschlüsselung aus. Nach eigener Freigabe nur
leeres verschlüsseltes Speicherabbild erstellt/geprüft/geschlossen; kein iPhonebackup oder Pfadwechsel.
Diese Ablagevorbereitung war noch kein Backup. Neuester Stand:
[verschlüsselte Nash-Sicherung am 08.11.2026 auf Yotta abgeschlossen](release/apple-sandbox-backup-run-2026-11-08.md),
rund 23,7 GiB, Finder-Schlosssymbol und fertiger verschlüsselter Snapshot bestätigt.
Originalordner erhalten, globaler Backup-Symlink eingerichtet; künftige lokale Backups
benötigen Yotta samt entsperrtem Backupabbild. Abbild danach sauber ausgehängt.
Keine Wiederherstellung geprüft, keine zusätzliche Archivierung bestätigt und keine
Installations-/Kauffreigabe daraus ableiten. Build 10060 unverändert.
Darauf aufbauend [nächste gesperrte Nash-Sichtprüfung konkret vorbereitet](release/apple-sandbox-next-device-step-2026-11-08.md):
frische Geräte-/Signatur-/Kennwortmetadaten und öffentlicher App-Rückweg abgeglichen;
kein Installieren/Starten/Kaufen freigegeben. Datenrisikoentscheidung und spätere Kaufphase getrennt.
Neuester Schritt nach separater Freigabe: [gesperrten Client auf Nash installiert und gestartet](release/apple-sandbox-sealed-device-check-2026-11-08.md).
Sperrbildschirm im Screenshot bestätigt, normale Appkennung jetzt mit Testclient 0.0.1 (1) belegt.
Kein Kauf/Beleg/Servercheck oder automatische Rückinstallation; Build 10060 unverändert.
Anschließend untere Aktionen, Kaltstart und Hintergrundrückkehr für den gesperrten Client
geprüft: Sperren bleiben erhalten (Bediennachweise durch Owner, Screenshot/Kaltstart durch Agent).
Optisch zu aktiv wirkende gesperrte Buttons als offener UX-Punkt dokumentiert.
Dieser Punkt ist inzwischen [lokal mit eindeutiger Sperrdarstellung überarbeitet](release/apple-sandbox-disabled-actions-2026-11-08.md)
und ohne Signierung sauber kompiliert. Noch keine neue Installation oder gerenderte Abnahme;
Nash behält den alten Client, der frühere Signierungscheckpoint bleibt unverändert geschlossen.
Konkrete nächste Arbeitsfolge: [kompatibler Rollout in vier Gruppen](release/compatible-server-rollout-runbook-2026-11-06.md)
und [37 vorbereitete Anbieterfälle](release/payment-provider-acceptance-2026-11-06.md).
Offline prüfbar mit `node scripts/prepare_payment_rollout.mjs`; kein Deploymodus, keine automatische Freigabe.
Die Handbücher bleiben datierte Editionen; späterer Codefortschritt wird nicht als bereits installierte Funktion ausgegeben.

| Perspektive | Verständlicher Einstieg |
| --- | --- |
| Nutzer | [Neue App-Anleitung DE](handbooks/de/nutzung.md), [EN](handbooks/en/user.md), [Nutzerbuch als PDF](../output/pdf/22kydwn-nutzerhandbuch.pdf) |
| KI-Nutzer | [KI, Agent und Workflows DE](handbooks/de/ki.md), [EN](handbooks/en/ai.md), [KI-Buch als PDF](../output/pdf/22kydwn-ki-handbuch.pdf) |
| Product Owner / Betrieb | [Owner-Anleitung](owner-admin.md), [Ownerbuch](../output/pdf/22kydwn-owner-handbuch.pdf), [Kostenbuch](../output/pdf/22kydwn-kosten-handbuch.pdf) |
| Entwicklung | [Entwickleranleitung](handbooks/de/entwicklung.md), [Architektur](architecture.md), [Modulgrenzen](module-boundaries.md), [Technikbuch](../output/pdf/22kydwn-technik-handbuch.pdf) |
| Updateentscheidung | [Releaseakte](release/company-release-dossier-2026-11-06.md), [Hygienenachweis](release/local-hygiene-lint-2026-11-06.md), [Ausführungscheckliste](modernization-execution-checklist.md) |

Die [sieben Handbuchausgaben und Sprachabdeckung](handbooks/README.md) werden aus gepflegtem
Markdown unter `docs/handbooks/` mit `scripts/build_handbooks.py` erzeugt. Öffentliche FAQ-Texte
bleiben separat in `functions/src/help/app-faq.json`. Bücher sind Momentaufnahmen ohne private
Livekonten; sie ersetzen weder Kostenquelle noch Rechts-/Releasefreigabe.

## Schnellstart nach Ziel

| Ziel | Einstieg |
| --- | --- |
| Angebot kalkulieren, abnehmen oder ausliefern | [SKYDOWN-Angebotsbetrieb und Produktionsstandard](skydown-angebotsbetrieb.md) |
| Kanäle und Freigaben unterscheiden | [Plattformmatrix](skydown-platform-sync.md), [Auslieferung und Rollback](deployment.md), [Testerzugang](beta-distribution.md) |
| Alle Screens und den Skydown-Designausbau nachvollziehen | [Screen-Regie und vollständiger Folgeplan](design/skydown-screen-direction-2026-11-04.md), [aktuelle Ausführungsnachweise](modernization-execution-checklist.md) |
| Produkt und System verstehen | [architecture.md](architecture.md), [backend.md](backend.md), [ai-guide.md](ai-guide.md) |
| AI aus Nutzer- und Entwicklersicht verstehen | [ai-guide.md](ai-guide.md), [ai-system.md](ai-system.md), [legal/AI_USAGE_NOTICE.md](legal/AI_USAGE_NOTICE.md) |
| App lokal bauen oder prüfen | [ios.md](ios.md), [android.md](android.md), [ci.md](ci.md) |
| Backend, Rules und Functions betreiben | [backend.md](backend.md), [deployment.md](deployment.md), [incident-runbook.md](incident-runbook.md) |
| Release vorbereiten | [release/app-release-workflow.md](release/app-release-workflow.md), [release/store-upload-runbook.md](release/store-upload-runbook.md), [release-checklist.md](release-checklist.md) |
| Owner- und Admin-Steuerung verstehen | [owner-admin.md](owner-admin.md), [backend.md](backend.md), [commerce.md](commerce.md) |
| Store-Auftritt und Review vorbereiten | [store/README.md](store/README.md), [store/app-store.md](store/app-store.md), [store/google-play.md](store/google-play.md) |
| App prüfen, übernehmen oder erwerben | [buyer/README.md](buyer/README.md), [buyer/technical-due-diligence.md](buyer/technical-due-diligence.md), [buyer/transfer-checklist.md](buyer/transfer-checklist.md) |
| App wirtschaftlich bewerten | [business-valuation-analysis.md](business-valuation-analysis.md) |
| Transparenz, Nachbau und Verantwortlichkeiten prüfen | [transparency-reengineering.md](transparency-reengineering.md), [compliance/README.md](compliance/README.md) |

## Kernbereiche

- [USER_GUIDE.md](USER_GUIDE.md) - verständlicher Produktführer für App-Nutzung, Bereiche und Erwartungen
- [ai-guide.md](ai-guide.md) - Premium-Anleitung für AI, getrennt nach Nutzererlebnis und Entwickler-/Backend-Vertrag
- [ai-system.md](ai-system.md) - technische AI-Systemkarte mit Bot, Visuals, Agent, FAQ, Limits und Sicherheit
- [backend.md](backend.md) - Firebase, Functions, Firestore, Storage, App Check, Runtime-Kontrollen und Backend-Autorität
- [commerce.md](commerce.md) - Shop, Orders, Checkout, Versand, Payment-Rails und Memberships
- [owner-admin.md](owner-admin.md) - Owner-Abläufe, Admin-Berechtigungen, Kill-Switches und Governance
- [architecture.md](architecture.md) - Gesamtarchitektur und Produktzusammenhang
- [branding.md](branding.md) - Sprache, Produktnamen, Copy-Regeln und Markenlogik
- [business-valuation-analysis.md](business-valuation-analysis.md) - wirtschaftliche Einordnung, Kostenrekonstruktion, IP-/Verkaufswert und Wertsteigerungsmaßnahmen
- [buyer/README.md](buyer/README.md) - kanonisches Informationspaket für Abnehmer, Käufer, Partner und technische Prüfer
- [buyer/technical-due-diligence.md](buyer/technical-due-diligence.md) - Frameworks, Versionen, Architektur, Daten, Sicherheit, QA und technische Risiken
- [buyer/transfer-checklist.md](buyer/transfer-checklist.md) - vollständige Konto-, Rechte-, Secret-, Daten- und Betriebsübergabe ohne geheime Werte

## Plattform und Entwicklung

- [ios.md](ios.md) - iOS-Setup, Signing, Build und QA
- [android.md](android.md) - Android-Setup, Compose-Build-Flow und Gerätehinweise
- [ci.md](ci.md) - CI-Jobs, Pfadfilter, Quality Gates und Trigger-Verhalten
- [deployment.md](deployment.md) - Deploy-Ablauf, selektive Deploys, Rollback und Checks nach dem Deploy
- [incident-runbook.md](incident-runbook.md) - Incident-Szenarien, Rollen, Schweregrade, Kommunikation und Hotfix-Pfade
- [workflow-http-api-activepieces.md](workflow-http-api-activepieces.md) - serverseitige HTTP-Workflow-API für Reminder, Tasks und Notes
- [activepieces-router-premium-v2.5.mjs](activepieces-router-premium-v2.5.mjs) - kopierbarer Activepieces-Code-Step fuer den Premium-Router
- [automation/agent-results-contract.md](automation/agent-results-contract.md) - erwartetes Agent-/Workflow-Result-Format
- [automation/activepieces-minimal-app-flow.md](automation/activepieces-minimal-app-flow.md) - minimaler Activepieces-Flow für Agent-Automation
- [automation/chatgpt-prompt-activepieces-skyos.md](automation/chatgpt-prompt-activepieces-skyos.md) - Prompt-Vorlage für Activepieces-Workflow-Entwürfe

## Release und Store

Die Quellenmetadaten stehen auf `1.1.0 / 10062`. Das Apple-Artefakt `1.1.1 / 10063` und der
geschlossene Android-Alpha-Track sind getrennte Release-Nachweise. `1.0.8 / 10060` gehört zur
älteren Releaseakte. Vor einem Update den tatsächlichen Store- und Serverstand erneut prüfen;
ein neuer signierter Kandidat und seine Freigabe sind eigene Schritte.

Der finale öffentliche Rollout wird weiterhin in den Store-Konsolen gesteuert. Dieses Repository
trennt den dokumentierten Quellstand, die Build-Identität, historische Review-Fixes und die offenen
Console-/Monitoring-Schritte.

- [release/app-release-workflow.md](release/app-release-workflow.md) - verbindlicher Schritt-für-Schritt-Release für iOS, Android und Backend
- [release/store-upload-runbook.md](release/store-upload-runbook.md) - Build-Identität, Upload-Status, Blocker, Hashes und nächste Console-Schritte
- [release-checklist.md](release-checklist.md) - Go/No-Go-Checkliste für Release Candidates
- [../manual-test-checklist.md](../manual-test-checklist.md) - Rollen- und Plattform-Smoke-Matrix
- [beta-distribution.md](beta-distribution.md) - Zugangspfad für externe Tester und kurzes Feedback-Skript
- [store/README.md](store/README.md) - Store-Präsenz, Screenshots und Review-Vorbereitung
- [store/screenshots.md](store/screenshots.md) - Screenshot-Story und Store-Bildlogik

## Recht, Vertrauen und Compliance

- [legal/terms.md](legal/terms.md)
- [legal/privacy.md](legal/privacy.md)
- [legal/imprint.md](legal/imprint.md)
- [legal/SUBSCRIPTION_TERMS.md](legal/SUBSCRIPTION_TERMS.md)
- [legal/AI_USAGE_NOTICE.md](legal/AI_USAGE_NOTICE.md)
- [LEGAL_OVERVIEW.md](LEGAL_OVERVIEW.md)
- [compliance/README.md](compliance/README.md)

Diese Dokumente sind Teil des Vertrauensmodells. Änderungen an AI, Billing, Rollen, Store-Copy,
Account-Löschung, Support, Commerce oder Datenverarbeitung sollten immer gegen diese Texte geprüft
werden.

## Ergänzende Referenzen

- [brand-architecture-and-launch-positioning.md](brand-architecture-and-launch-positioning.md) - SkyOS/Skydown-Hierarchie, Launch-Framing und Differenzierung
- [design/SKYOS_EXPERIENCE_PRINCIPLES.md](design/SKYOS_EXPERIENCE_PRINCIPLES.md) - Experience-Prinzipien
- [faq.md](faq.md) - operative Antworten für Support und Nutzerfragen
- [localization-terminology-glossary.md](localization-terminology-glossary.md) - Terminologie und Übersetzungslogik
- [Sprachenprüfung](localization-audit.md) – Store-Anzeige, Ressourcen, tatsächliche Lücken und Nachweisgrenzen
- [Sprachfreigabe](localization-roadmap.md) – Prüfmatrix nach Plattform, Build und Nutzerweg
- [ai-membership-funnel-metrics.md](ai-membership-funnel-metrics.md) - AI-Membership-Metriken
- [ai-subscriptions-rollout-brief.md](ai-subscriptions-rollout-brief.md) - AI-Subscription-Rollout
- [store/review-prep.md](store/review-prep.md) - Store-Review-Vorbereitung

## Kompatibilität

Ältere Einstiegspunkte wie `DEVELOPER_GUIDE.md`, `OWNER_GUIDE.md`, `LEGAL_OVERVIEW.md` und
`RELEASE_CHECKLIST.md` bleiben im Repository, damit bestehende Verweise nicht brechen. Die
kanonischen Inhalte liegen in den thematisch sortierten Dokumenten oben.

## Qualitätsstandard

Die Doku trennt Anleitung, Referenz und Entscheidungsgrundlagen nach dem
[Diátaxis-Modell](https://diataxis.fr/). Ein Nutzerweg erklärt die nächsten Schritte,
der Katalog beschreibt überprüfbare Fakten, das Owner-Handbuch hält Entscheidung und Nachweis getrennt.

Jede Änderung, die Nutzervertrauen, Produktverhalten, Berechtigungen, Billing, AI, Rechtstexte,
Release-Prozess oder Backend-Autorität betrifft, sollte mit einer passenden Dokumentationsänderung
kommen.

22kydwn soll nicht von stillen Annahmen leben. Die Dokumentation ist Teil des Produkts.
