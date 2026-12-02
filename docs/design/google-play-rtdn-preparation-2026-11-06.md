# Google-Play-Abgleich bei geschlossener App — lokale Vorbereitung

Stand: 06.11.2026. Quellcode auf `main`, auf externer SSD. **Kein Deployment, kein Topic, keine IAM-/Play-Console-/Kontenänderung, keine Installation, kein Gitpush oder Geräte-Push.** Auch keine Bibliothek installiert: die bereits vorhandene Authbibliothek wird nur als direkte, auf die vorhandene Lockversion gebundene Abhängigkeit deklariert. Build 10060 wird nicht verändert oder exportiert.

## Was vorbereitet ist

Ein standardmäßig **nicht exportierter** Pub/Sub-Worker `reconcileGooglePlayRtdn`. Ohne ausdrücklich gesetztes Opt-in liefert seine Exportfactory `{}`; auch ein späterer ungezielter Komplettdeploy erzeugt dadurch nicht automatisch diesen neuen Trigger. Der Flag ist eine Deploymententscheidung, **kein bereits vorhandener Live-Killswitch**.

Bei später freigegebenem und korrekt angebundenem Betrieb kann ein abgeschlossener Kauf unabhängig vom geöffneten Handy verarbeitet werden:

1. RTDN-Ereignis auf genau dem freigegebenen Projekt/Topic und für `com.nash.skyos` validieren.
2. Nachricht und Purchase-Token über Hashes deduplizieren, begrenzten Arbeits-Lease und API-Reservierung erwerben.
3. Aktuellen Zustand über Google `purchases.subscriptionsv2.get` lesen. Nachrichtentyp und Nachrichtenuhr sind **kein Zahlungsbeleg**.
4. Die von Google bestätigte `obfuscatedExternalAccountId` über eine private serverseitige Zuordnung zur Firebase-UID auflösen und deren Hash exakt nachprüfen. Keine Suche über E-Mail, Namen oder alle Nutzer.
5. Aktuellen Account, Rolle, Löschbarriere, Produktkonfiguration, Anbieter, Tokenfolge und Bestandsdaten vor einer Bestätigung prüfen.
6. Nur ein geeignetes verifiziertes aktives Abo gegebenenfalls mit `acknowledge` bestätigen. Danach nochmals Google lesen: Ein Timeout der Bestätigung ist weder Erfolg noch Misserfolg, solange Google den Zustand nicht bestätigt.
7. Profil, kanonisches Entitlement, Abgleichereignis und passende Admission **gemeinsam in einer Firestoretransaktion** fortschreiben. Veränderte Bestandsdaten nicht mit verspäteten Antworten überschreiben.

Testnachrichten und Nicht-Abo-Nachrichten werden ohne Provideraufruf ignoriert. Fremdes Paket/Topic, unbekannte Ereignisformate, unzugeordnete Käufe und unklare Google-Zustände werden nicht zu einer Freigabe umgedeutet. Die Cloud-IAM-/Pub/Sub-Authentisierung ist dabei unverzichtbar; ein passender JSON-`source` allein authentifiziert keinen fremden Publisher. Es wird kein öffentlicher HTTP-Webhook eingeführt.

Abgewiesene Protokollmeldungen liefern über einen injizierten Hook ausschließlich einen festen Fehlergrund an das Log, nicht den Nachrichtenkörper oder Token. Damit können spätere Schema-/Topicfehler überwacht werden; eine Cloud-Alarmregel wird hier nicht eingerichtet.

## Gemeinsamer Vordergrund-/Hintergrundvertrag

Der zuvor im großen Functions-Einstieg liegende Google-Statusresolver ist jetzt ein SDK-freies gemeinsames Modul. Unbekannter Google-Zustand mit zufällig zukünftiger Ablaufzeit kann nicht länger als aktiv durchrutschen. Es gibt auch keinen stillen Wechsel auf eine andere SKU und keine willkürliche Auswahl aus mehreren Line-Items. Unbekannte bzw. komplexe Fälle gehen zur Prüfung.

Der vorhandene authentifizierte Android-Sync nutzt denselben atomaren Persistenzpfad wie RTDN, statt Profil und Canonical nacheinander unabhängig zu schreiben. Übereinstimmende bereits bestätigte Bestände sind idempotent; ein parallel schon verarbeiteter identischer Abschluss verlangt keine zweite Freigabe. Bei abweichendem Anbieter, verändertem Bestandskonto, anderer Vorgangs-ID oder widersprüchlichem Token wird abgebrochen. Der öffentliche Callable-Vertrag für Status/Plan/Provider bleibt bestehen; App Check und die signierte/verifizierte Kontobindung bleiben davor.

Die Kontohash-Zuordnung wird für neue Play-Kaufstarts **vor Öffnen des Stores** zusammen mit der Admission gespeichert. Bereits verifizierte authentifizierte Wiederherstellungen können sie ebenfalls registrieren. So ist die UID auch dann verfügbar, wenn die App nach Start oder Zahlung geschlossen wurde. Die geprüfte Kontolöschung entfernt diese Zuordnung; ein späteres Ereignis darf kein gelöschtes Konto wieder anlegen.

Ein abgelaufener oder ersetzter alter Token darf keinen neueren zugeordneten Kauf herabstufen. Google-bestätigte `linkedPurchaseToken`-Beziehungen werden überprüft, nicht aus dem Nachrichtentyp geraten. Ein gekündigtes Abo mit verbleibender bestätigter Laufzeit bleibt bis zur verifizierten Grenze aktiv. Pending wird weder bestätigt noch als bezahlt freigegeben. Eine ungeklärte Admission wird durch negative oder leere Befunde nicht blind gelöscht.

## Daten und Datenschutz

| Pfad | Zweck / Zugriff |
| --- | --- |
| `playSubscriptionAccounts/{sha256(uid)}` | Private Hash→UID-Zuordnung; ausschließlich serverseitig |
| `googlePlayRtdnEvents/{eventHash}` | Deduplikation, Versuchszahl, Ergebnis; ausschließlich serverseitig |
| `googlePlayRtdnTokens/{tokenHash}` | Zeitbegrenzter gefenceter Arbeits-Lease; ausschließlich serverseitig |
| `googlePlayRtdnBudgets/{UTC-day}` | Reservierte API-Aufrufe; ausschließlich serverseitig |
| `aiSubscriptionReview/play_rtdn_{eventHash}` | Tokenfreie Prüfnotiz; bestehender Owner-Lesezugriff, kein Clientwrite |

Gespeichert werden Hashes und begrenzte, serververifizierte Referenzen, **keine rohen Purchase-Tokens oder Nachrichtenkörper**. Auch Providerfehlermeldungen mit möglicherweise tokenhaltigen URLs werden nicht durchgereicht. Prüffälle können nach Verifikation die UID und Google-Bestellreferenz enthalten; dies bleibt Owner-/Serverdaten, kein öffentlicher Feed.

Neue Profile/Canonical werden nur für ein bestehendes, nicht gelöschtes und eindeutig zugeordnetes Konto geschrieben. Die neuen privaten Collections sind auch für normale Owner-Clients direkt gesperrt. Aufbewahrung und Löschung von Betriebs-/Prüfereignissen müssen vor Aktivierung vereinbart werden; hier wird keine TTL eingeschaltet und nichts pauschal gelöscht.

## Kosten- und Wiederholungsschutz

- Standardzustand: kein neuer Worker exportiert und keinerlei neue Cloudressource aktiviert.
- Späterer Opt-in verlangt ein eigenes Runtime-Dienstkonto, explizites Projekt/Topic und ausdrücklich gewähltes API-Tageskontingent. Kein stiller Fallback auf ein breit berechtigtes Standardkonto.
- Vorbereitete Workergrenzen: null Mindestinstanzen, höchstens eine Instanz, Parallelität eins, 90 Sekunden Laufzeit; Play-HTTP-Anfragen haben 15 Sekunden Timeout. Der Lease ist zeitlich begrenzt und gegen verspätete Schreiber gefencet.
- Pro Nachricht höchstens drei automatische Verarbeitungsversuche. Seit dem lokalen KI-Vertragsfolgecheckpoint werden pro Versuch vorsorglich vier Play-API-Aufrufe reserviert (Lesen, optionaler Finanzierungs-Bestellnachweis, gegebenenfalls Bestätigen, erneut Lesen). Auch ein Versuch mit nur einem tatsächlichen Aufruf verbraucht diese konservative Reservierung.
- Das explizite Tageskontingent darf in dieser Vorbereitung zwischen 4 und 300 reservierten API-Aufrufen liegen. Ein Beispielwert von 60 ist **nur eine zu bestätigende Betriebseinstellung**, keine live gesetzte Grenze und keine Preiskalkulation.
- Bei ausgeschöpftem/kaputtem Kontingent oder nach Wiederholungsgrenze entsteht ein Prüffall, keine angenommene Kündigung/Freigabe und keine weitere automatische Providerabfrage für dieselbe erledigte Nachricht.
- Diese Grenzen gelten für den RTDN-Pfad, nicht als globaler Deckel für alle nativen Restore-, OAuth-, Firebase-, Pub/Sub- oder sonstigen App-Aufrufe. Doppelte Zustellungen, IAM-Probleme, Firestoreausfall vor Erwerb eines Leases, Nachrichtenmengen, Speicherung und Plattformwiederholungen können weiterhin Kosten erzeugen. **Kein garantierter Eurodeckel.**

Kein neuer KI-/Abo-Preis, kein Modellaufruf und kein zusätzlicher KI-Kostenfreiraum werden live freigeschaltet. Eine erfolgreiche Billingprüfung ist nicht automatisch eine genehmigte KI-Budgetperiode. Die Projektion erfindet keinen Monatsbeginn aus Gerätezeit oder ursprünglichem Abo-Start. Der [lokale KI-Vertragsfolgecheckpoint](paid-ai-monthly-annual-contract-2026-11-06.md) ergänzt jetzt verifizierte native Finanzierungsnachweise und einen getrennten Monats-/Jahresvertrag; genehmigte echte Preis-/Netto-/Kontingentwerte, Migration und tatsächliche Abnahme bleiben vor Aktivierung erforderlich. Die folgenden Testergebnisse dokumentieren den ursprünglichen RTDN-Checkpoint; neuere Ergebnisse stehen im Folgecheckpoint.

## Lokale Nachweise

Evidenz: `/Volumes/SkyOS-Workspace/IDE/CI-2026-11-06/google-play-rtdn/`.

Abschlussprüfung dieses Durchgangs:

- 119 lokale Node-Testfälle bestanden, keine übersprungenen oder fehlgeschlagenen Fälle (`node.log`).
- 24 Firestore-Emulatorfälle bestanden: acht neue RTDN-Fälle sowie Admission- und Kategorie-Regressionsfälle; Emulator anschließend beendet (`emulator.log`).
- 93 registrierte statische Quellguards erfolgreich; 99 Backend-Produktionsmodule ohne Ausführung syntaktisch geprüft (`static.log`, `backend-syntax.log`). Diese Prüfungen ersetzen keine echte Cloud-/Storeabnahme.
- `git diff --check` ohne Befund. Keine neuen App-Builds und keine GitHub Actions.

Die geschützten Releaseartefakte von 1.0.8 / 10060 wurden erneut nur gelesen und per SHA-256 geprüft:

| Artefakt | Unveränderter SHA-256 |
| --- | --- |
| `Release-1.0.8-10060/export/22kydwn.ipa` | `73c5fee84da7a8c4006f97a64f90d23bbf2e4f226a53d72b200ec1890636afb9` |
| `Release-1.0.8-10060/android/androidApp-release.aab` | `9b238f34e5ecfffde438d26b90fa1274afc93a8f4a70025c491e21fec8a0cca5` |

Basisverzeichnis der Artefakte: `/Volumes/SkyOS-Workspace/IDE/`. Lokale Änderungen bleiben uncommitted auf `main`; letzter Commit weiterhin `78b2a292`. Bestehende Änderungen anderer Arbeitsschritte bleiben erhalten.

Geprüft mit erfundenen Google-Antworten und ausschließlich dem Firestoreemulator `demo-skydown-catalog` auf localhost: Quelle/Paket/Format, Default-off-Export, Pending→bezahlt, nachträgliche alte Meldungen, unbekannte Käufer/Produkte/Zustände, doppelte Zustellungen, ACK-Timeout mit bestätigtem bzw. unbestätigtem Ergebnis, Wiederholungs-/API-Grenzen, abgelaufene Leases, Kontolöschung/Rechtewechsel/Anbieterkonflikte und ersetzte Tokens. Zusätzlich gemeinsamer nativer/RTDN-Abgleich und echte Firestore-Transaktions-/Rulesprüfungen. Kein echter Pub/Sub-Publish, kein ADC-/Google-Publisher-API-/Modellaufruf, Kauf oder Livekonto.

Es wurde kein neues App-Paket gebaut oder installiert: Änderungen dieses Durchgangs liegen im Backend, dessen Contracts, Rules und Dokumentation. Native Store-/Geräteabnahme wird daraus nicht abgeleitet. Primärreferenzen und spätere Betriebsfreigaben: [RTDN-Aktivierungscheckliste](../release/google-play-rtdn-activation-runbook.md).

## Verbleibende Grenzen

1. Standard-off und nicht deployed: Die geschlossene App erhält **jetzt noch keine neue serverseitige Verarbeitung**. Dafür sind später die gezielte Freigabe, Cloud-/Play-Konfiguration und echte Abnahme notwendig.
2. Alte 10060-Belege ohne sicheren Kontohash, fehlende UID-Zuordnung, nicht konfigurierte Produkte, komplexe Multi-Item-/Out-of-App-Fälle und Anbieterwechsel benötigen einen geprüften Migrations-/Supportweg. Es wird kein Legacy-Käufer geraten oder automatisch umgehängt.
3. ACK ist ein externer Google-Schritt, kein Teil der Firestoretransaktion. Erfolg bei Google und anschließender Accountkonflikt/Datenbankfehler können nicht atomar zurückgerollt werden. Der sichere Bestand bleibt geschützt, der Fall muss beobachtet und aufgearbeitet werden; keine automatische Rückzahlung/Kündigung.
4. Dauerhaft zur Prüfung gestellte Ereignisse starten nicht von allein neu. Ohne rohe Tokens im Ledger benötigt eine spätere Wiederholung eine sichere Originalnachricht bzw. authentifizierte Wiederherstellung oder einen geprüften Provider-Supportweg. Prüflistenüberwachung/Redrive und Googles produktabhängige Bestätigungsfristen müssen **vor** Betrieb geklärt sein.
5. IAM, Eventarc-/Topic-Verknüpfung, echte Google-API-Rechte, produktiver Paketbezug und reale Billingereignisse sind lokal nicht verifizierbar. Keine Live- oder Gesamt-App-Freigabe.
