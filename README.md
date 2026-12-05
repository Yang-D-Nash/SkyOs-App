<p align="center">
  <img src="docs/assets/skyos-logo-original.png" alt="22kydwn Logo" width="280" />
</p>

<h1 align="center">Skydown x 22 · 22kydwn</h1>

<p align="center">
  Eine native Creator-App für KI, Produktivität, kuratierte Medien und Commerce.
</p>

<p align="center">
  <a href="https://apps.apple.com/de/app/skydown-x-22/id6761268946">App Store</a> ·
  <a href="https://skydown-a6add.web.app">Website</a> ·
  <a href="https://skydown-a6add.web.app/support">Support</a> ·
  <a href="https://skydown-a6add.web.app/privacy">Datenschutz</a>
</p>

## Das Produkt

22kydwn führt Werkzeuge zusammen, die in kreativen Workflows oft getrennt sind: KI-Assistenz,
Reminder, Aufgaben, Notizen, Musik, Video, Merch, Mitgliedschaften und Account-Verwaltung. Die App
ist nativ für mobile Geräte entwickelt und setzt auf eine ruhige Oberfläche mit klaren Zuständen,
nachvollziehbaren Aktionen und direkt erreichbaren Support- und Rechtsinformationen.

Die App ist im Apple App Store unter dem bestehenden Namen **Skydown x 22** veröffentlicht. Innerhalb
des Produkts bleibt **22kydwn** die zentrale Plattformbezeichnung.

## Markenarchitektur

| Name | Rolle |
| --- | --- |
| **Skydown x 22** | Name der veröffentlichten App-Store-Präsenz und bestehender Merch-Auftritt |
| **22kydwn** | Plattform und Produktoberfläche innerhalb der App |
| **ZweiZwei** | Musikbereich mit kuratierten Releases und Artist-Seiten |
| **Skydown Entertainment** | Videobereich und visuelle Produktionen |
| **Skydown** | Betreiber-, Support- und kreativer Gesamtkontext |

## Kernfunktionen

- KI- und Agent-Workspaces mit transparenter Datenfreigabe
- Reminder mit Push-Benachrichtigungen, Tasks und Notes
- kuratierte Musik mit direkten Artist-Seiten und externen Profilen
- kuratierte Video-Inhalte unter Skydown Entertainment
- Merch, Warenkorb, Bestellungen und gehostete Checkout-Pfade
- Mitgliedschafts-, Restore- und Account-Funktionen
- sichtbare Datenschutz-, Support- und Löschpfade

## Aktueller Entwicklungsstand - 05.12.2026

Der aktuelle Arbeitsstand steht in der [Übergabe 07](docs/handoffs/2026-12-05-uebergabe-07.md); der KI-Betrieb weiter in der [Übergabe 06](docs/handoffs/2026-12-05-uebergabe-06.md).
Die KI-Funktionen laufen über ein eigenes Gateway ([`ops/ai-gateway/`](ops/ai-gateway/README.md)).

Die im Quellcode eingetragene Build-Identität ist auf beiden Plattformen **1.1.0 (10061)**.
Das ist keine Aussage über den aktuell öffentlich erhältlichen Storebuild: Die Store-Konsolen
wurden für diesen Dokumentationsstand nicht erneut geprüft. Git-Sicherung, Installation,
Serverbereitstellung und Storeveröffentlichung sind getrennte Freigaben.

Die Skydown-Welt verbindet einen kürzeren filmischen Einstieg mit Musik, Künstlern, Video,
Studio, eigenem Merch-Shop, Chat und KI. Die jüngsten lokalen Verbesserungen betreffen den
chatfokussierten KI-Bereich, die vereinfachten Einstellungen, den sichtbaren Studioeinstieg
und die Originalfoto-Ansicht mit 1- bis 4-fachem Zoom. Eine echte 3D-Produktansicht und
Gruppenchats sind damit nicht implementiert. Der Katalog ist datengetrieben; eine feste
Artist-Anzahl in dieser Datei wäre keine verlässliche Bestandsliste.

Die fachlichen Abläufe werden für SwiftUI und Compose gemeinsam spezifiziert und nativ
umgesetzt. Eine vollständige visuelle oder funktionale 1:1-Abnahme wird nicht behauptet.
Lokale Kompilierung und statische Prüfungen sind im [Hygienebericht](docs/preupdate-hygiene-2026-11-01.md)
belegt; offene Abnahme-, Übersetzungs- und Betriebsfragen stehen im
[aktuellen Gesamtstand](docs/project-status-2026-11-01.md).

Der Video-Hub nimmt im Admin-Bereich ausschließlich YouTube-Links entgegen. Admins können Einträge
anlegen, prüfen, bearbeiten, veröffentlichen oder verbergen, hervorheben und löschen. Videodateien
werden dafür nicht in Firebase Storage hochgeladen. Das Introvideo bleibt als gebündeltes App-Asset
verfügbar und kann geschlossen oder erneut geöffnet werden.

Android wird aus derselben Codebasis gepflegt. Ein öffentlicher Google-Play-Rollout wird erst als
verfügbar bezeichnet, wenn er tatsächlich im öffentlichen Track veröffentlicht ist.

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

- [Aktuelle Übergabe mit Stand und offenen Punkten](docs/handoffs/2026-12-05-uebergabe-07.md)
- [Gesamtstand vom 01.11.2026 (historisch)](docs/project-status-2026-11-01.md)
- [Dokumentationsindex nach Zielgruppe](docs/README.md)
- [Nutzeranleitung](docs/USER_GUIDE.md) und [Owner-Betrieb](docs/owner-admin.md)
- [Vier lesbare PDF-Handbücher](output/pdf/) für Nutzung, Betrieb, Technik und Kosten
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
[Datenschutzerklärung](https://skydown-a6add.web.app/privacy) erläutert.

## Support

Fehlermeldungen sollten Plattform, App-Version, Gerät und möglichst klare Reproduktionsschritte
enthalten. Screenshots sind hilfreich, dürfen aber keine Passwörter, Tokens oder privaten Inhalte
anderer Personen zeigen.

- E-Mail: [skydownent@gmail.com](mailto:skydownent@gmail.com)
- Support: [skydown-a6add.web.app/support](https://skydown-a6add.web.app/support)

## Gewerblicher Anbieter

**Nguyen Phuong Ngoc Anh**<br>
Außenauftritt: Yang D. Nash - Skydown<br>
Erich-Plate-Weg 44<br>
22419 Hamburg<br>
Deutschland<br>
[skydownent@gmail.com](mailto:skydownent@gmail.com)<br>
Telefon: [+49 173 1545312](tel:+491731545312)

Das vollständige Impressum ist unter
[skydown-a6add.web.app/imprint](https://skydown-a6add.web.app/imprint) erreichbar.

## Lizenz

Skydown x 22 / 22kydwn ist Closed Source. Quellcode, Assets, Dokumentation, Marken und
Betriebsartefakte dürfen ohne ausdrückliche schriftliche Zustimmung nicht vervielfältigt,
verändert, weitergegeben oder kommerziell verwendet werden.
