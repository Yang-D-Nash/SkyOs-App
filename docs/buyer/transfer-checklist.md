# Übernahme- und Transfer-Checkliste

Stand: 11. August 2026
Zweck: kontrollierte Übergabe des Produkts an einen Käufer, Abnehmer oder neuen Betreiber

Diese Liste ist ein technischer und operativer Rahmen, kein Ersatz für Kaufvertrag, Steuerberatung,
Datenschutzberatung oder die Transferregeln der jeweiligen Plattform. Jeder Punkt erhält bei der
Übergabe Owner, Termin, Status und Nachweislink in einem geschützten Datenraum.

## 1. Vertrags- und Scope-Klärung

- [ ] Genaue Assets definieren: Code, Git-Historie, Domains, Marken, Designs, Musik, Videos, Merch,
      Store-Listings, Firebase-Daten, Nutzerverträge, Analytics und Supportmaterial
- [ ] Asset Deal, Lizenz oder Betriebsübergabe eindeutig festlegen
- [ ] Kaufpreis, Zahlungsmeilensteine, Gewährleistung, Haftung und bekannte Mängel festhalten
- [ ] Übernommene und ausgeschlossene Verbindlichkeiten, Refunds, Chargebacks und Supportfälle klären
- [ ] Datenübertragung und Verantwortlichenwechsel DSGVO-konform bewerten
- [ ] Übergabezeitraum, Ansprechpartner, Reaktionszeiten und 30-Tage-Support schriftlich festlegen

## 2. Rechtekette und Intellectual Property

- [ ] Urheberschaft/Abtretung für iOS-, Android-, KMP-, Functions-, Site- und Script-Code belegen
- [ ] Rechte an `Skydown x 22`, `22kydwn`, `ZweiZwei`, `Skydown Entertainment` und Logos prüfen
- [ ] Artist-, Musik-, Cover-, Video-, Foto-, Thumbnail- und Social-Media-Rechte dokumentieren
- [ ] Merch-Designs, Produktfotos, Mockups und Lieferantenrechte dokumentieren
- [ ] Store-Screenshots, Texte, Übersetzungen und Marketingassets einbeziehen
- [ ] Fontrechte für Syne, Awergy und Graffiti-/Display-Fonts inklusive kommerzieller App-Einbettung belegen
- [ ] Open-Source-Lizenzen und Notice-Pflichten aus SPM, Gradle und npm erzeugen/prüfen
- [ ] Drittanbieter-Verträge auf Abtretbarkeit, Kündigung und Re-Provisioning prüfen

## 3. Git und Quellcode

- [ ] Zielorganisation/-konto und private Repository-Berechtigungen festlegen
- [ ] Branches, Tags, Releases, Issues, Actions und geschützte Branches inventarisieren
- [ ] `main`/Release-Branch und aktuelles Candidate-Commit schriftlich festhalten
- [ ] GitHub Actions Secrets/Variables separat exportieren und im Ziel neu anlegen
- [ ] Bestätigen, dass kein öffentliches Repository und keine README-Sync-Automation mehr betrieben werden
- [ ] Secret Scan und große Binär-/LFS-Prüfung durchführen
- [ ] Frischen Clone ohne lokale Caches bauen und testen
- [ ] Alte Zugänge erst nach erfolgreicher Abnahme entziehen

## 4. Apple

- [ ] App Store Connect: App `6761268946`, Bundle `com.skydown.ios`, Verkäufer und Vertragsstatus prüfen
- [ ] App-Transferfähigkeit nach Apples aktuellen Regeln prüfen; IAP/Subscriptions und Sign in with Apple gesondert beachten
- [ ] Developer-Team-Rollen, Agreements, Banking, Tax und Trader-Daten dokumentieren
- [ ] Distribution-Zertifikate, Provisioning Profiles, APNs und App-Attest-Konfiguration inventarisieren
- [ ] App Store Connect API Keys im Ziel neu erstellen; `.p8` niemals über Git übertragen
- [ ] Sign in with Apple Transfer Identifier/Service-Konfiguration falls erforderlich migrieren
- [ ] Firebase-iOS-App, OAuth Redirects und URL Schemes nach Transfer prüfen
- [ ] Live-Version, aktuelle Reviews, Regionen, Preise, Screenshots, App Privacy und Age Rating exportieren
- [ ] StoreKit-Produkte, Subscription Groups, Preise, Restore und Server-Sync in Sandbox abnehmen
- [ ] Neue Version erst nach signiertem Übergabe-Go/No-Go veröffentlichen

## 5. Google Play und Android Signing

- [ ] Play-Console-App `com.nash.skyos`, aktuelle Tracks und App-Status gemeinsam prüfen
- [ ] App-Transferfähigkeit, Play App Signing und Upload-Key-Verfahren dokumentieren
- [ ] Keystore-Datei und Passwörter über getrennte sichere Kanäle übertragen oder Schlüsselreset planen
- [ ] Service Account im Käuferprojekt neu anlegen und minimal berechtigen
- [ ] Data Safety, Content Rating, Regionen, Listing, Testergruppen und Policy-Status exportieren
- [ ] In-App-Produkte/Subscriptions, License Testing und Entitlement-Sync abnehmen
- [ ] Release-AAB aus frischem Checkout signieren, verifizieren und zunächst intern verteilen
- [ ] Keine öffentliche Play-Verfügbarkeit behaupten, bis der öffentliche Listing-Nachweis vorliegt

## 6. Firebase und Google Cloud

- [ ] Projekt `skydown-a6add`, Organisation, Billing Account, Regionen und IAM inventarisieren
- [ ] Entscheiden: Projekt übertragen oder neues Zielprojekt mit Daten-/Config-Migration aufbauen
- [ ] Firebase Auth Provider, OAuth Clients, Authorized Domains und E-Mail-Templates prüfen
- [ ] Firestore-Daten, Indizes, Rules und Export-/Restore-Verfahren prüfen
- [ ] Storage-Buckets, CORS, Rules, Lifecycle, Dateirechte und Volumen inventarisieren
- [ ] 66 Function-Exports, Trigger, Scheduler, Pub/Sub, Regionen und Laufzeit Node 22 inventarisieren
- [ ] Hosting-Domains, Redirects, Zertifikate, Legal-/Support-Seiten und Deploymentziel prüfen
- [ ] App Check für Apple und Android sowie Debug-Tokens bereinigen
- [ ] Remote Config, Analytics, Crashlytics, Messaging/APNs und Datenaufbewahrung prüfen
- [ ] AI-/Gemini-Projekt, Quoten, Billing, Modellregion und Budgetalarme prüfen
- [ ] Secrets im Ziel neu anlegen und danach alte Versionen rotieren/widerrufen
- [ ] Vor Migration verschlüsselten Backup-/Exportnachweis erstellen; Restore testweise validieren

## 7. Secret-Inventar ohne Werte

Die Namen dienen der Vollständigkeitsprüfung. Werte gehören ausschließlich in einen Passwortmanager,
Cloud Secret Manager oder CI Secret Store.

| Gruppe | Secret/Material |
| --- | --- |
| Android Signing | `SKYOS_UPLOAD_STORE_FILE`, `SKYOS_UPLOAD_STORE_PASSWORD`, `SKYOS_UPLOAD_KEY_ALIAS`, `SKYOS_UPLOAD_KEY_PASSWORD` |
| Apple Upload | `ASC_KEY_ID`, `ASC_ISSUER_ID`, `ASC_KEY_PATH`, Distribution-Zertifikat/Profil |
| Google Play | `SUPPLY_JSON_KEY`, Play-Service-Account |
| Firebase QA | Projekt-ID, Web API Key, Owner-Testkonto; keine produktiven Passwörter in Git |
| E-Mail | `SMTP_CONNECTION_URL` |
| Stripe | `STRIPE_SECRET_KEY`, `STRIPE_WEBHOOK_SECRET` |
| Shopify | `SHOPIFY_ADMIN_ACCESS_TOKEN`, `SHOPIFY_STORE_DOMAIN` |
| AI/Agent | `MANUS_API_KEY`, `XAI_API_KEY`, Google-/Gemini-Projektzugriff |
| Social | Spotify-, YouTube-, Meta- und TikTok-Client-/Token-Werte |
| Automation | `SKYOS_WORKFLOW_SECRET`, `AGENT_RUN_CALLBACK_SECRET` |
| GitHub/CI | Alle Store-/Deploy-Secrets und Variablen; nicht mehr benötigte Secrets entfernen |

- [ ] Werte im Käufer-Tenant neu erzeugen, wo möglich
- [ ] Gültigkeit und minimal notwendige Rechte testen
- [ ] Webhooks/Redirects auf neue Werte umstellen
- [ ] Logs auf fehlgeschlagene Altzugriffe überwachen
- [ ] Verkäuferwerte nach Abnahme widerrufen und die Rotation protokollieren

## 8. Commerce, Domains und Kommunikation

- [ ] Stripe-Konto, KYC, Auszahlungen, Steuern, Webhooks, Produkte und offene Disputes prüfen
- [ ] Shopify-Store, Admin-App, Produkte, Bestand, Fulfillment, Policies und Domain prüfen
- [ ] Apple-/Google-Subscription-Produkt-Mapping gegen Firebase Remote Config prüfen
- [ ] Refund-, Chargeback-, Order- und Supportverantwortung zum Stichtag festlegen
- [ ] Domain-Registrar, DNS, Firebase Hosting, SSL und Redirects übertragen
- [ ] Support-E-Mail, SMTP, SPF, DKIM, DMARC und Weiterleitungen migrieren
- [ ] Impressum, Datenschutz, AGB, Support und Store-URLs auf neuen Verantwortlichen aktualisieren
- [ ] Social-, Spotify-, YouTube-, Meta- und TikTok-Konten/Apps übertragen oder neu verbinden

## 9. Daten, Datenschutz und Compliance

- [ ] Dateninventar und Verarbeitungstätigkeiten mit realer Produktionskonfiguration abgleichen
- [ ] Controller/Processor-Rollen und AVV/DPA für Firebase/Google, Apple, Stripe, Shopify, AI und E-Mail prüfen
- [ ] Rechtsgrundlagen und Einwilligungen für Konto, Analytics, Push, AI, Orders und Support prüfen
- [ ] Betroffenenrechte: Auskunft, Export, Löschung, Widerruf und Beschwerdeweg testen
- [ ] Aufbewahrungs- und Löschfristen für User-, AI-, Order-, Log-, Crash- und Backupdaten festlegen
- [ ] App Privacy und Google Data Safety mit aktivierten SDKs/Providern abgleichen
- [ ] Incident-, Breach-, Abuse- und Copyright-Prozess übergeben
- [ ] Keine produktiven Nutzerdaten in ungeschützte Datenräume oder lokale Testsysteme kopieren

## 10. Technische Abnahme

- [ ] Repository-Release-Identität: iOS `1.0.5 (10053)`, Android `1.0.5 (10046)`
- [ ] `./scripts/release_identity_check.sh` erfolgreich
- [ ] Shared Tests, Android Lint/Detekt/Tests, Functions- und Rules-Tests erfolgreich
- [ ] iOS Clean Build und zielgerichtete Unit-/UI-Tests erfolgreich
- [ ] App Check, Auth und eine normale User- sowie Owner/Admin-Session abgenommen
- [ ] Alle sechs Artists sichtbar; `Dangu61` erscheint nur kanonisch als `Dangu`
- [ ] YouTube-Admin-Story vollständig: create, validate, edit, publish/hide, feature, delete
- [ ] YouTube-Nutzer-Story: Kartenbild, Titel/Metadaten, Wiedergabe und externer Fallback
- [ ] Intro schließen, erneut öffnen und ohne Startblockade verwenden
- [ ] AI Consent, Text, Visual/Agent-Fallback, Limits und Budgetschutz prüfen
- [ ] Reminder/Push, Tasks, Notes, Shop, Order, Checkout, Membership und Restore prüfen
- [ ] Legal-/Support-Links aus den Store-Builds prüfen
- [ ] Crashlytics/Analytics/Logs ohne kritische neue Cluster beobachten

## 11. Cutover und 30-Tage-Plan

### Vor Cutover

- [ ] Freeze-Fenster und Datenstichtag vereinbaren
- [ ] Backups, Exporte und Rollback-Verantwortliche benennen
- [ ] Käuferzugänge read-only, dann adminfähig testen
- [ ] Statusseite/Supportkommunikation für mögliche Unterbrechung vorbereiten

### Cutover

- [ ] IAM, Stores, Domains, Secrets, Webhooks und Billing in definierter Reihenfolge umstellen
- [ ] Auth, Content, AI, Orders, Push und Hosting unmittelbar smoke-testen
- [ ] Runtime-Lockdown nur bei definiertem Incident aktivieren
- [ ] Jede Änderung mit Uhrzeit, Operator und Ergebnis protokollieren

### Nach Cutover

- [ ] 2-Stunden-, 24-Stunden-, 7-Tage- und 30-Tage-Monitoring durchführen
- [ ] Fehlgeschlagene Auth-, Function-, Payment-, Push- und Webhook-Ereignisse prüfen
- [ ] Alte Tokens, Service Accounts, Zertifikate und Nutzerzugänge widerrufen
- [ ] Finale Inventar- und Zugriffsbestätigung von beiden Parteien signieren
- [ ] Offene Punkte in Betriebsbacklog und Support-SLA überführen

## 12. Abnahmepaket

Die Übergabe gilt technisch erst als vollständig, wenn mindestens vorliegen:

- signierter Scope-/Asset-Anhang und Rechtekettenverzeichnis
- Repository-/Commit-/Tag-Nachweis und grüner Clean-Build-Bericht
- Store-, Firebase-, Domain-, Payment- und Provider-Inventar
- Secret-Rotationsprotokoll ohne Secret-Werte
- Datenexport-/Backup- und Restore-Nachweis
- aktuelle Architektur-, Backend-, Release-, Incident- und Compliance-Dokumentation
- KPI-/Kostenexporte, falls sie Teil der Kaufpreisbegründung sind
- schriftlich akzeptierte Known-Issues-Liste und 30-Tage-Handover-Regelung
