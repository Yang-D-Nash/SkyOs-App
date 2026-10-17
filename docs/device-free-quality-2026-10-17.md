# Gerätefreier Qualitätsdurchgang — 17.10.2026

Dieser Durchgang ist eine Quelltext-/Buildprüfung mit gezielten Reparaturen, keine vollständige
Funktions-, Sicherheits- oder Release-Abnahme. Keine Installation, Cloudmutation, Bestellung,
Zahlung, Mailversendung oder Store-Aktion ausgeführt. Funktionale Tests bleiben entsprechend
Betreiberentscheidung ungestartet.

## Verifizierter Stand

| Prüfung | Ergebnis / Beleg |
| --- | --- |
| Signierter iOS-Debugbuild nach sämtlichen Swift-Änderungen | Erfolgreich, `/tmp/skyos-device-free-quality-handoff-build-20261017.log` |
| Android und Shared Kotlin | `:androidApp:compileDebugKotlin --offline` erfolgreich, `/tmp/skyos-android-quality-20261017.log`; kein APK-/Release-Nachweis |
| Sechs bestehende Modul-/UI-Grenzen | Lokal erfolgreich: AI, Android-Fulfillment, Founder-Briefing, Settings, Screens, Shop |
| Backend | 39 produktive JS-Module ausschließlich geparst; keine Handler ausgeführt |
| Lokalisierungen / Privacy-Manifest | Zehn `Localizable.strings` und `PrivacyInfo.xcprivacy` syntaktisch gültig; keine Aussage über Übersetzungsvollständigkeit |
| Brand-Microcopy-Guard | Erfolgreich; keine vollständige sprachliche Prüfung aller Screens |
| Öffentliche Remote-IAP-Konfiguration | Lesender Preflight erfolgreich; gelesene Konfiguration `updateTime: 2026-06-06T22:28:11.304700Z` |
| Git-Whitespace | Lokal geprüft |

IAP-Preflight belegt nur die erwarteten Produktkennungen/Flags im öffentlichen Konfigurations-
dokument, nicht Kauf, Restore, Entitlements, Apple-Verträge oder aktuellen Reviewstatus.
Android nutzt temporär die Java-Laufzeit aus Android Studio; am System wurde nichts installiert.

## Reparaturen: Warenkorb und Checkout-Rückkehr

- Rückkehrereignisse werden mit dem aktuell gestarteten Checkout und dem aktuellen Konto
  korreliert. Mindestens Bestell- oder Session-ID muss vorhanden sein; jede mitgelieferte ID
  muss passen. Fremde/alte Ereignisse werden ignoriert und konsumiert.
- URL-Parser lehnt doppelte Identitätsparameter, überlange IDs und unerwartete Authority-/Pfad-
  Angaben ab. Das ist **keine kryptografische Authentifizierung** und kein Zahlungsnachweis.
- Rückkehr vom Checkout wird als Information dargestellt, nicht als bestätigte Zahlung.
  Finanzielle Zustände werden weiterhin ausschließlich vom Backend verifiziert.
- Nach Abbruch kann eine frühere Auswahl mit inzwischen hinzugefügten Artikeln lokal
  wiederhergestellt werden. Mengen-/Preis-/Variantenkonflikte ändern keine der beiden Auswahlen.
  Eine eigene Recovery-Karte erlaubt den erneuten Versuch nach Korrektur des aktuellen Warenkorbs.
- Nicht aufgelöste Recovery-Konflikte blockieren erneutes Absenden/Checkout, damit diese
  gespeicherte Auswahl nicht durch den nächsten Start überschrieben wird.
- Mengenänderungen adressieren die tatsächliche Zeilen-ID und begrenzen Recheneingaben.

**Grenzen:** Recovery bleibt im Arbeitsspeicher; App-Neustart, Browser-Schließen ohne Rücklink,
persistente Mehrfach-Checkout-Sessions und ein vollständiger serververifizierter Resume-Flow
sind weiterhin offen. Eine Rückkehr stellt keine Stornierung beim Provider dar. Korrelation
allein verhindert keine gefälschten Links mit bereits bekannten passenden IDs. Es wird dadurch
aber kein Server-Zahlungsstatus gesetzt.

## Reparaturen: Produktauswahl und echte Bestätigung

- Farben werden aus dem gesamten hinterlegten Variantenbestand angezeigt, nicht nur aus der
  bisher ausgewählten Größe. Größen sind anschließend nach Farbe gefiltert.
- Größe muss ausdrücklich gewählt werden. Existiert sie nach Farbwechsel nicht mehr, wird die
  Auswahl geleert, statt unbemerkt eine andere Größe zu übernehmen. Verkaufs-/Archiv-/Preis-
  Prüfungen bleiben bestehen; nicht vorhandene Colorways werden nicht erfunden.
- `CartViewModel.addItem` meldet echten lokalen Erfolg/Misserfolg zurück. Die Bestätigung zeigt
  Erfolg erst **nach** einer erfolgreichen Mutation, ohne vorgeschaltete künstliche Wartezeiten.
  Ein abgewiesenes Mengenlimit oder eine in der Ansicht bereits gesperrte Auswahl löst dadurch
  keine Erfolgsmeldung mehr aus. Neue Server-Katalogänderungen sind damit nicht live verifiziert.
- „In den Warenkorb“/„Auswahl prüfen“ ersetzen missverständliche Bestellbeschriftungen in DE/EN.
- Bestätigungs-Sheet und Checkout-Leiste sind eigenständige Präsentationskomponenten.
  Bestätigung ist scrollbar und auf große Darstellung erweiterbar; Aktionsgruppen/Leiste stapeln
  bei Accessibility-Schriftgrößen. Hinweise werden nicht mehr auf zwei Zeilen abgeschnitten.
- Die UI-Test-Fixture verwendet den eigenen manuellen Katalog statt einer Shopify-Importquelle.
  Es wurden keine Testläufe ausgeführt und keine Live-Katalogeinträge angefasst.

Quelltextumfang: `CartView.swift` jetzt 1.786 Zeilen, `MerchandiseDetailView.swift` 1.021 Zeilen
(vor diesem Durchgang 1.215). Die verbleibenden großen Dateien sind weiterhin Migrationsarbeit.

## Wiederholbare lokale/CI-Prüfung

```sh
node scripts/check_device_free_quality.mjs
```

Der neue Einstieg führt vorhandene statische Guards, vollständiges produktives Backend-
Syntaxparsing und auf macOS die Plist-/Strings-Prüfung aus. Ohne macOS wird Letzteres ausdrücklich
als nicht geprüft gemeldet. Keine Funktionstests, Netzwerkzugriffe, Installationen oder Deploys.
Die Hygiene-CI nutzt denselben Einstieg; bestehende funktionale Testjobs wurden nicht entfernt.
Dieser Sicherungscommit überspringt CI bewusst (`[skip ci]`); kein erfolgreicher CI-Lauf behauptet.

## Nüchterne Bestandsaufnahme und Release-Lücken

| Bereich | Aussage aus diesem Durchgang |
| --- | --- |
| Home / Musik / Artist-Katalog | Vorige Verbesserungen kompilieren integriert; keine neue visuelle Abnahme |
| Settings / Profil / AI | Gezielte statische Guards erfolgreich; keine umfassende Rollen-/Privacy-/Kostenverifikation |
| Nutzer-zu-Nutzer-Chat | Im durchsuchten iOS-/Android-/Rules-/Functions-Code kein eigenständiger Nutzerchat mit Nachrichten/Blockieren/Melden gefunden; KI-Chat ist kein Ersatz |
| Shopify | Quelltext-Endpunkte `syncShopifyMerch`/`listShopifyCollections` sind bereits Owner-geschützte Ablehnungs-Stubs; Legacy-Schema/Migrationen bleiben aus Kompatibilitätsgründen erhalten |
| Benachrichtigungen | Kunden-/Owner-Benachrichtigungshandler sind im Quelltext verdrahtet; tatsächliche Cloudbereitstellung, SMTP und Zustellung hier nicht verifiziert |
| Rechnungen | Rechnungs-/Outbox-Entwürfe nicht im Einstieg verdrahtet; steuerliche Betreiberangaben weiterhin Voraussetzung. Keine Rechnung erzeugt |
| Firestore-Regeln | Frühere Videokatalog-Korrektur weiterhin separater Prüf-/Rolloutpunkt; kein Rules-Deploy in diesem Durchgang |
| Skalierung / Parität | Vollständige serverseitige Katalogpagination, appweiter Player-Koordinator und Android-Parität neuer iOS-Flows offen |

### Noch ohne physisches Gerät zu erledigen

- Persistente und serververifizierte Checkout-Wiederaufnahme, einschließlich Browserabbruch ohne Rücklink.
- Nutzerchat als eigenes Produkt-/Sicherheitsmodul implementieren, inklusive Zugriff, Meldung,
  Blockierung, Löschung und Kostenkontrolle; nicht als bereits vorhandene Funktion darstellen.
- Weitere große Roots schrittweise zerlegen: Settings derzeit 5.872, Artist-Seite 1.868 Zeilen.
- Rules-/Funktions- und Zahlungs-Sandboxprüfungen nach erneuter ausdrücklicher Testfreigabe.
- Gezielter Rules-/Backendrollout erst separat freigegeben; neue Store-Buildkennung/Archiv/Upload
  sind noch keine ausgeführten Schritte. Bereits eingereichten Build nicht verändert.
- Rechnungsfelder mit echten Betreiberangaben vervollständigen; keine Angaben erfinden.

### Betreiber-/Geräteabnahme

Farben/Größen/Anzahl, Fehler beim Hinzufügen, Checkoutabbruch mit neuem Warenkorb, passende/fremde
Rückkehrlinks, reale Payment-/Mailzustände, Medienwechsel, große Schrift, VoiceOver, Hell/Dunkel,
Reduce Motion/Transparency und die vollständigen Rückwege prüfen. Kompilierung ersetzt das nicht.
