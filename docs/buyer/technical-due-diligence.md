# Technische Due Diligence

Stand: 10. August 2026
Repository-Candidate: `1.0.5` (`iOS 10053`, `Android 10046`)
Öffentlicher Apple-Stand: `1.0.4`

## 1. Systembild

```mermaid
flowchart LR
    IOS["iOS / iPadOS\nSwiftUI"] --> AUTH["Firebase Auth"]
    AND["Android\nJetpack Compose"] --> AUTH
    KMP["Kotlin Multiplatform\nModelle und Domain-Helfer"] --> AND
    KMP -. selektiv .-> IOS
    IOS --> FS["Cloud Firestore"]
    AND --> FS
    IOS --> FN["Cloud Functions Gen 2"]
    AND --> FN
    IOS --> ST["Cloud Storage"]
    AND --> ST
    APPC["App Check"] --> FN
    APPC --> FS
    FN --> AI["Gemini / Genkit"]
    FN --> PAY["Apple / Google / Stripe"]
    FN --> SHOP["Shopify"]
    FN --> EXT["SMTP / Social / Workflow-Provider"]
    HOST["Firebase Hosting\nLegal und Support"] --> IOS
    HOST --> AND
```

Privilegierte Zustandsänderungen liegen in Cloud Functions und Security Rules. UI-Sichtbarkeit ist
keine Sicherheitsgrenze. Externe Provider sind optionale oder funktionsspezifische Abhängigkeiten;
ihre Nichtverfügbarkeit muss als begrenzter Zustand und nicht als stiller Erfolg erscheinen.

## 2. Repository und Umfang

| Kennzahl | Stand 2026-08-10 |
| --- | ---: |
| Git-getrackte Dateien | 874 |
| Getrackte Dateigröße | ca. 145 MB |
| Produkt-/Skriptcode | ca. 164.600 Zeilen |
| iOS Swift | ca. 69.000 Zeilen |
| Android Kotlin/KTS | ca. 67.500 Zeilen |
| Shared KMP | ca. 1.500 Zeilen |
| Functions/Backend | ca. 27.700 Zeilen |
| Cloud-Function-Exports | 66 |
| Commits | 524 vor diesem Dokumentationsstand |
| Historie | seit 24.03.2026; 44 sichtbare aktive Commit-Tage |

Zeilenzahlen sind Größenindikatoren, kein Qualitäts- oder Wertnachweis. Generierte Build-Verzeichnisse
und `node_modules` sind nicht Teil der Zählbasis.

## 3. Framework- und Versionsmatrix

### Apple-Client

| Kategorie | Framework/Version | Verwendung |
| --- | --- | --- |
| Sprache/UI | Swift-Sprachmodus `5.0`, SwiftUI | native Oberfläche und Navigation |
| Plattform | Deployment Target iOS `18.5` | iPhone/iPad-Basis des Projekts |
| Apple SDKs | Foundation, UIKit, Combine | Laufzeit, Plattformintegration, Zustände |
| Medien | AVFoundation, AVKit, WebKit | Intro, Media und YouTube-Einbettung/Fallback |
| Auth/Sicherheit | AuthenticationServices, Security, CryptoKit | Sign in with Apple, Keychain und Kryptografie |
| Commerce | StoreKit | Apple-Käufe, Restore und Subscription-Kontext |
| System | UserNotifications, PhotosUI, UniformTypeIdentifiers, Network, MessageUI, ImageIO, CoreText | Push, Picker, Dateien, Netzwerk, Support und Rendering |
| Firebase | Firebase iOS SDK `12.12.0` | Core, Auth, Firestore, Database, Storage, Functions, AI, Remote Config, App Check, Messaging, Crashlytics; Analytics wird im Client verwendet |
| Google Auth | Google Sign-In `8.0.0` | Google-Anmeldung |
| Build/Abhängigkeiten | Xcode-Projekt + Swift Package Manager, `Package.resolved` | reproduzierbare Paket-Pins |

Lokale Referenzumgebung am Dokumentationsstand: Xcode `26.6`, Apple Swift `6.3.3`; der Projekt-
Sprachmodus bleibt Swift `5.0`. Ob ein Käufer ältere Xcode-Versionen unterstützen will, ist separat
zu validieren.

### Android-Client

| Kategorie | Framework/Version | Verwendung |
| --- | --- | --- |
| Sprache/Build | Kotlin `2.3.20`, Android Gradle Plugin `9.1.1`, Gradle Wrapper `9.3.1` | App- und KMP-Build |
| Java-Ziel | JVM/Java `17` | Compile- und Kotlin-Target; CI nutzt Temurin 17 |
| Plattform | `minSdk 26`, `compileSdk 36`, `targetSdk 36` | Android-Kompatibilität |
| UI | Jetpack Compose BOM `2026.02.01`, Material 3, adaptive navigation | native UI und responsive Navigation |
| AndroidX | Core KTX `1.17.0`, Activity Compose `1.10.1`, Lifecycle `2.9.4`, Navigation `2.9.4` | Plattform- und Zustandsintegration |
| Medien | Media3 ExoPlayer/UI `1.8.0` | Medienwiedergabe |
| Bilder | Coil `3.3.0` + OkHttp-Netzwerkmodul | Bild- und Thumbnail-Laden |
| Firebase | Firebase BOM `34.11.0` | Auth, App Check/Play Integrity, AI, Analytics, Crashlytics, Config, Firestore, Functions, Messaging, Storage |
| Auth | Google Play Services Auth `21.3.0` | Google-Anmeldung |
| Commerce | Google Play Billing KTX `8.3.0` | Android-Käufe/Subscriptions |
| Async/Daten | Coroutines Play Services `1.10.2`, Serialization JSON `1.9.0` | Tasks und Datenverträge |
| Qualität | Detekt `2.0.0-alpha.2`, JUnit `4.13.2`, AndroidX Test/Espresso/Compose Test | statische und automatisierte Prüfung |

### Gemeinsames KMP-Modul

Kotlin Multiplatform erzeugt Android-, iOS-x64-, iOS-arm64- und iOS-Simulator-arm64-Ziele. Der
statische Frameworkname ist `Shared`. Direkte Common-Abhängigkeiten sind Coroutines `1.10.2` und
Serialization JSON `1.9.0`. Das Modul teilt ausgewählte Modelle und Domänenhelfer; die nativen UIs
und der Großteil der Services bleiben absichtlich plattformspezifisch.

### Backend und Betrieb

| Kategorie | Framework/Version | Verwendung |
| --- | --- | --- |
| Laufzeit | Node.js `22` | Cloud-Functions-Engine |
| Firebase | `firebase-functions 7.2.5`, `firebase-admin 13.9.0` | Callables, HTTP, Trigger, Scheduler, Admin-Zugriff |
| AI | Genkit `1.33.0`, `@genkit-ai/firebase 1.33.0`, `@genkit-ai/google-genai 1.33.0` | serverseitige Visual-/Agent-/AI-Flows |
| Apple Billing | App Store Server Library `3.x` | Subscription-Verifikation und Sync |
| E-Mail | Nodemailer `9.0.3` | transaktionale Benachrichtigungen |
| Tests/CLI | Firebase JS SDK `11.10.0`, Rules Unit Testing `4.x`, Firebase Tools `15.15.0` | Emulator- und Deployment-Werkzeuge |
| Release | Fastlane, Xcodebuild, Gradle, GitHub Actions | Store-Artefakte und Quality Gates |

Direkte Versionen stehen in `Package.resolved`, `build.gradle.kts`,
`androidApp/build.gradle.kts`, `shared/build.gradle.kts`, `functions/package.json` und
`functions/package-lock.json`. Die Lockfiles sind die Quelle für transitive Paketversionen; diese
Liste behauptet nicht, jede transitive Bibliothek einzeln zu inventarisieren.

## 4. Funktionsarchitektur

### Auth und Rollen

- Firebase Auth mit E-Mail sowie Apple-/Google-Pfaden
- Rollen `owner`, `admin`, `subadmin`, `user`
- Custom Claims plus kanonische User-Dokumente
- explizite Terms-/Privacy- und optionale AI-Datenfreigabe
- serverseitige Bootstrap-, Claim-Sync- und Account-Löschfunktionen

### Medien

- Music-Katalog in `artistPages`, mit sechs kanonischen Artists und Alias-Normalisierung
- Videos in `videographyHub` plus `videographyHubMeta`
- Videoeinträge referenzieren YouTube; kein Admin-Upload der YouTube-Videodatei
- gebündeltes Introvideo in beiden Clients, getrennt vom Firebase-Video-Hub
- Media-Thumbnail und Playback benötigen Netzwerk und die Verfügbarkeit des externen Videos

### Produktivität und Automation

- user-scoped Tasks, Notes, Reminders, Goals, Habits, Mood Logs und Memory Profile
- FCM/APNs-Token und fällige Reminder-Verarbeitung
- HTTP-/Webhook-Pfade für Reminder, Tasks, Notes und Founder Briefing
- optionale Activepieces-/n8n-Konfiguration und Callback-Schutz durch Secrets

### AI

- Text-Bot über Firebase AI Logic/Gemini, abhängig von Einwilligung und Laufzeitkonfiguration
- serverseitige Visual- und Agent-Funktionen über Cloud Functions/Genkit
- Nutzungsautorisierung, Kostenabgleich, Quoten, Membership und Budget-Lockdown
- Owner-Dashboards, FAQ-Review, Trends, Experimente und Lifecycle-Auswertung
- optionale Manus-, Social- und Workflow-Anreicherung; Providerzugänge sind nicht Teil des Codes

### Commerce und Membership

- Shopify-Katalog-/Collection-Sync
- Orders und gehostete Stripe-Checkout-/Webhook-Pfade
- Apple-/Google-Subscription-Sync und optionaler RevenueCat-Ingest
- Restore-, Entitlement-, Membership- und Operations-Flows
- Livebetrieb setzt korrekte Produkte, Webhooks, Verträge, Steuern und Remote Config voraus

## 5. Daten- und Sicherheitsmodell

Wesentliche Firestore-Flächen sind `users`, `userProfiles`, `artistPages`, `videographyHub`,
`merchandise`, `orders`, `appConfig`, `adminConfig`, `system/runtimeConfig`, `aiUsageEvents`,
`aiMembershipEvents`, `uploadSlots` und user-scoped Subcollections.

Schutzschichten:

- Firebase Authentication und serverseitige Rollen-/Claim-Prüfung
- Firestore- und Storage-Rules mit deny-by-default-Fallback
- App Check; iOS über Apple-App-Attest/DeviceCheck-Kontext, Android über Play Integrity
- callable/HTTP-spezifische Auth-, App-Check-, Idempotenz- und Secret-Prüfungen
- Upload Slots, MIME-/Größen-/Pfadgrenzen und Runtime-Schalter
- `system/runtimeConfig` für Lockdown, Registrierung, Uploads, User Writes und Budgetreaktion
- Secret Manager/CI-Secret-Store statt produktiver Werte im Repository
- Crashlytics/Analytics für technische Signale, vorbehaltlich Datenschutz- und Consent-Konfiguration

Bekannte Prüfpflichten:

- externe Security- und Datenschutzprüfung vor einer Akquisition mit hohem Schutzbedarf
- produktive IAM-Rollen, Service Accounts, Secret-Versionen, Logs und Backups außerhalb von Git
- App-Privacy/Data-Safety-Angaben gegen den tatsächlich aktivierten SDK- und Providerumfang
- Aufbewahrung, Löschung, Export und AVV/DPA für personenbezogene und AI-verarbeitete Daten

## 6. CI, Tests und Release

GitHub Actions erkennt Änderungen nach Shared, Android, iOS und Functions. Die Gates umfassen:

- `:shared:allTests`
- Android Lint, Detekt, Debug-/AndroidTest-Kotlin-Compile und Shared-Metadata-Compile
- generischen iOS-Simulator-Build ohne Signing
- Functions-Syntax, Node-Tests und Firestore-/Storage-Emulator-Tests
- zusammenfassendes CI-Gate für Pull Requests/Main

Zusätzliche lokale Werkzeuge prüfen Release-Identität, Lokalisierung, Branding, Screenshots,
Subscription-Review-Konfiguration und signierte Android-Artefakte. Fastlane kann AABs validieren
oder als Entwurf hochladen und vorhandene iOS-IPAs hochladen; Review und Veröffentlichung bleiben
separate, kontrollierte Schritte.

Letzte verifizierte Codeänderung vor dieser Dokumentation:

- Release Identity iOS `1.0.5 (10053)` / Android `1.0.5 (10046)`: erfolgreich
- Android `compileDebugKotlin` und Unit Tests: erfolgreich
- Functions Syntax und Node-Tests: 39/39 erfolgreich
- Dokumentlinks, Whitespace und `git diff --check`: erfolgreich
- iOS generischer Device-Debug-Build: für den Code vor dem reinen Identity-/Doku-Bump erfolgreich;
  frischer Post-Bump-Lauf wegen langem externem USB-I/O abgebrochen und vor Release zu wiederholen
- Firestore-/Storage-Rules: unverändert und zuvor grün; heutige Wiederholung konnte wegen eines
  nicht abgeschlossenen Emulator-Downloads nicht starten

Ein grüner lokaler Build ersetzt keinen Store-, Device-, Payment- oder Produktionssmoke.

## 7. Externe Systeme und Übertragungsrisiko

| System | Rolle | Käuferprüfung |
| --- | --- | --- |
| Apple Developer/App Store Connect | Signing, Distribution, Produkte, Auszahlungen | Team-/App-Transfer, Agreements, Zertifikate, IAP-Abhängigkeiten |
| Google Play Console | Android Signing, Test/Produktion, Billing | Kontotransfer, App Signing, Service Account, Track-Status |
| Firebase/Google Cloud | Daten, Auth, Functions, Hosting, AI, Secrets | IAM, Billing, Region, Quoten, Backups, Transfer/Re-Provisioning |
| Stripe | Checkout, Webhooks, Auszahlungen | Kontoeigentum, Webhook-Secrets, Steuer-/KYC-Daten |
| Shopify | Katalog und Merch | Store-Eigentum, Admin-App, Produkte, Domains, Fulfillment |
| Google AI/Gemini/Genkit | Text/Visual/Agent | Billing, Modellverfügbarkeit, Regionen, DPA, Kostenlimits |
| SMTP | Order-/Support-Mail | Domain, SPF/DKIM/DMARC, Credential-Rotation |
| Social/YouTube/Spotify/TikTok/Meta | Links und optionale Anreicherung | API-Apps, Rechte, Tokens, Quoten, Review-Status |
| Activepieces/n8n/Manus | optionale Automation/Agent-Ausführung | Tenant, Webhooks, Secrets, Datenfluss und Kosten |

## 8. Technische Schulden und offene Risiken

- Android ist nicht öffentlich im Play Store belegt.
- Der aktuelle Gradle-Build warnt vor der AGP-10-Migration: Android built-in Kotlin und das neue
  KMP-Android-Library-Plugin sollten geplant eingeführt werden; aktuell blockiert dies AGP 9.1.1 nicht.
- Functions deklarieren Node 22. Die lokale Desktop-Hilfslaufzeit verwendete Node 24 und zeigte eine
  Engine-Warnung; CI und Produktion müssen weiter Node 22 verwenden.
- Breiter Funktionsumfang erhöht Regression, Support und Providerabhängigkeit.
- Viele Firebase-/AI-Funktionen können im Wachstum einen kostenpflichtigen Billing-Plan erfordern.
- Server- und Client-AI-Pfade müssen bezüglich Modellnamen, Kosten, Consent und Fallbacks synchron bleiben.
- StoreKit/Play-Billing benötigen vollständig konfigurierte Produkte und reale Sandbox-/Lizenztests.
- Historische Dokumente enthalten alte Buildnummern; der Release-Runbook-Kopf ist die aktuelle Quelle,
  historische Abschnitte bleiben Nachweise und dürfen nicht als aktueller Status gelesen werden.
- Einige Marken-/Display-Fonts und kreative Assets benötigen einen separat belegten Lizenz- oder
  Rechtepfad; das Repository enthält keinen vollständigen Rechtekettennachweis.
- Firebase-Konfigurationsdateien identifizieren das Projekt und gehören in mobile Apps; private
  Service-Account-Schlüssel und Provider-Secrets dürfen trotzdem nie in Git gelangen.
- Schlüsselpersonenrisiko bleibt relevant und sollte durch dokumentierten Betrieb, Pair-Handover,
  Monitoring und mindestens einen zweiten produktionsfähigen Maintainer reduziert werden.

## 9. Reproduktions- und Abnahmekommandos

```bash
./scripts/release_identity_check.sh
./scripts/ci_local_gate.sh
./gradlew :androidApp:compileDebugKotlin :androidApp:testDebugUnitTest
npm ci --prefix functions
npm test --prefix functions
xcodebuild -project "Skydown App.xcodeproj" \
  -scheme "Skydown App" \
  -configuration Debug \
  -destination "generic/platform=iOS" \
  CODE_SIGNING_ALLOWED=NO build
```

Für Release-Signing, Store-Upload, Backend-Deploy und Rollback gelten die Runbooks. Diese Aktionen
sind keine automatische Folge eines erfolgreichen Builds.
