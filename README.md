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

## Aktueller Stand

Die App ist seit dem 17. Juni 2026 im Apple App Store verfügbar. Das nächste Wartungsupdate `1.0.2`
konzentriert sich auf korrekte Artist-Verlinkungen, konsistente Anbieterangaben, technische
Stabilität und Performance. Der vollständige Music-Katalog bleibt erhalten; lediglich der doppelte
Alias `Dangu61` wird mit `Dangu` zusammengeführt. Regressionstests sichern sowohl die Artist-Liste
als auch den mobilen Dangu-Link gegen falsche Ziele ab. Das bestehende Introvideo wird beim
normalen App-Start abgespielt und kann jederzeit geschlossen oder auf der Startfläche erneut geöffnet
werden.

Der Video-Hub nimmt im Admin-Bereich ausschließlich YouTube-Links entgegen. Videodateien werden
dort nicht mehr in Firebase Storage hochgeladen; auch die Startseite berücksichtigt nur verlinkte
YouTube-Videos.

Android wird aus derselben Codebasis gepflegt. Ein öffentlicher Google-Play-Rollout wird erst als
verfügbar bezeichnet, wenn er tatsächlich im öffentlichen Track veröffentlicht ist.

## Technik

| Ebene | Grundlage |
| --- | --- |
| Apple | Swift, SwiftUI, StoreKit, Firebase |
| Android | Kotlin, Jetpack Compose, Google Play Billing, Firebase |
| Gemeinsam | Kotlin Multiplatform für geteilte Domänenlogik |
| Backend | Firebase Auth, Firestore, Storage, Cloud Functions, Firebase AI Logic und App Check |
| Qualität | Unit-, Rules-, UI- und Release-Identity-Tests sowie GitHub Actions |

Der Quellcode ist nicht öffentlich lizenziert. Dieses README wird als transparente, öffentliche
Produktübersicht gespiegelt; Secrets, produktive Konfigurationen und interne Betriebsdaten bleiben
privat.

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
