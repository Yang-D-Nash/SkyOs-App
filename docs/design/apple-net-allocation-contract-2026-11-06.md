# Apple-Nettoerlöse: freizugebender Allokationsvertrag

Stand 06.11.2026. **Nur lokal vorbereitet, standardmäßig ausgeschaltet.** Keine Finanzdaten,
Credentials, Preise, Kontingente oder Cloudkonfiguration verändert. Betreiber-Textpool bleibt
2 € pro Monat insgesamt; das ist kein Gesamtdeckel für Firebase oder alle App-Angebote.
Build 10060 bleibt unverändert. Dieser technische Vertrag ist keine steuerliche/rechtliche
Abnahme und keine bereits erteilte Freigabe eines Vorfinanzierungsmodells.

Nachfolgeschritt: Die [Owner-Prüfoberflächen und lokale Serverprojektion](owner-net-review-2026-11-06.md)
sind inzwischen vorbereitet; Transportadapter und öffentlicher Serverexport bleiben ausgeschaltet/ungebunden.
Die untenstehenden Testzahlen dokumentieren den ursprünglichen Vertragscheckpoint, nicht diesen Nachfolgeschritt.

## Fachliche Entscheidung, nicht geratene Kundenzuordnung

Apples Finanzbericht enthält aggregierte Stückzahlen und Partneranteile, aber keine sichere
Firebase-UID. Ein gleicher Produktname, Zeitpunkt oder einzelnes Stück beweist keinen Kunden.
[Apple: Finanzberichtsfelder](https://developer.apple.com/help/app-store-connect/reference/reporting/financial-report-fields/).

Vorbereitet ist deshalb **gemeinsame Finanzierung verifizierter aktiver Käufe desselben Produkts**:
Ein ausdrücklich freigegebener EUR-Berichtspool kann genehmigte KI-Laufzeitbudgets finanzieren.
Dabei wird gerade nicht behauptet, der individuelle Kauf habe diesen gemeldeten Nettoerlös
erzielt. Ein Kunde kann aus bereits vorhandenen Erlösen finanziert werden; das setzt genügend
belegtes, noch nicht verteiltes Netto voraus. Fehlende Mittel bleiben eine Sperre, kein Betreiberzuschuss.

Die Begriffe bleiben getrennt:

| Feld / Begriff | Bedeutung |
| --- | --- |
| `reportedNetEurMicros` | Im authentifiziert importierten Bericht ausgewiesenes EUR-Netto |
| `allocatedNetEurMicros` | Davon für einen geprüften Laufzeitvertrag belegter Finanzierungsbetrag |
| `creditedEurMicros` | Davon freigegebenes KI-Budget innerhalb bestehender Leistungsgrenzen |
| `reservedEurMicros` | Für angenommene KI-Vorgänge konservativ reservierter Betrag |
| `payoutConfirmed=false` | Kein Nachweis eines Bankeingangs; weder Gewinn noch Steuerabschluss |

Im Kunden-Finanzierungsdatensatz wird ausdrücklich **kein** vermeintlich individuell erzieltes
`netEurMicros` erzeugt. Jahresbudgets bleiben zusätzlich durch die bisherigen Monatsgrenzen begrenzt.

## Freigabevoraussetzungen und Betragsrechnung

Die internen Factories `createAppleAllocationApproval` und `createAppleNetAllocator` laufen nur
mit injiziertem `enabled === true`. Es gibt keinen neuen öffentlichen Functionexport, Timer,
aktiven Importauftrag oder automatischen Kundentop-up. Der inzwischen lokal vorbereitete
Owner-Einstieg ist noch nicht installiert oder mit einem aktiven Transport verbunden.

Eine spätere private Serveranbindung benötigt `adminConfig/appleNetAllocationPolicy`:

| Pflichtfeld | Vertrag |
| --- | --- |
| `schemaVersion`, `enabled`, `currency` | `1`, ausdrücklich `true`, ausschließlich `EUR` |
| `revision`, `vendorNumber` | Geprüfte Revision und tatsächlicher eigener Vendor |
| `mode` | `pooled_verified_same_product` |
| `fundingBasis` | `reported_net_not_bank_payout` |
| `productIds` | 1–16 eindeutige geprüfte eigene Produktkennungen |
| `reportReserveEurMicros` | Ausdrücklich festgelegte nichtnegative Berichtsreserve, keine Nullannahme |
| `maxReportAllocationEurMicros` | Positiver Gesamtverteilungsdeckel |
| `maxSingleAllocationEurMicros` | Positiver Deckel je Laufzeit, höchstens Gesamtdeckel |
| `maxAllocations`, `maxReportAgeDays` | 1–1000 Zuteilungen; 1–366 Tage für neue Freigaben |

Hier werden **keine echten Zahlen dieser Policy** genehmigt/eingetragen. Die vorhandene
Schema-2-KI-Policy muss ebenfalls aktiviert und wirtschaftlich geprüft sein. Ihr vollständiger
relevanter Inhalt wird gehasht, nicht nur ihre Revisionsbezeichnung.

Der Server berechnet selbst, in ganzzahligen EUR-Mikroeinheiten:

```
Verteilungslimit = min(EUR-Berichtsnetto − Berichtsreserve, Gesamtdeckel)
Produktlimit    = max(0, EUR-Netto dieses Produkts)
Belegung       = max(KI-Laufzeitbudget + Betriebsreserve + Refundreserve, Netto-Mindestschwelle)
```

Jede Belegung muss gleichzeitig in das unverbrauchte Berichts- und Produktlimit passen.
Negative EUR-Zeilen anderer erfasster Produkte reduzieren das Gesamtlimit. Fremdwährungen
werden nicht geschätzt/umgerechnet. Berichte mit ausgelassenen unbekannten Produkten werden
nicht freigegeben, damit möglicherweise negative Zeilen nicht still aus dem Pool verschwinden.
Das ist keine Bankauszahlungs-/Gesamtliquiditätsgarantie über Währungen hinweg.

## Atomare Freigabe und Vergabe

1. **Bericht bereitstellen:** Der vorhandene authentifizierte Importweg legt einen unveränderten
   Originalbericht, Versionen und ein kleines `storeProceedsReportGates`-Dokument ab. Der Bericht
   selbst bleibt `fundingAllowed=false` / `customerAttribution=unresolved`.
2. **Owner-Freigabe:** Aktueller Owner und Kontolebenszyklus werden in der Transaktion gelesen.
   Erforderlich sind Request-ID, Berichtskennung/-hash, erwartete Policyrevision, vollständige
   erwartete Allokations-/KI-Policyhashes und beide ausdrücklichen Bestätigungen für Poolmodell
   und fehlenden Banknachweis. Eine Änderung zwischen Prüfung und Freigabe wird abgelehnt.
3. **Quellen binden:** Berichtssaldo und Produktkohorten werden einmalig angelegt. Zusätzliche
   Claims pro Vendor/Produkt/exaktem Fiskalzeitraum verhindern einen zweiten Pool für dieselbe
   Quelle unter einem anderen Abfragemonat, Titel oder Dateiformat. Höchstens 200 unterschiedliche
   Fiskalquellen je Freigabe; größere oder aufgeteilte Quellen benötigen eine eigene Prüfung.
   Das ersetzt keine Prüfung des echten Apple-Fiskalkalenders oder beliebig überlappender Berichte.
4. **Laufzeit finanzieren:** Frischer Owner-/Zielkontostatus, aktuelle kanonische Produktions-
   Appleberechtigung und zwingendes `expectedPeriod` werden verglichen. Gesperrte KI-Konten,
   Team-/Ownerkonten, andere Anbieter, Sandbox oder abweichende Käufe erhalten nichts.
5. **Gemeinsamer Commit:** Bericht + Produkt werden belastet; privates Laufzeitguthaben,
   globaler Kaufclaim, Allokationsbeleg, Evidenzclaim und requestgebundenes Journal entstehen
   gemeinsam mit Lebenszyklusbarrieren. Kein externes API-/Modell-IO innerhalb der Transaktion.

Transaktionen müssen alle Lesevorgänge vor ihren Schreibvorgängen ausführen; konkurrierende
Änderungen werden erneut geprüft. [Firestore: Transaktionen](https://firebase.google.com/docs/firestore/manage-data/transactions).

Gleiche sowie neue Wiederholungs-IDs füllen einen bestehenden Kauf nicht erneut auf.
Neue Retry-IDs werden an dieselbe Zuteilung gebunden und können nicht später umgezielt werden.
Fehlende Teilzustände, gelöschte Guthaben oder geänderte Belege verlangen Prüfung, keine Reparatur
durch neue Gutschrift. Eine erneute Ownerfreigabe setzt nie Zähler zurück.

## Korrekturen und Verbrauchsschutz

Eine geänderte Berichtsdatei oder ein geänderter Produktscope setzt das kleine Berichtsgate
atomar auf `review_required` und ändert seine Revision. Das stoppt neue Vergaben. Zusätzlich liest
jede entsprechende KI-Reservierung Quelle, Produktkohorte, Gate, aktuelle Verteilungspolicy und
privaten Allokationsbeleg **innerhalb derselben bestehenden KI-Annahmetransaktion**.

Eine Korrektur, deaktivierte/geänderte Policy oder ungültige Belegbindung stoppt damit auch den
weiteren Verbrauch bereits daraus finanzierter Laufzeiten. Kein Paid→Betreiber-Fallback, kein
Benutzerscan und kein stilles Nullsetzen. Replay der ursprünglichen Datei hebt keine Sperre auf.

Eine reine Altersgrenze der Quelle stoppt dagegen nur **neue** Vergaben: ein schon korrekt
finanziertes Jahresabo verliert nicht nach 30 Tagen sein Jahresbudget. Seine eigene Berechtigung,
Monats-/Laufzeitgrenzen und aktuelle Quellen-/Policysperren gelten weiterhin.

Schon angenommene/laufende Modellaufrufe lassen sich durch eine spätere Korrektur nicht
rückwirkend stoppen oder unbezahlt machen. Erstattungen, Reserven, echte Auszahlungen und
Neuordnung gesperrter Quellen benötigen kontrollierte Abstimmung. Keine automatische
Umbuchung, keine Guthabenlöschung und keine pauschale Wiederfreigabe vorbereitet.

## Privatheit und Betriebskosten

Alle neuen Berichts-/Saldo-/Freigabe-/Fiskalclaim-/Allokationspfade sind für direkte Clients
einschließlich Owner gesperrt. Eine spätere Owneroberfläche muss über einen gesondert gesicherten
Serverweg arbeiten. Finanzclaims dürfen nicht mit einer gewöhnlichen Cachebereinigung verschwinden.

Die Vergabe braucht keine neuen Anbieteraufrufe. Eine neue Vergabe liest ungefähr 15 kleine
Dokumente und schreibt bis zu 9; die Quellenfreigabe ist auf 200 Fiskalclaims plus kleine
Konfigurationen/Kohorten begrenzt. Nachgelagerte finanzierte KI-Reservierungen brauchen 5
zusätzliche Quellen-/Beleglesevorgänge gegenüber dem bisherigen Finanzierungsabgleich, aber
keinen großen Reportdownload. Konflikte können Firestorevorgänge wiederholen. Diese Begrenzungen
sind **kein globaler Eurodeckel**. Produktionspreise, tatsächliche Aufrufzahlen und Monitoring
bleiben vor einer Aktivierung abzunehmen; Betreiber-/Modelllimits wurden nicht erhöht.

## Lokale Nachweise / ausdrücklich nicht nachgewiesen

Erfundene Daten, reine Speicherdoubles und lokales `demo-skydown-catalog` auf Emulatorport 8187:

- 234 lokale Nodefälle erfolgreich, darunter 26 neue Apple-Allokationsfälle.
- 57 Firestore-Emulatorfälle erfolgreich, darunter 12 neue Apple-Allokationsfälle.
- 97 Quellguards und Syntaxprüfung von 123 Produktionsmodulen erfolgreich.
- Parallelvergaben, letzte freie Mittel, Wiederholung, Halbzustände/Rollback, Reportkorrektur,
  gefälschte Belegbindung, Policyänderung, Account-/Rollenwechsel, Jahreslaufzeit und private Rules.
- Evidenz: `/Volumes/SkyOS-Workspace/IDE/CI-2026-11-06/apple-net-allocation/`.
- Build-10060-IPA-/AAB-SHA256 identisch mit dem vorherigen Kontrollstand.

Nicht nachgewiesen: tatsächliche Appleerlöse/-rechte, Auszahlung, echte Refundereignisse,
Kundenmigration, aktive Policies, Cloudabnahme oder Store-/Geräteverhalten. Keine Installation,
kein Commit/Push/Actionslauf, keine Liveänderung. [Spätere Aktivierung](../release/store-net-import-activation-runbook.md).
