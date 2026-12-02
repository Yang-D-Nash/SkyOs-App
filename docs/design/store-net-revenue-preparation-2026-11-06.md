# Apple-/Google-Nettoerlöse — tatsächliche Formate, lokale Importvorbereitung

Stand 06.11.2026. Nur lokale Quellen und Tests auf SSD, auf `main`, uncommitted. **Kein Store-/Cloud-/Rules-Rollout, keine Installation, kein Gitpush/GitHublauf, kein echter Anbieter-, Zahlungs-, Modell- oder Kundenaufruf.** Kein API-Key, Vendorzugang oder Finance-Recht angelegt/gelesen; keine Flags und keine Betreiberlimits geändert. Build 10060 bleibt unverändert.

## Was jetzt vorbereitet ist — und was nicht

| Anbieter | Vorbereiteter Weg | Sichere Grenze |
| --- | --- | --- |
| Google Play | Aktuelle Subscription und konkrete Bestellung lesen, Kontohash/Token/Produkt/Periode binden, tatsächliches Nettofeld normalisieren, bestehenden privaten Finanzierungsadapter aufrufen | Nettoangabe ist kein Beweis einer Bankauszahlung; unbekannte Beträge/Währungen erzeugen keine Gutschrift |
| Apple | Authentifizierten `financeReports`-Download vorbereiten, begrenzt entpacken/TSV lesen, auf eigene Produktkennungen begrenzen, Netto-/Returnzeilen revisionssicher privat ablegen | Aggregierte Finanzzeilen enthalten keine sichere App-UID-/Einzeltransaktionszuordnung; **keine automatische Kundengutschrift** |

Beide Importfactorys liefern ohne ausdrücklich übergebenes `enabled: true` nur `disabled`, vor Datenbank-, Credential- oder Netzaufrufen. Es gibt keinen neuen öffentlichen Functionsexport, Scheduler, Trigger oder Owner-Top-up. Die bestehenden Kauf-, Monats-/Jahres- und KI-Reservierungsverträge werden wiederverwendet, nicht aus Bruttopreisen umgangen.

## Primärquellen und zentrale Fachgrenze

Google stellt in `Order.developerRevenueInBuyerCurrency` einen Erlös nach relevanten Abzügen bereit; die Bestellreferenz erlaubt eine konkrete Zuordnung. Aktuelle Bestellung und Abo sind trotzdem separat zu prüfen. [Google: Orders](https://developers.google.com/android-publisher/api-ref/rest/v3/orders).

Apple stellt monatliche Finanzberichte nach seinem Fiskalkalender bereit. Die Finanzfelder enthalten aggregierte Stückzahlen, Partneranteile und Verkäufe/Rückgaben; die Produktkennung steht für In-App-Käufe im Vendor-Feld. Daraus folgt keine Firebase-UID oder einzelne StoreKit-Transaktionsnummer. Auch eine Zeile mit nur einem Stück wird hier nicht einem vermeintlich passenden Kunden zugeordnet. [Apple: Finanzberichtsfelder](https://developer.apple.com/help/app-store-connect/reference/reporting/financial-report-fields/), [Berichtsverfügbarkeit](https://developer.apple.com/help/app-store-connect/getting-paid/download-financial-reports/).

Apples API definiert `GET /v1/financeReports` mit Vendor, Reporttyp, Fiskalmonat und Region; der Antworttyp ist `application/a-gzip`. Hier wird ausschließlich `FINANCIAL` und der konsolidierte Bereich `ZZ` vorbereitet, kein Sales-/Schätzbericht als Finanzbericht umbenannt. [Apple: Finance-API](https://developer.apple.com/documentation/appstoreconnectapi/get-v1-financereports), [Regionen](https://developer.apple.com/help/app-store-connect/reference/reporting/financial-report-regions-and-currencies/).

## Google: tatsächliches Netto bis zur privaten Finanzierung

`createGoogleNetImporter` erhält ausschließlich injizierte Provider-/Firestore-/Lifecycleports. Vorgesehen sind die vorhandenen `fetchGooglePlaySubscriptionPurchase` und `fetchGooglePlayOrder`; im Test sind beide Fakefunktionen. Es werden keine neuen OAuth-Berechtigungen eingerichtet.

1. UID/Tokenformat, bestehendes Konto und Löschbarriere prüfen. Die gespeicherte kanonische Play-Bindung und das minimale `paidAiPeriod` müssen zum Tokenhash passen. Keine Suche über Nutzerlisten oder Namen.
2. Eine begrenzte Importoperation mit stabiler ID und zwei reservierten API-Aufrufen erwerben. Bereits angenommene IDs erzeugen keinen zweiten Durchlauf; ein fremdes Ziel unter derselben ID wird verweigert.
3. Aktuelles Play-Abo lesen, dessen von Google bestätigte Kontozuordnung exakt zur UID prüfen und denselben strikten Status-/Produktresolver wie Native/RTDN verwenden.
4. Konkrete zugeordnete Bestellung lesen. Bestell-ID, Kauftokenhash, Produkt, verifizierter finanzierter Zeitraum und Produktionsumgebung müssen passen. Mehrdeutige Positionen und nicht eingepreiste Angebotsphasen werden nicht geraten.
5. Nur das Anbieter-Nettofeld in **EUR** verwenden. Ganzzahl-/BigInt-Umrechnung, Nanobeträge konservativ auf Mikro-EUR abrunden, kein Umsatzsteuer-/Storegebühren-Doppelabzug und keine selbst angenommene 15-/30-%-Quote. Netto muss positiv und höchstens der belegte Bruttobetrag sein.
6. Den Anbieter-Ereigniszeitpunkt verwenden, nicht die Uhrzeit des Pollings. Die Nachweis-ID bleibt pro Providerbestellung stabil, sodass unveränderte erneute Abfragen kein neues Guthaben erzeugen. Fehlende/future/ungültige Zeitangaben sind ein Prüffall.
7. Den bereits vorhandenen Finanzierungsrecorder mit `expectedPeriod` aufrufen. Er liest Konto/Policy/Kauf erneut in seiner Transaktion: verspätete Antworten können keinen inzwischen anderen Zeitraum finanzieren. Der Recorder übernimmt weiterhin Eindeutigkeit von Kauf und Erlöszeile, Netto-/Betriebs-/Refundreserven und begrenzte Gutschrift.

Das Rückgabeetikett lautet ausdrücklich `provider_net_not_bank_payout`. Eine fehlende Nettoangabe wird weder aus `total` ersetzt noch als null Euro ausgegeben. Fehlende Zuordnung, Testkauf, Fremdwährung, geänderter Zeitraum oder fehlende Rechte erzeugen keine neue KI-Finanzierung.

Bei verifizierter Rückzahlung/Teilrückzahlung/ausstehender Rückzahlung oder bestätigtem Nicht-Aktivzustand wird ein **bereits zugeordneter** Finanzierungsbestand separat eingefroren. Dieser negative Pfad benötigt keine erfundene Netto-Null: der bisher tatsächlich gespeicherte Betrag bleibt als Historie erhalten, die Verfügbarkeit wird gesperrt. Er ist nicht von einem weiterhin aktiven aktuellen Abozeitraum abhängig und kann dadurch auch alte zugeordnete Belege sperren. Fremde/neue Käufe werden nicht angelegt oder abgewertet; veraltete Negativmeldungen dürfen neuere Nachweise nicht überschreiben.

Das ist keine Rückzahlung durch diese App. Eine noch nicht abgefragte Erstattung ist auch noch keine bekannte Sperre; bereits laufende Modellaufrufe sind nicht global atomar rückgängig zu machen.

## Apple: abgesicherter Download und Berichtsprüfung

`createAppleFinanceClient` verwendet einen injizierten kurzlebigen Tokenbezug. Der feste HTTPS-Ursprung und GET-Pfad sind nicht frei konfigurierbar. Vendor/Fiskalmonat/Typ/Region werden vor Credentialzugriff geprüft. Keine Weiterleitungen mit Bearertoken, keine automatischen Retries, 15 Sekunden Abbruchgrenze; Fehler enthalten keine Tokens, Schlüssel oder Anbieterantworttexte.

Vorbereitet sind höchstens 1 MiB Download, 4 MiB entpackter UTF-8-Inhalt, 2.000 Datenzeilen, 60 Spalten und 500 für unsere Produktliste passende Zeilen. Das private normalisierte Dokument muss unter 512 KiB bleiben. Größere/unklare Formate werden vollständig abgelehnt, nicht still gekürzt. Grenzen sind Vorbereitungswerte, keine live gesetzten Storelimits.

Der TSV-Leser unterstützt BOM, CRLF, gequotete Tabs/Zeilenumbrüche und escaped Anführungszeichen. Pflichtfelder, Fiskaldaten, signierte Ganzzahlmengen, Zweinachkommabeträge und die Rechnung Menge × Partneranteil werden geprüft. Doppelte/fehlerhafte Zeilen, unbekannte Schemas, kaputte Quotes oder zu große Daten werden nicht als zusätzlicher Umsatz oder leere Nullperiode behandelt.

Nur explizit erlaubte In-App-Produktkennungen werden normalisiert gespeichert. Andere Produkte werden nicht als eigene Einnahmen übernommen. Namen, Titel, rechtliche Entitäten und komplette Rohdateien werden nicht in die normalisierten Dokumente kopiert; Raw-/Zeilenhashes bleiben zur Nachvollziehbarkeit. Fiskaldaten werden als belegte Berichtsgrenzen behalten, nicht als Kaufdatum einzelner Kunden ausgegeben.

Währungssummen bleiben getrennt. Nur echte EUR-Zeilen ergeben einen `reportedNetEurMicros`-Wert; fehlen sie, bleibt er `null`. Ein gültig ausgewiesener Saldo von 0 oder ein negativer Returnsaldo ist dagegen bekannt und bleibt als solcher erhalten. Keine FX-Umrechnung und keine Gleichsetzung von Fiskalmonat, Abo-Nutzungsmonat und Bankauszahlung.

## Revisionssichere Ablage statt doppelter Einnahmen

| Privater Pfad | Zweck |
| --- | --- |
| `storeNetImportAttempts/{operationHash}` | Dauerhafte Zielbindung, Annahme/Ergebnis; keine rohen Tokens |
| `storeNetImportBudgets/{UTCday}` | Gemeinsame konservative API-Aufrufreservierung beider Importwege |
| `storeProceedsReports/{semanticReportHash}` | Ursprünglicher normalisierter Apple-Bericht, unzugeordnet und nicht finanzierungsfähig |
| `storeProceedsReportVersions/{reportAndContentAndScopeHash}` | Unveränderliche Fassungen geänderter Berichte/Produktauswahlen |

Die privaten Pfade sind auch für direkte Owner-Clients nicht les-/schreibbar. Bestehende Owner-Prüflisten erhalten nur feste Gründe und Hashreferenzen unter `aiSubscriptionReview`, keine rohen Finanzdateien oder Kundentokens.

Identische Apple-Dateien im selben Vendor-/Monats-/Regionskontext werden nicht nochmals importiert. Geänderter Inhalt oder Produktscope wird als zusätzliche Fassung **zur Prüfung** abgelegt; der ursprüngliche Betrag wird weder überschrieben noch mit der Korrektur addiert. Replay der Originaldatei hebt eine zwischenzeitliche Prüfsperre nicht auf. Die Berichtsablage besitzt keine Abhängigkeit zum Kundengutschrift-Recorder und setzt stets `fundingAllowed=false`, `customerAttribution=unresolved`, `payoutConfirmed=false`.

Der Import allein liefert weiterhin keinen Einzelbeleg-/Kundenzuordnungsnachweis. Inzwischen ist
ein eigener [aggregierter Allokationsvertrag lokal vorbereitet](apple-net-allocation-contract-2026-11-06.md):
ausdrückliche Ownerfreigabe, Berichts-/Produktsalden, Fiskalclaims und Sperre bei Korrekturen.
Auch dieser ist ausgeschaltet und benötigt vor Aktivierung die konkrete fachliche Poolfreigabe.
**SKU-, Datums- oder Mengengleichheit werden weiterhin nicht als Einzelkundennachweis ausgegeben.**

## Kosten, Atomizität und Wiederholung

Ein späterer aktivierter Importer verlangt ein ausdrückliches tägliches API-Kontingent zwischen 2 und 60. Pro Google-Operation werden zwei, pro Apple-Operation ein Anbieteraufruf reserviert. Beide teilen denselben Tageszähler; abweichende Limiteinstellungen am selben Tag verändern ihn nicht stillschweigend. Ungültige Bestände sind kein Nullzähler. Fehlversuche verbrauchen konservativ ihre Reservierung; keine Hintergrundwiederholung oder automatische Vergrößerung.

API-Annahme, Provider-IO und finanzielle Gutschrift können nicht eine einzige Transaktion über Anbieter und Firestore sein. Die eigentliche Gutschrift bleibt im vorhandenen atomaren Finanzierungsrecorder. Bricht die abschließende Importprotokollierung ab, kann der Betrag bereits gespeichert sein; ein bewusster neuer Vorgang gleicht denselben Nachweis idempotent ab, statt ihn erneut gutzuschreiben. Bereits angenommene IDs werden nicht als bewiesener Erfolg gemeldet. Fehlgeschlagene/unklare Vorgänge bleiben nachvollziehbare Prüffälle.

Kein Betreiber-/Team-/Textbudget und kein Abo-Preis wird erhöht. Vor späterer Aktivierung können diese zusätzlichen API-/Firestore-/Report-Speicherzugriffe trotzdem Infrastrukturkosten erzeugen. Das ist kein 5-€-Gesamtrechnungsdeckel und keine Gewinn-/Verlustgarantie. Es gibt keinen neuen Cloudjob, dauerwarm gehaltenen Server oder kostenpflichtigen Modelltest.

## Lokale Nachweise und Freigabegates

Evidenz auf SSD: `/Volumes/SkyOS-Workspace/IDE/CI-2026-11-06/store-net-import/`. Ausschließlich erfundene APIantworten, lokal generierte gzip-/TSV-Dateien, Fake-Token und lokale `demo-`Firestoreemulatoren. Geprüft werden Google-Netto→Finanzierung→KI-Reservierung, Wiederholungen, API-Grenzen, Refunds ohne Nullannahme, Löschung/Periodenwechsel während IO, Apple-Summen/Quotes/Währungen/Korrekturen, Fehlergrenzen und private Regeln.

Abschlussnachweise dieses Durchgangs:

- **208 lokale Node-Testfälle bestanden**, keine fehlgeschlagen/übersprungen (`node.log`): neue Import-/Transport-/Formatfälle plus bestehende Finanzierungs-, Monats-/Jahres-, RTDN-, Admission-, Account-, Security-, Owner- und Texttransportregressionen.
- **45 Firestore-Emulatorfälle bestanden**, keine fehlgeschlagen/übersprungen (`emulator.log`): tatsächliche Transaktions-/Rulesabläufe der neuen Importmodule sowie Finanzierungs-/Perioden-/RTDNregressionen. Emulator danach beendet. `PERMISSION_DENIED`-Meldungen gehören zu den erwarteten negativen Rulesprüfungen.
- **96 registrierte statische Guards erfolgreich**, Syntax von **117 Backend-Produktionsmodulen** geprüft (`static.log`, `backend-syntax.log`). Kein echter Providerzugang, keine Initialisierung der produktiven Functions und keine native/Storeabnahme dadurch bewiesen.
- `git diff --check` ohne Befund; lokale Änderungen auf `main`, letzter Commit weiterhin `78b2a292`, keine neuen Staging-/Commit-/Pushschritte. Keine nativen Quellen geändert oder neu kompiliert, kein App-Export erzeugt.

Geschützte Dateien unter `/Volumes/SkyOS-Workspace/IDE/Release-1.0.8-10060/` erneut nur gelesen, SHA-256 unverändert:

| Datei | SHA-256 |
| --- | --- |
| `export/22kydwn.ipa` | `73c5fee84da7a8c4006f97a64f90d23bbf2e4f226a53d72b200ec1890636afb9` |
| `android/androidApp-release.aab` | `9b238f34e5ecfffde438d26b90fa1274afc93a8f4a70025c491e21fec8a0cca5` |

Vor echtem Betrieb fehlen die ausdrückliche Aktivierung samt Aufrufberechtigung, reale Finance-/Publisherrechte und Secrets, konkrete Importlimits, authentifizierte Datenabnahme, Bericht-/Belegaufbewahrung und aktualisierte Refund-/Reviewprozesse. Apple benötigt darüber hinaus die fachlich geprüfte Allokationsentscheidung. Google ausgewiesenes Netto und Bankauszahlung müssen im Ownerbericht getrennt bleiben. Kein Livecheck dieser Rechte oder deiner tatsächlichen Erlöse in diesem Schritt, kein neues App-Paket.

Konkrete spätere Entscheidungen und lesende Abnahmen: [Aktivierungscheckliste](../release/store-net-import-activation-runbook.md). Diese wurde nicht ausgeführt.
