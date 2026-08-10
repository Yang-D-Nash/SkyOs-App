# 22kydwn Käufer- und Interessentenpaket

Stand: 10. August 2026
Geltungsbereich: Repository, mobile Clients, Firebase-Backend, Store- und Betriebsunterlagen
Zielgruppe: Käufer, Abnehmer, Investoren, technische Prüfer, Agenturen und künftige Betreiber

Dieses Verzeichnis ist der kanonische Einstieg für eine Produkt- oder technische Due Diligence.
Es erklärt den belegbaren Stand, ohne Zugangsdaten, private Schlüssel, produktive Tokens oder
Nutzerdaten offenzulegen. Store-Status, Umsatz, Nutzerzahlen und Rechte gelten nur dann als
verifiziert, wenn der jeweils genannte Primärnachweis vorliegt.

## Kurzprofil

22kydwn ist eine native Creator- und Operations-App für KI-Assistenz, Produktivität, kuratierte
Musik- und Videoinhalte, Merch/Commerce, Memberships und administrative Steuerung. Die öffentliche
iOS-App heißt im Store **Skydown x 22**, während Oberfläche und Launcher **22kydwn** verwenden.

| Punkt | Belegbarer Stand |
| --- | --- |
| Apple | `Skydown x 22 1.0.4` ist öffentlich; Apple Track ID `6761268946`, Bundle ID `com.skydown.ios` |
| Repository | Nächster Candidate `1.0.5`: iOS Build `10053`, Android `versionCode 10046` |
| Android | Native App vorhanden; keine öffentliche Google-Play-Verfügbarkeit wird behauptet |
| Backend | Firebase-Projekt `skydown-a6add`, Cloud Functions Gen 2, Firestore, Storage, Hosting, Auth, App Check |
| Sprachen | Deutsch, Englisch, Spanisch, Französisch, Italienisch, Japanisch, Niederländisch, Polnisch, Portugiesisch, Türkisch |
| Quellmodell | Closed Source; eine Übertragung erfordert einen gesonderten Vertrag und eine Rechteprüfung |

Öffentlicher Apple-Nachweis: [App-Store-Eintrag](https://apps.apple.com/de/app/skydown-x-22/id6761268946)
und [Apple Lookup API](https://itunes.apple.com/lookup?id=6761268946&country=de).

## Produktumfang

| Bereich | Nutzerseite | Owner-/Adminseite |
| --- | --- | --- |
| Konto und Vertrauen | Registrierung/Login, Apple/Google-Anmeldung, Einwilligungen, Profil, Kontolöschung | Rollen, Claims-Sync, Registrierungs- und Schreibsperren |
| KI | Text-Bot, Visuals, Agent, Verlauf, Limits und Datenfreigabe | Runtime-/Prompt-Steuerung, Budgetschutz, Membership- und FAQ-Auswertung |
| Produktivität | Reminder, Push, Tasks, Notes, Ziele, Gewohnheiten und Stimmungslogs | Runtime- und Workflow-Kontrolle im zulässigen Rollenmodell |
| Musik | Sechs kuratierte Artists, Artist-Seiten, externe Musik-/Social-Links | Artist-Dokumente verwalten; Aliase werden kanonisch zusammengeführt |
| Video | Kuratierte YouTube-Link-Karten und In-App-/externe Wiedergabe | Link anlegen, prüfen, bearbeiten, veröffentlichen/verbergen, hervorheben, löschen |
| Merch/Commerce | Katalog, Warenkorb, Order- und Checkout-Pfade | Shopify-Sync, Order-Verarbeitung, Stripe-Konfiguration und Support |
| Membership | Pläne, Kauf-/Checkout-Einstiege, Entitlements, Restore | Sync-, Revenue-, Experiment- und Hygiene-Flows |
| Betrieb | Support-, Datenschutz-, AGB- und Impressumszugriff | Runtime-Lockdown, Upload-Steuerung, Monitoring- und Incident-Pfade |

Der aktuelle Artist-Vertrag ist: **JANNO, MAVE040, Tangajoe007, Dangu, Yang D. Nash und ThaDude**.
`Dangu61` ist ein Alias von `Dangu` und kein siebter sichtbarer Artist.

## Video- und Firebase-Kostenmodell

Der Video-Hub speichert redaktionelle Metadaten und YouTube-URLs, nicht die verlinkten Videodateien.
Das reduziert Storage- und Egress-Risiken im Firebase-Free-/Spark-Kontext. Thumbnail- und
Wiedergabe-Verfügbarkeit hängen von YouTube und dem jeweiligen Video ab. Das gebündelte Introvideo
ist davon getrennt und Teil der App-Binaries.

KI-, Functions-, Firestore-, Storage- und Drittanbieterkosten sind nutzungsabhängig. Ein Käufer muss
vor Übernahme insbesondere Blaze-/Billing-Anforderungen, AI-Quoten, Budget-Lockdown, Providerpreise
und die Verfügbarkeit serverseitiger Visual-/Agent-Funktionen prüfen. Ein kostenloser Firebase-Tarif
ist kein belastbarer Kostenrahmen für unbeschränktes Produktionswachstum.

## Liefer- und Prüfbestand

Im Repository vorhanden:

- native iOS-/iPadOS-App, native Android-App und Kotlin-Multiplatform-Modul
- Firebase Functions, Rules, Indizes, Hosting und Emulator-Tests
- CI-, Fastlane-, Build-, Release-, Lokalisierungs- und Screenshot-Werkzeuge
- Nutzer-, Admin-, Architektur-, Backend-, AI-, Commerce-, Legal-, Compliance- und Incident-Doku
- Store-Screenshots, Listing-Entwürfe und historische Review-/Release-Nachweise
- Secret- und Signing-Templates ohne produktive Werte

Nicht allein durch das Repository bewiesen:

- Eigentum und Übertragbarkeit sämtlicher Marken, Musik, Videos, Logos, Fotos und Fonts
- aktueller Umsatz, MRR/ARR, Downloads, MAU/DAU, Retention, CAC, LTV oder Churn
- vollständiger aktueller Google-Play-Console-Status
- Übertragbarkeit oder Vertragsstatus von Apple-, Google-, Firebase-, Shopify-, Stripe-, SMTP-,
  Social-, AI- und Workflow-Konten
- rechtsanwaltliche Freigabe von Datenschutz, AGB, Impressum, AVV/DPA und Store-Angaben
- produktive Secret-Werte, private Schlüssel und Nutzerdaten; diese gehören ausdrücklich nicht in Git

## Due-Diligence-Ampel

| Bereich | Status | Vor Abschluss erforderlich |
| --- | --- | --- |
| iOS-Produktnachweis | belegt | Live-App und App Store Connect gemeinsam prüfen |
| Quellcode/Buildbarkeit | lokal belegt | reproduzierbaren Clean Build im Übergabetermin wiederholen |
| Android-Produkt | Quellcode/Tests belegt | Play Console, Signing und Ziel-Track prüfen |
| Backend-Architektur | im Repo belegt | produktives Firebase-Projekt, Billing und IAM gemeinsam prüfen |
| Security-Modell | Rules/Functions/Tests vorhanden | externe Security- und Datenschutzprüfung empfohlen |
| Umsatz/Traction | nicht belegt | Export aus Store-, Analytics-, Payment- und Supportsystemen |
| IP-/Content-Rechte | nicht abschließend belegt | Rechtekette und Lizenzbelege in den Datenraum aufnehmen |
| Betriebsübergabe | vorbereitet | [Transfer-Checkliste](transfer-checklist.md) vollständig abzeichnen |

## Dokumentenkarte

- [Technische Due Diligence](technical-due-diligence.md): Frameworks, Versionen, Architektur,
  Datenmodell, Integrationen, Security, QA, Betrieb und technische Risiken
- [Transfer-Checkliste](transfer-checklist.md): Accounts, Rollen, Secrets, Domains, Store, Firebase,
  Payments, Rechte, Daten, Abnahme und 30-Tage-Handover
- [Wirtschaftsanalyse](../business-valuation-analysis.md): Kostenrekonstruktion, Werttreiber,
  Wertminderer und Bewertungsgrenzen
- [Architektur](../architecture.md), [Backend](../backend.md), [AI-System](../ai-system.md),
  [Commerce](../commerce.md), [Owner/Admin](../owner-admin.md)
- [Release-Runbook](../release/store-upload-runbook.md), [Deployment](../deployment.md),
  [Incident-Runbook](../incident-runbook.md), [Compliance](../compliance/README.md)

## Empfohlener Prüfablauf

1. Öffentliche App, Store-Metadaten und Quell-Release-Identität abgleichen.
2. Clean Builds und automatisierte Tests aus einem frischen Checkout ausführen.
3. Firebase IAM, Billing, Rules, Functions, Secrets und Backups im produktiven Projekt prüfen.
4. Apple/Google-Produkte, Verträge, Auszahlung, Steuer-/Trader-Daten und Transferfähigkeit prüfen.
5. Drittanbieter-Konten, Webhooks, Domains, E-Mail und Datenverarbeitungsverträge prüfen.
6. Rechtekette für Marke, Code, Musik, Video, Merch, Bilder, Fonts und Store-Assets belegen.
7. KPI-/Kostenexporte separat verifizieren und erst dann eine Umsatzbewertung vornehmen.
8. Übergabeplan, Haftungsgrenzen, Supportphase und Abnahmekriterien vertraglich festhalten.

## Vertraulichkeit

Dieses Paket ist absichtlich secret-frei. Produktive Werte werden nur über einen geeigneten
Passwortmanager oder Secret Manager geteilt, niemals per Markdown, Chat, Ticket, E-Mail-Anhang oder
Git-Commit. Vor einer externen Datenraumfreigabe sind persönliche Daten und historische lokale
Artefaktpfade zusätzlich zu redigieren.
