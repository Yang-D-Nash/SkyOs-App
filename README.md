<p align="center">
  <img src="docs/assets/skyos-logo-original.png" alt="SKYDOWN" width="280" />
</p>

<h1 align="center">SKYDOWN</h1>

<p align="center">
  Filmproduktion, Musik, Merch und kreative Werkzeuge – als Website und native App.
</p>

<p align="center">
  <a href="https://apps.apple.com/de/app/skydown/id6761268946">App Store</a> ·
  <a href="https://www.skydown.de/">Website</a> ·
  <a href="https://www.skydown.de/support">Support</a> ·
  <a href="https://www.skydown.de/privacy">Datenschutz</a>
</p>

## Das Produkt

SKYDOWN verbindet eigene Filme, ZweiZwei-Musik, Merch und kreative Werkzeuge. Die Website führt
zu Portfolio, Leistungen und zur [Projektanfrage mit Preisrechner](https://www.skydown.de/anfrage). Die native App verbindet diese Inhalte mit Godai,
Chat, Aufgaben, Notizen und dem eigenen Shop. Die Plattformen teilen Datenverträge und
Gestaltungsregeln; sie werden nativ für iOS und Android umgesetzt.

**SKYDOWN** ist der Produktname. Bestehende Store-IDs und technische Verweise bleiben erhalten.

## Markenarchitektur

| Name | Rolle |
| --- | --- |
| **SKYDOWN** | Dachmarke für Website, App, Produktion und Merch |
| **ZweiZwei** | Musikbereich mit kuratierten Releases und Artist-Seiten |
| **Yang Movies** | Film- und Produktionscredits, wo dem konkreten Werk zugeordnet |
| **Skydown x 22 / 22kydwn / SkyOS** | Historische Namen oder bestehende technische Kennungen; keine alternativen aktuellen Produktnamen |

## Kernfunktionen

- Godai und Agent-Workflows mit ausdrücklicher Datenfreigabe
- Reminder mit Push-Benachrichtigungen, Tasks und Notes
- kuratierte Musik mit direkten Artist-Seiten und externen Profilen
- kuratierte Filme und unverbindliche Anfragen für Produktion und Postproduktion
- Nutzerchat, Support und Benachrichtigungsverlauf
- Merch, Warenkorb, Bestellungen und gehostete Checkout-Pfade
- Mitgliedschafts-, Restore- und Account-Funktionen
- sichtbare Datenschutz-, Support- und Löschpfade

## Aktueller Entwicklungsstand

Der [Projektstand](docs/README.md) verbindet App, Website, Backend und offene Freigaben.
Die [SKYDOWN-Matrix](docs/skydown-platform-sync.md) dokumentiert den lokalen Abgleich und die Gerätefälle.
Der [Angebotsbetrieb](docs/skydown-angebotsbetrieb.md) dokumentiert die 15 öffentlichen Videopakete
und den Produktionsstandard. Die [Gateway-Doku](ops/ai-gateway/README.md) beschreibt den vorgesehenen
KI-Betrieb; sie ist kein Nachweis eines aktiven Modells oder Providers.

Die Projektdateien setzen auf beiden Plattformen **1.1.0 (10062)**. Der separate [Apple-Kandidat 1.1.1 (10063)](docs/release/store-build-admission.md) ist kein neuer Standardwert.
Das ist keine Aussage über den aktuell öffentlich erhältlichen Storebuild: Die Store-Konsolen
wurden für diesen Dokumentationsstand nicht erneut geprüft. Git-Sicherung, Installation,
Serverbereitstellung und Storeveröffentlichung sind getrennte Freigaben.

Die App verbindet ZweiZwei, Künstlerprofile, Filme, Studio, Merch, Chat und Godai.
Der lokale Filmstreifen führt zu den Projektseiten; Track, Videoauswahl und Filter
bleiben beim Rückweg erhalten. Leistungen und Merch trennen Orientierungs-, Artikel-
und Checkoutpreise. Chat und Godai unterscheiden Entwurf, unbestätigten Versuch
und bestätigten Verlauf. Diese Änderungen sind noch kein veröffentlichter Kandidat.

Die fachlichen Abläufe werden für SwiftUI und Compose gemeinsam spezifiziert und nativ
umgesetzt. Eine vollständige visuelle oder funktionale 1:1-Abnahme wird nicht behauptet.
Datierte Prüfberichte belegen nur den jeweils geprüften Stand. Für die nächste Freigabe gilt die
[Store-Checkliste](docs/release/skydown-next-store-refresh.md).

Der Video-Hub nimmt im Admin-Bereich ausschließlich YouTube-Links entgegen. Admins können Einträge
anlegen, prüfen, bearbeiten, veröffentlichen oder verbergen, hervorheben und löschen. Videodateien
werden dafür nicht in Firebase Storage hochgeladen. Das Introvideo bleibt als gebündeltes App-Asset
verfügbar und kann geschlossen oder erneut geöffnet werden.

Android wird aus demselben Repository gepflegt. Der [Website-Einstieg zur geschlossenen Android-Beta](https://www.skydown.de/#app)
führt erst zur Testergruppe und dann zum Play-Test. Das ist keine öffentliche Google-Play-Produktion.

## Technik

| Ebene | Grundlage |
| --- | --- |
| Apple | Swift/SwiftUI, StoreKit, AuthenticationServices, AVKit/WebKit, Firebase iOS SDK `12.12.0`, Google Sign-In `8.0.0`; Deployment Target iOS `18.5` |
| Android | AGP `9.1.1`, Kotlin `2.3.20`, Jetpack Compose BOM `2026.02.01`, Media3 `1.8.0`, Play Billing `8.3.0`, Firebase BOM `34.11.0`; minSdk `26`, target/compileSdk `37` |
| Gemeinsam | Kotlin Multiplatform mit Coroutines `1.10.2` und Serialization `1.9.0` |
| Backend | Firebase Auth, Firestore, Storage, Hosting, App Check, Remote Config, Messaging und Cloud Functions Gen 2 auf Node.js `22` |
| KI und Integrationen | Firebase AI Logic/Gemini, Genkit `1.33.0`, serverseitige Visual-/Agent-Flows, Stripe, Apple/Google Subscription-Sync und optionale Workflow-/Social-Provider. Eigener Firebase-Katalog, manuelle PODpartner-Abwicklung; Shopify ist keine aktive Shopgrundlage |
| Qualität und Release | XCTest/XCUITest, JUnit/Compose Tests, Detekt, Android Lint, Firebase Emulator Rules Tests, GitHub Actions und Fastlane |

Im privaten Repository liegen unter `docs/buyer/` das Käufer-/Interessentenpaket, die technische
Due Diligence und die Transfer-Checkliste. `docs/README.md` führt zusätzlich zu Nutzer-, Admin-,
Compliance- und Release-Unterlagen.

## Dokumentation und lokale Prüfung

- [Entwicklungseinstieg und Übergabe](CONTRIBUTING.md)
- [Zehn App-Sprachen: Abnahmekriterien](docs/localization-roadmap.md) und [aktuelles Ressourcenaudit](docs/localization-audit.md)
- [Sicherheitsmeldungen](SECURITY.md)
- [Aktueller Plattformabgleich und offene Prüfungen](docs/skydown-platform-sync.md)
- [Gesamtstand vom 01.11.2026 (historisch)](docs/project-status-2026-11-01.md)
- [Dokumentationsindex nach Zielgruppe](docs/README.md)
- [Nutzeranleitung](docs/USER_GUIDE.md), [Leistungen und Preise](docs/skydown-leistungen-und-preise.md) und [Product Owner](docs/product-owner.md)
- [Handbuchindex](docs/handbooks/README.md) für gepflegte Markdown-Quellen und datierte PDF-Ausgaben
- [Architektur](docs/architecture.md), [Modulgrenzen](docs/module-boundaries.md) und [CI](docs/ci.md)

```bash
# Keine Tests, Paketinstallation, Modellaufrufe oder Cloudänderung:
./scripts/ci_local_gate.sh --static-only
```

Dies prüft Quelltextgrenzen, Syntax und Ressourcen, nicht das Verhalten eines laufenden Systems.
Die übrigen Gate-Modi können Tests und Installationsschritte ausführen und müssen bewusst gewählt
werden. GitHub Actions und dessen Abrechnung sind von lokalen Prüfungen getrennt; für den privaten
Repo dürfen keine kostenpflichtigen Optionen stillschweigend aktiviert werden.

Der Quellcode ist nicht öffentlich lizenziert. Repository, Dokumentation, produktive
Konfigurationen und interne Betriebsdaten bleiben privat. Öffentliche Produktinformationen werden
ausschließlich über die Store-Präsenzen und die offiziellen Website-, Support- und Rechtsseiten
bereitgestellt.

## Datenschutz und Sicherheit

Konten, Rollen, Uploads, Käufe und privilegierte Aktionen werden nicht allein durch UI-Zustände
geschützt. Serverseitige Prüfungen, Firebase Security Rules, App Check und klar getrennte
Owner-/Admin-Rechte bilden die technische Vertrauensgrenze.

KI-Funktionen bleiben für ein Konto deaktiviert, bis die entsprechende Datenfreigabe aktiv gewählt
wurde. Welche externen Dienste Daten für eine ausgewählte Funktion verarbeiten können, wird in der
[Datenschutzerklärung](https://www.skydown.de/privacy) erläutert.

## Support

Fehlermeldungen sollten Plattform, App-Version, Gerät und möglichst klare Reproduktionsschritte
enthalten. Screenshots sind hilfreich, dürfen aber keine Passwörter, Tokens oder privaten Inhalte
anderer Personen zeigen.

- E-Mail: [skydownent@gmail.com](mailto:skydownent@gmail.com)
- Support: [skydown.de/support](https://www.skydown.de/support)

## Gewerblicher Anbieter

Die aktuellen öffentlichen Anbieter- und Kontaktangaben stehen im
[Impressum auf skydown.de](https://www.skydown.de/imprint); diese Projektübersicht führt keine zweite Fassung.

## Lizenz

SKYDOWN ist Closed Source. Quellcode, Assets, Dokumentation, Marken und
Betriebsartefakte dürfen ohne ausdrückliche schriftliche Zustimmung nicht vervielfältigt,
verändert, weitergegeben oder kommerziell verwendet werden.
