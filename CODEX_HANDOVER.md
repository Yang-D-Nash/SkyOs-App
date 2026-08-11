# Engineering Handover

Stand: 11. August 2026
Repository: `SkyOs-App`
Aktiver Candidate: `1.0.5` — iOS `10053`, Android `10046`
Öffentlicher Apple-Stand: `Skydown x 22 1.0.4`

## 1. Statusgrenzen

- Apple weist Version `1.0.4` seit 2026-08-08 öffentlich aus.
- Der aktuelle Arbeitsstand `1.0.5` enthält weitere YouTube-UI- und Admin-Pflegeverbesserungen und
  ist noch nicht hochgeladen, geprüft oder veröffentlicht.
- Android wird nativ aus derselben Produktbasis gepflegt. Eine öffentliche Play-Verfügbarkeit wird
  nicht behauptet.
- GitHub-Quellcode und Repository-Dokumentation werden ausschließlich privat betrieben; der frühere
  Public-README-Mirror und seine Sync-Automation sind stillgelegt.
- Das Firebase-Projekt ist `skydown-a6add`; produktive Deploys und Konsolenänderungen erfolgen nur
  nach explizitem Release-Go.

## 2. Aktueller Funktionsstand

- sechs kanonische Artists: JANNO, MAVE040, Tangajoe007, Dangu, Yang D. Nash, ThaDude
- Alias `Dangu61` wird mit `Dangu` zusammengeführt, ohne andere Artists auszublenden
- Video-Hub verwendet YouTube-Links statt Firebase-Video-Uploads
- Owner/Admin kann Videos anlegen, URL validieren, bearbeiten, veröffentlichen/verbergen,
  hervorheben und löschen
- Nutzer erhalten stabilere Karten/Thumbnails, Player-/Browser-Fallbacks und verständliche Fehler
- Introvideo ist als App-Asset gebündelt, schließbar und erneut aufrufbar
- bestehende Auth-, AI-, Productivity-, Commerce-, Membership-, Legal- und Runtime-Control-Flows
  bleiben Teil des Produkts

## 3. Stack

| Schicht | Basis |
| --- | --- |
| Apple | Swift/SwiftUI, iOS 18.5, Firebase iOS SDK 12.12.0, Google Sign-In 8.0.0 |
| Android | Kotlin 2.3.20, Compose BOM 2026.02.01, AGP 9.1.1, SDK 26-36, Firebase BOM 34.11.0 |
| Shared | Kotlin Multiplatform, Coroutines 1.10.2, Serialization 1.9.0 |
| Backend | Firebase/Cloud Functions Gen 2, Node 22, Admin SDK 13.9.0, Genkit 1.33.0 |
| Release | Xcode/SwiftPM, Gradle 9.3.1, GitHub Actions, Fastlane, Firebase CLI |

Vollständige Matrix: [docs/buyer/technical-due-diligence.md](docs/buyer/technical-due-diligence.md).

## 4. Verzeichnisorientierung

- `Skydown App/`: iOS-/iPadOS-App
- `androidApp/`: Android-App
- `shared/`: ausgewählte KMP-Modelle und Domain-Helfer
- `functions/`: Callables, HTTP-Endpunkte, Trigger, Scheduler und Backend-Tests
- `firestore.rules`, `storage.rules`, `firestore.indexes.json`: Datenzugriff und Indizes
- `site/`: Firebase-Hosting für Legal, Support und öffentliche Seiten
- `scripts/`, `fastlane/`, `.github/workflows/`: QA, Release und Automation
- `docs/`: Produkt-, Architektur-, Betriebs-, Legal-, Store- und Käuferdokumentation

## 5. Lokaler Start und Pflichtchecks

```bash
./scripts/release_identity_check.sh
./scripts/ci_local_gate.sh
```

Gezielt:

```bash
./gradlew :shared:allTests
./gradlew :androidApp:compileDebugKotlin :androidApp:testDebugUnitTest
npm ci --prefix functions
npm run build --prefix functions
npm test --prefix functions
xcodebuild -project "Skydown App.xcodeproj" \
  -scheme "Skydown App" \
  -configuration Debug \
  -destination "generic/platform=iOS" \
  CODE_SIGNING_ALLOWED=NO build
```

Voraussetzungen: Xcode mit iOS-SDK, JDK 17 für CI-/Bytecode-Kompatibilität, Gradle Wrapper, Node 22
für Functions und die in den Runbooks beschriebenen Store-/Firebase-Werkzeuge.

## 6. Letzte Verifikation

Am 2026-08-10/11:

- Release Identity für iOS `1.0.5 (10053)` und Android `1.0.5 (10046)`: erfolgreich
- Android `compileDebugKotlin` und Unit Tests: erfolgreich (`BUILD SUCCESSFUL`)
- Functions Syntax und sequenzieller Node-Testlauf: 39/39 erfolgreich
- interne Markdown-Links, Whitespace und `git diff --check`: erfolgreich
- Repository-/Remote-Abgleich: Maintenance-Branch vollständig auf dem privaten Remote; `main` wird
  auf denselben Candidate-Stand konsolidiert; Public-Mirror-Automation entfernt
- iOS generischer Device-Debug-Build: für den YouTube-Code vor dem reinen Versions-/Doku-Bump
  erfolgreich; der frische Post-Bump-Lauf wurde nach langem externem USB-I/O beendet
- Firestore-/Storage-Rules: unveränderter Stand hatte zuvor bestanden; der heutige Wiederholungslauf
  startete wegen eines nicht abgeschlossenen Emulator-Downloads nicht

Vor Archive/Upload sind deshalb ein frischer iOS-Build und die Rules-Emulator-Suite erneut Pflicht.
Store-, Payment-, Device- und Produktionssmokes bleiben separate manuelle Abnahmen.

## 7. Release und Deploy

- Kanonischer Store-/Build-Status: [docs/release/store-upload-runbook.md](docs/release/store-upload-runbook.md)
- Release-Ablauf: [docs/release/app-release-workflow.md](docs/release/app-release-workflow.md)
- Backend-Deploy/Rollback: [docs/deployment.md](docs/deployment.md)
- Go/No-Go: [docs/release-checklist.md](docs/release-checklist.md)
- Console-Werte/Review: [docs/release/store-console-submission-worksheet.md](docs/release/store-console-submission-worksheet.md)

Ein erfolgreicher lokaler Build autorisiert keinen Upload, Deploy oder öffentlichen Rollout. Vor
`1.0.5` müssen mindestens Archive/AAB, Signaturen, Tests, Store-Metadaten, Screenshots,
Datenschutzangaben und Device-Smokes neu belegt werden.

## 8. Secrets und Zugangsdaten

- `.env.example` und `keystore.properties.example` enthalten ausschließlich Namen/Platzhalter.
- Android Keystore, App Store Connect `.p8`, Play-Service-Account, Stripe/Shopify-/SMTP-/AI-/Social-
  und Workflow-Secrets bleiben außerhalb von Git.
- Firebase Client-Konfigurationsdateien identifizieren das Projekt, sind aber kein Ersatz für
  serverseitige IAM-, Rules-, App-Check- und Secret-Manager-Sicherheit.
- Bei Betreiberwechsel alle Credentials im Ziel neu ausstellen und alte Werte nach Abnahme widerrufen.

## 9. Bekannte Risiken und offene Abnahmen

- `1.0.5` ist noch kein Store-Build und kein öffentlicher Release.
- AGP 9.1 meldet die bestehende Kotlin-Android-/KMP-Konfiguration als vor AGP 10 zu migrieren
  (`android.builtInKotlin`/`android.newDsl` und neues KMP-Android-Plugin); aktuell ist dies eine
  Warnung und kein Buildfehler.
- `npm audit` unter Node `22.23.2` meldet im unveränderten Lockfile 70 Produktions-Advisories
  (62 moderat, 8 hoch, 0 kritisch) und insgesamt inklusive Dev-Tools 85 (70 moderat, 14 hoch,
  1 kritisch). Direkte Pakete sind innerhalb der deklarierten Ranges aktuell; eine automatische
  Behebung würde jedoch den Genkit-/Firebase-/OpenTelemetry-Baum breit aktualisieren und gehört in
  einen getrennten, vollständig getesteten Dependency-Upgrade-Zyklus.
- Öffentlicher Google-Play-Status muss in der Console geklärt werden.
- Server-AI, Functions und Wachstum können einen kostenpflichtigen Firebase-/Google-Cloud-Billing-
  Plan erfordern; Budget- und Quotensteuerung vor Rollout testen.
- Store-Produkte, Subscription Restore, Stripe/Shopify und Webhooks benötigen reale Sandbox-/Provider-Smokes.
- Musik-, Video-, Marken-, Merch-, Bild- und Fontrechte müssen bei externer Übergabe belegt werden.
- Rechts- und Datenschutzunterlagen sind technische Arbeitsgrundlagen, keine anwaltliche Freigabe.

## 10. Käufer-/Betreiberübergabe

Für externe Abnehmer sind [docs/buyer/README.md](docs/buyer/README.md) und
[docs/buyer/transfer-checklist.md](docs/buyer/transfer-checklist.md) verbindliche Einstiegspunkte.
Eine vollständige Übergabe umfasst Code, Rechtekette, Stores, Firebase/Cloud, Domains, Secrets,
Payments, Daten/Backups, Support, Monitoring und eine beobachtete Cutover-Phase.
