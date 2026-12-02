# Katalog- und native Abo-Flows: lokaler Folgeabgleich

Stand 06.11.2026, auf der externen Workspace-SSD und `main`. Keine Installation, kein
Commit/Push, keine Veröffentlichung, kein Deployment und keine Änderung echter Daten.
Fortsetzung von [Storekennungen und Kategorieverweisen](store-category-parity-2026-11-06.md).

## Geprüfte Abläufe und konkrete Korrekturen

| Ablauf | Festgestellter Unterschied / Fehler | Lokale Umsetzung |
| --- | --- | --- |
| Neues Katalog-Piece | Android schloss anhand globalem `busy/error`, nicht anhand des bestätigten Anlegens | Suspendierender Bool-Receipt des passenden Anlegevorgangs; synchrone Doppeltippsperre, eingefrorene Eingaben, gleiche Entwurfs-ID bei Fehlern |
| Produktbild / Preisfeld | iOS-Bildupload konnte nach Kontextwechsel zurückkehren; doppelte lokale Zahlenparser | Ownerrevision und unveränderter Bildentwurf vor Übernahme prüfen; vorhandene nichtnegative Zahlenprüfung zentral wiederverwenden, ohne neue Finanzrechnung |
| Abo-Angebote lesen | Android Pro/Creator entsprach serverseitig Creator/Studio; iOS inferierte Freigabe allein aus vorhandenen IDs | Canonical Creator/Studio; ausdrückliche Freigabe plus vollständige eindeutige Produktzuordnung, keine iOS-Fallbackprodukt-/App-IDs |
| Laufzeit / Preis wählen | Android konnte bei fehlender Jahresoption auf monatlich ausweichen; erster beliebiger Offer-Token | Exakt ausgewählte Laufzeit, reguläres eindeutig zugeordnetes Basisangebot und dessen Storepreis. Keine stille Ausweichlaufzeit oder erfundener Preis |
| Kauf / verspätete Antwort | Keine durchgängige synchrone Aufnahme und Kontobindung; iOS meldete jeden verifizierten Kauf als aktiv | Gate vor dem ersten Await, Konto-/Konfigurationskontext, echte Pending-/Abbruch-/Serverstatus-Unterscheidung; Erfolg nur nach aktivem Serverergebnis |
| Wiederherstellen / Rückweg | Pausierter Neuverkauf blockierte auch verifizierte Wiederherstellung; UI meldete zu pauschal Erfolg | Lokale Serverquelle trennt Verifikation von Neuverkaufsflag; leere/ausstehende/inaktive Resultate bleiben so benannt. Preise explizit neu laden; Android-Verwaltungslink ergänzt |

## Native Abo-Grenzen

- Die iOS-Produktliste übernimmt nur konfigurierte monatliche Auto-Renewable-Angebote
  (`subscriptionPeriod` ein Monat). Der Preis zeigt die monatliche Laufzeit. Native Produktabfragen
  sind revisionsgebunden; spätere Antworten einer alten Konfiguration dürfen neue Ergebnisse
  nicht ersetzen. Neu laden ist eine bewusste Aktion, kein Timer.
- Android nutzt für beide KI-Einstiege dieselbe `AiMembershipSheet` mit derselben Preis-/Auswahl-
  Logik statt zweier divergierender Kopien. Reguläre Basisangebote werden nur gewählt, wenn genau
  eine passende unendlich wiederkehrende Preisphase für `P1M` bzw. `P1Y` vorliegt. Einführungsangebote,
  Prepaid-, Raten- oder mehrdeutige Basispläne werden hier nicht automatisch ausgesucht.
  Die Activity kommt aus dem nativen Compose-Host statt einem unsicheren direkten Contextcast;
  bei fehlendem Host erscheint eine Rückmeldung statt einer still wirkungslosen Kaufaktion.
- Android trennt `PENDING` und `PURCHASED`, verwirft fremde Produktcallbacks statt auf irgendeinen
  Kauf zurückzufallen und prüft den obfuskierten App-Kontobezug. Native Käufe bekommen SHA-256 der
  exakten Firebase-UID als obfuskierten Account-Identifier, keine E-Mail oder Klartext-UID.
- iOS prüft konfiguriertes Produkt und deterministisches `appAccountToken` vor dem Serversync.
  Nicht zuordenbare/verifizierbare konfigurierte Entitlements werden beim Sammeln nicht als
  „keine Käufe“ umgedeutet: Es folgt ein Prüfhinweis, kein leerer Sync mit möglicher Herabstufung.
- Owner-/Teamkonten und unbekannte Rollen starten auf beiden Plattformen keinen zusätzlichen
  nativen Selbstzahlerkauf. Das ist eine UI-/Clientzulassung, keine neue Server-Rollenautorität.
  Android zeigt bekannte Team-/Ownerkontingente nicht mehr pauschal als Free an.
- Der reale SDK-freie `MembershipSyncWindow` fasst nur identische Receipts im selben Kontext
  zusammen. Nach A→B→A kann der Cleanup eines alten Aufrufs kein neues Fenster löschen. Ein
  identischer Receipt wird nicht unbegrenzt als frühere aktive Antwort gecacht.
- StoreKit-Transaktionen werden erst nach einem bekannten abgeglichenen Serverstatus beendet.
  Ausstehende/unbekannte Antworten bestätigen keinen Zugang. Restore hat dieselbe gegenseitige
  Sperre wie Kaufen; UI-Feedback nach Kontowechsel wird verworfen.
- Android-Koordinator, Listener und Billingverbindung werden beim Verlassen ihres Compose-Scope
  freigegeben. Laufende externe Storevorgänge sind damit nicht garantiert rückgängig gemacht;
  bei unklarem Ausgang bleibt Store-/Kontostatus vor Wiederholung zu prüfen.

Das entspricht der Trennung von Pending, Kaufprüfung und Rechtevergabe in der
[Google-Billingintegration](https://developer.android.com/google/play/billing/integrate) und
[Apples PurchaseResult](https://developer.apple.com/documentation/storekit/product/purchaseresult).
Die Aboverwaltung öffnet nur auf ausdrücklichen Tipp den jeweiligen Store. Android nutzt den
[offiziellen Subscription-Center-Rückweg](https://developer.android.com/google/play/billing/subscriptions#deep-link).
Keiner dieser externen Dialoge oder Links wurde in diesem Durchgang geöffnet oder getestet.

## Lokale Serveränderung und wichtiger Migrationsvorbehalt

Die beiden nativen Sync-Callables dürfen bei vorhandener Produktzuordnung bereits bezahlte,
verifizierte Receipts auch bei pausiertem Neuverkauf prüfen. Auth, App Check, Kontolifecycle,
Produktmapping, Signatur-/Google-Prüfung und kanonische Kosten-/Entitlementpfade bleiben bestehen.
Hosted Checkout, Preise, Providerverträge und KI-Budgets wurden nicht geändert.

Der neue fokussierte Google-Accountprüfer liest ausschließlich
`externalAccountIdentifiers.obfuscatedExternalAccountId` aus der verifizierten Play-API-Antwort,
nicht aus Clientbehauptungen. Er läuft vor Acknowledgement und Freigabe. Ein fremder Hash wird
abgewiesen; fehlende oder unbekannte Legacy-Zuordnung verlangt Supportprüfung. Kein automatischer
Eigentümerwechsel und kein Herabstufen/Überschreiben als Reaktion auf diesen Fehler.

**Release-Gate:** Build 10060 setzt diesen Google-Account-Identifier noch nicht. Vor einem
Serverrollout müssen die Clientreihenfolge und der Umgang mit echten Altkäufen ohne sichere
Zuordnung ausdrücklich geklärt werden. Ein sofortiger isolierter Serverrollout wäre kein
abgenommener kompatibler Release. Kein eigener Legacy-Migrations- oder Supportfreigabedienst
wurde angelegt. Aktuelle Käufe/Abos wurden weder geladen noch verändert.
Das native Neuverkaufsflag ist damit kein universeller serverseitiger Zahlungskill-Switch
für alte Clients oder außerhalb der App gestartete Storekäufe. Insbesondere alte iOS-Versionen
inferieren die Verkaufsbereitschaft noch aus IDs. Ein benötigter vollständiger Verkaufsstopp
und die Rolloutreihenfolge müssen separat über Store-/Client-/Serverbetrieb abgesichert werden.

## Nachweise, Architektur und Kosten

- Swift: 64 lokale Assertions mit gemeinsamem Status-/Mappingfixture. Tatsächlicher Sync-Window,
  parallele identische Aufrufe, fremde Receipts, A→B→A, verspäteter Cleanup, Cancellation,
  unbekannte Entitlements und bestehender Zahlenparser. Kein StoreKit-/Firebase-Start.
- Android: 6 neue JVM-Tests plus 37 bestehende Katalog-/Editorprüfungen. Tatsächliche SDK-freie
  Laufzeit-/Receipt-/Gate-/Draft-Receipt-Policies; nicht der komplette Android-Billingadapter.
- Backend: 53 lokale Testfälle inklusive Subtests laut Node-Testsummary über Accountbinding, tatsächliche
  Callable-Präambeln im VM-Harness, App-Check-/Sicherheits- und bestehende Paid-AI-Periodenregressionen.
  Präambeltests stoppen ausdrücklich vor der echten Storeverifikation/Freigabemutation.
- Zusätzlich 17 lokale Firestore-Emulatorfälle für bestehende Kategorieverweise, konkurrierende
  Konfigurationswrites und öffentliche/private Preise. Keine echten Käufe, Konten, Nachrichten,
  Modellaufrufe oder Google-/Apple-API-Anfragen.

Evidenz: `/Volumes/SkyOS-Workspace/IDE/CI-2026-11-06/catalog-membership-flows/`.
Swift-Reproduktion: `bash scripts/tests/run-membership-flows-local.sh` mit diesem absoluten
SSD-Ausgabeordner als Argument. Native Adapter und UI werden separat kompiliert, nicht durch
Policytests als vollständig funktional oder pixelidentisch ausgegeben.

Native Verträge/Mapping sind aus dem großen iOS-Store ausgelagert; ein separater SDK-freier
Sync-Owner hält Nebenläufigkeit. Androids doppelte Membership-Präsentation ist zusammengeführt.
Keine neue Bibliothek, Cloudfunktion, Dauerschleife oder Hintergrundautomatisierung. Normale
Storequeries und spätere explizite/ereignisgebundene Verifikation können Netzwerk-/Firebase-
Aufwand verursachen; dies ist kein garantierter Rechnungsdeckel. Tests verwenden nur Speicher-
Transporte/Emulator. Preis-/Produktkennungen und Kontobudgets wurden nicht live geändert.

## Verbleibende konkrete Lücken

1. Jahresauswahl auf iOS ist noch nicht auf Android-Niveau. Bestehende Jahreskennungen bleiben
   erhalten, es wurde kein funktionsloser iOS-Jahresschalter hinzugefügt.
2. Android-Pending-Käufe brauchen für den späteren Abschluss weiterhin explizites Restore bzw.
   einen separat abzunehmenden automatischen Event-/Resume-Abgleich. Ein neuer RTDN-/Polling-
   Dienst wurde nicht eingerichtet oder als vorhanden behauptet.
3. Google-Legacy-Zuordnung, echte Store-/Sandbox-/Mehrgeräte-/Kauf-/Rückerstattungsabnahme,
   Angebotseignung, reale Account-Identifier und Verwaltungslinks bleiben zu prüfen.
4. Android-Katalogpublikation, Preisplanung/Währungswechsel und Archiv-Wiederherstellung sind
   weiterhin nicht vollständig funktionsgleich mit dem umfangreicheren iOS-Ownereditor.
   Ein nach Timeout schon angelegter Draft wird nicht automatisch überschrieben/adoptiert:
   Die stabile ID verhindert ein zweites Anlegen; Bestand prüfen bleibt erforderlich.
5. Durchgängiger providerübergreifender Wechsel-/Doppelabo-Schutz ist noch nicht vollständig
   umgesetzt: insbesondere fehlen Android-Profilfelder für einen vollständigen Billingstatus.
   Der bestehende iOS-Settings-Stripehinweis ist kein globaler Ersatz dafür. Ein erneuter Kauf
   ist kein automatisch implementierter Upgrade-/Kündigungs-/Refundprozess.
6. Native Dialog-/Tastatur-/Großschrift-/Accessibility-/Gestenabnahme bleibt offen. Dieser Abschnitt
   ist kein Abschluss aller Katalog-/Abo-Flows und keine Freigabe für einen Store- oder Serverrollout.

## Abschließender lokaler Nachweis

Android Debug-/Release-Kotlin und unsigned iOS-Debugbuild erfolgreich. Alle 90 registrierten
Quellguards und `git diff --check` erfolgreich; 84 Backendquellmodule syntaktisch geparst.
Die vorhandene AppIntents-Meldung zur übersprungenen Metadatenextraktion bleibt eine iOS-
Buildwarnung. Keine pauschale Warnungsfreiheit oder native Laufzeitabnahme behauptet.

Die lokale iOS-Kompilierung verwendet nur Befehlsüberschreibungen für 1.0.9/10061. Kein Export.
Die geschützten Dateien für 1.0.8/10060 sind nach der letzten Prüfung unverändert:

- IPA SHA-256: `73c5fee84da7a8c4006f97a64f90d23bbf2e4f226a53d72b200ec1890636afb9`
- AAB SHA-256: `9b238f34e5ecfffde438d26b90fa1274afc93a8f4a70025c491e21fec8a0cca5`

Uncommitted auf `main`; letzter Commit unverändert
`78b2a292 chore: secure Skydown modernization and order-flow checkpoint [skip ci]`.
Vorhandene fremde/ältere WIP bleibt erhalten. Keine GitHub Actions ausgelöst und kein Deployment
der Server- oder Rulesänderungen. Die genannten Migrations-/Release-Gates bleiben verbindlich.
