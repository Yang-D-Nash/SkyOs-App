# Ausstehende Abokäufe und Wiederaufnahme — 06.11.2026

Folgeschritt: [Serverseitiger Google-RTDN-Abgleich](google-play-rtdn-preparation-2026-11-06.md) ist inzwischen lokal vorbereitet, standardmäßig deaktiviert und nicht ausgerollt. Die offene Betriebs-/Cloudabnahme unten bleibt erforderlich.

## Stand

Lokale Implementierung auf `main` auf der externen SSD. Keine Installation, kein Commit/Push, keine Actions, kein Server-/Rules-/Store-Rollout und keine echten Konten oder Käufe geändert. Build 10060 bleibt unverändert. Native Prüfbauten verwenden nur Kommandozeilen-Overrides 1.0.9/10061, keine Signierung und keinen Export.

Dieser Durchgang ergänzt [Jahresangebote und gemeinsame Kaufzulassung](annual-subscription-admission-2026-11-06.md). Deren Kaufreservierung bleibt erhalten; Wiederaufnahme ist **kein zweiter Kaufstart**.

## Für Nutzer

„Kaufstatus prüfen“ ist im KI-/Agent-Membership und den persönlichen Membership-Einstellungen beider Plattformen erreichbar. Navigation und Schließen der Kaufansicht beenden nicht den appweiten Wiederaufnahmepfad.

| Zustand | Bedeutung und nächster Schritt |
| --- | --- |
| Wird geprüft | Vorhandenen Vorgang/Storestatus lesen, keine neue Zahlung |
| Kein offener Kauf gefunden | Kein offener Start in diesem Prüfpfad; kein Beweis eines Free-Kontos und keine Abo-Kündigung |
| Bestätigung steht aus | Store meldet Pending; noch keine Freigabe, nicht erneut kaufen |
| Offenen Kauf weiter prüfen | Gesicherter Start ohne eindeutigen Abschluss; Status/ursprünglichen Store bzw. Support prüfen |
| Serverseitig bestätigt | Verifizierter Storebeleg ist abgeglichen; Kontostatus bleibt Zugangsquelle |
| Storekonto prüfen | Fremde, fehlende Legacy-Bindung, unbekanntes Produkt oder widersprüchlicher Befund; kein automatisches Umhängen |
| Gerade nicht verfügbar | Verbindungs-/Abgleichfehler; bisheriger Zugang unverändert, erneute Statusprüfung statt erneutem Bezahlen |

Neue Kaufbuttons bleiben gesperrt, solange kein geeigneter freier Prüfstand vorliegt. Die gemeinsame Serverreservierung prüft unmittelbar vor einem neuen Start zusätzlich den echten Serverstand; UI-Zustände vergeben keine Zahlungsfreigabe.

Auf iOS ist „Kaufstatus prüfen“ eine stille erneute Prüfung; „Käufe wiederherstellen“ darf zusätzlich `AppStore.sync()` und damit einen systemeigenen Dialog auslösen. Android fragt bei beiden Aktionen vorhandene Play-Käufe ab. Die Bedienabsicht ist gleich, der native Storemechanismus nicht künstlich identisch.

## Technischer Ablauf

### Android

`AiSubscriptionRecovery` hält pro Prozess eine zentrale Play-Verbindung und einen kontogebundenen Recovery-Store. Bot und Agent verwenden denselben Billingmanager und dieselbe Wiederaufnahmeinstanz. Das Schließen einer Bildschirm-Coordinatorinstanz beendet diese Verbindung nicht mehr.

Der persönliche Settings-Bereich bindet den gemeinsamen Stand über `SettingsMembershipControls` an. Der dort bisher nur zum Support führende Wiederherstellen-Button löst jetzt tatsächlich die Status-/Storeprüfung aus; Hilfe/Support bleiben getrennt erreichbar. Die Auslagerung hält die Android-Settingsroot mit 5.855 Zeilen unter dem unveränderten 5.880-Zeilen-Ratchet. Der native iOS-Store liegt bei 413 von höchstens 450 Zeilen; keine Grenze wurde zum Bestehen hochgesetzt.

`PurchasesUpdatedListener` signalisiert erfolgreiche Storemeldungen auch dann, wenn keine ursprüngliche Kauf-Continuation mehr wartet. Der Listener allein gewährt nichts: Recovery fragt den Store erneut ab. Pending-Belege werden weder zum Entitlementserver geschickt noch bestätigt. Erst Purchased mit konfiguriertem Produkt, nichtleerem Token und exakt passender Kontobindung gelangt in die bestehende serverseitige Play-Verifikation/Acknowledge-Kette.

`MainActivity.onResume()` stößt den Abgleich auch nach Neustart/Rückkehr an; `onPause()` unterbindet neue automatische Starts im Hintergrund. Im Vordergrund werden vorhandene Käufe erneut gelesen, auch bei kurzer Rückkehr. Ein bereits offener System-Kaufdialog verhindert nach Kontowechsel einen neuen lokalen Kaufstart, bevor dieser eine weitere Serverreservierung anlegt. Unbekannte SDK-Purchase-Zustände werden nicht als leere Kaufliste behandelt.

Parallele Verbindungsaufbauten sind durch Mutex zusammengeführt und mit 15 Sekunden begrenzt; der appweite Android-Recovery-Durchlauf hat ein 30-Sekunden-Timeout. Timeout ist kein Kaufabbruch und löscht keine Reservierung.

### iOS

`NativeAISubscriptionStore` besitzt denselben Zustands-/Kontextvertrag mit injiziertem Recovery-Service. `NativeAISubscriptionReceipts` übernimmt die StoreKit-Belegsammlung und die unveränderte deterministische App-Kontobindung. Es sammelt `Transaction.unfinished` **und** `currentEntitlements`, prüft lokale Verifikation/Produkt/Kontobindung und dedupliziert identische Belege. Der Server bewertet das signierte Bundle, nicht die Reihenfolge der lokalen Liste.

Authwechsel, geladene Konfiguration, Vordergrundrückkehr und `Transaction.updates` binden die erneute Prüfung an die aktuelle UID/Konfigurationsgeneration. Erst nach bestätigtem Serverabgleich werden geeignete Transaktionen beendet. Es gibt keinen neuen lokalen Entitlementgeber.

Ask-to-Buy/Pending liefert bei StoreKit nicht dieselbe abfragbare Pending-Belegliste wie Play. Nach Neustart kann ein gesicherter Start ohne Beleg deshalb ehrlich „ungeklärt“ heißen; es wird kein bestätigter Zahlungsstatus erfunden. Explizites Wiederherstellen darf den bestehenden leeren App-Store-Abgleich nur dann verwenden, wenn die Recovery-Prüfung **keinen offenen Vorgang** ergeben hat und der bisherige Aufrufer diesen Abgleich ausdrücklich anfordert. Automatische Wiederaufnahme sendet niemals eine leere Belegliste als Beweis einer Kündigung.

### Gemeinsamer Serververtrag

Die vorhandene Callable `aiSubscriptionPurchaseGate` erhält die authentifizierte Aktion `inspect`. UID stammt aus Auth und muss mit der eingefrorenen `accountID` übereinstimmen. Ein fokussiertes injiziertes Modul liest transaktional Kontolöschbarriere, Profil und gesicherte Admission. Es schreibt nichts, erneuert keinen Lease, startet keinen Checkout, löscht keine Sperre und gewährt keinen Zugang.

Die Antwort enthält nur die eigene minimale Admissionprojektion bzw. ausdrücklich `null`: Status, Anbieter, Produkt, Vorgangs-ID, Plan und Laufzeit. Keine Checkout-URL, Kundennamen, Belege oder Purchase-Tokens. Unbekannte gespeicherte Formate, fehlendes Konto und Kontolöschung scheitern geschlossen. Ein alter `reserved`-Datensatz wird auch nach langer Zeit nicht automatisch als abgelaufen behandelt.

Fehlt dieser Lesevertrag oder schlägt er fehl, bleibt Recovery erneut prüfbar und startet **keinen** nachfolgenden Belegwrite. Der neue Client benötigt daher vor Nutzung einen gesondert freizugebenden passenden Server-Rollout. In diesem Auftrag wird nichts veröffentlicht.

## Gleichzeitigkeit und Kostenhygiene

- Pro Kontext nur ein laufender Recovery-/Kauf-Lease. Doppelte Aufrufe starten keine parallelen Prüfungen. Storeereignisse während einer alten Pending-Abfrage merken genau einen Folgeabgleich vor, statt ihn zu verlieren.
- UID und Sitzungs-/Konfigurationsgeneration werden nach Wartepunkten geprüft. Alte A→B→A-Antworten dürfen weder neue Zustände noch Profilrefresh veröffentlichen oder die neue Anfrage aufräumen.
- Verifizierte identische Belegbündel werden 30 Sekunden im Speicher wiederverwendet, nicht dauerhaft. Direkte bereits bestätigte Käufe speisen nur unter passendem aktuellem Lease denselben kurzen Cache. Das verhindert unmittelbare doppelte Verifikation nach Kaufabschluss. Manuelle Statusprüfung umgeht den Cache; spätere Wiederaufnahme prüft wieder neu.
- Zusätzliche nicht dringende automatische Auslöser sind 30 Sekunden gedrosselt. Vordergrund- und Storeereignisse umgehen diese Auslöserdrossel, damit Pending-Abschlüsse nicht künstlich warten müssen. Erfolgreiche Belegverifikation bleibt davon getrennt kurz gecacht.
- Keine periodischen Timer, Hintergrundjobs, neue SDKs, Abos, Pushs oder Modellaufrufe. Die dauerhafte Referenz liegt im vorhandenen servereigenen Dokument; native Tokens/JWS und der kurze Cache bleiben im Speicher, nicht in Preferences oder Logs.
- `inspect` liest normalerweise drei Dokumente; Transaktionswiederholungen können mehr Reads verursachen. Bestätigte neue Befunde verwenden die vorhandenen Verifikations-/Profilpfade. Dadurch können nach späterem Rollout Functions-/Firestore- und Provider-API-Nutzung entstehen. Es gibt hier **keinen garantierten Eurodeckel**. Die Android-Profilaktualisierung startet keinen zusätzlichen Push-Token-Registrierungsworkflow.

## Lokale Nachweise

Evidenz: `/Volumes/SkyOS-Workspace/IDE/CI-2026-11-06/pending-membership-recovery/`.

Ergebnis: **44 Recovery-Assertions und 94 + 47 Membership-/Konfigurations-Regressionen in Swift**, **28 Android-JVM-Tests** (davon 11 Recoveryfälle), **63 lokale Nodefälle** und **16 Firestoreemulatorfälle** bestanden. Android Debug-/Release-Kotlin und unsignierter iOS-Debugbuild erfolgreich; **92 Quellguards** sowie Syntaxprüfung von **89 Backend-Produktionsmodulen** erfolgreich. Zahlen sind auf diese Runner begrenzt und keine gesamte App-/Storeabnahme.

- Swift-Speicheradapter: Pending → bestätigt, Neustart mit alter Admission, keine Leerlisten-Kündigung, falsche Kontobindung, unbekannte/konfliktierende Belege, doppelte Events, Ereignis während alter Abfrage, kurzlebiger Cache/manuelle Wiederholung, Cancellation/Refreshfehler und A→B→A.
- Android-JVM: dieselben kritischen Zustände; mehrere unterschiedliche Play-Abos gehen zur Prüfung statt willkürlichem „letzter Beleg gewinnt“. iOS darf sein verifiziertes StoreKit-Bundle serverseitig auflösen lassen.
- Lokale Node-/Firestoreemulator-Prüfung: eigene readonly Projektion, kein Schreiben/Freigeben/Entitlement, fremde UID, unbekanntes Format, fehlendes/löschendes Konto, Neustart/alte Reservierung; bisherige Doppelstart-/Lösch- und Kategorieprüfungen bleiben dabei erhalten.
- Native Kompilierung, Syntax-/Quellguards und Whitespaceprüfung separat. Keine echten Storeprodukte, Käufe, Accounts, Nachrichten, Provider-/Modellaufrufe oder Installation. Die vorhandene Apple-AppIntents-Metadatenwarnung ist keine behobene Warnung.

Die vorhandenen 10060-Exports werden per SHA-256 mit dem vorherigen Stand abgeglichen:

```text
IPA 73c5fee84da7a8c4006f97a64f90d23bbf2e4f226a53d72b200ec1890636afb9
AAB 9b238f34e5ecfffde438d26b90fa1274afc93a8f4a70025c491e21fec8a0cca5
```

## Offen vor Freigabe

1. Passender gezielter Server-Rollout und echte Store-Sandboxabnahme einschließlich Prozessabbruch, Pending-Abschluss, Storekonto-/Appkonto-Wechsel und Restore. Keine visuelle oder funktionale Geräteabnahme wird behauptet.
2. Wiederaufnahme funktioniert, wenn die App läuft bzw. wieder geöffnet wird. Eine zuverlässige serverseitige Verarbeitung bei dauerhaft geschlossener App benötigt für Play RTDN/Backend-Betrieb und entsprechende Providerkonfiguration. Das ist nicht neu aktiviert; Acknowledge-Fristen/Erstattungsverhalten dürfen vor Zahlungsfreigabe nicht ignoriert werden.
3. Gesicherter Start ohne Beleg wird nicht automatisch neu gestartet oder gelöscht. Eine geprüfte Support-Reconciliation ist weiterhin nötig. Gleiches gilt für alte Käufe ohne Kontohash, nicht mehr konfigurierte Produkte und widersprüchliche Legacy-Anbieterzustände.
4. Kein automatischer Providerwechsel, keine Kündigung/Erstattung und keine globale Doppelabo-Garantie über alte Clients, fremde App-Konten oder externe Storeverwaltung. Die Grenzen des vorherigen Admission-Durchgangs gelten weiter.

## Primärquellen

- [Google: Billing-Integration, Pending und `onResume`-Abgleich](https://developer.android.com/google/play/billing/integrate)
- [Google: Backend-Integration und Kaufverifikation](https://developer.android.com/google/play/billing/backend)
- [Apple: Transaction updates](https://developer.apple.com/documentation/storekit/transaction/updates)
- [Apple: Unfinished transactions](https://developer.apple.com/documentation/storekit/transaction/unfinished)
