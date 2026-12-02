# KI: getrennte Finanzierung, gemeinsame atomare Annahme

Folgecheckpoint: [tatsächliche Apple-/Google-Nettoquellen](store-net-revenue-preparation-2026-11-06.md).
Provideradapter und private Importjournale sind dort lokal vorbereitet, nicht aktiviert.
Google-Ordernetto kann dem Recorder sicher übergeben werden; Apples aggregierte Finanzberichte
werden ohne belegte Kundenzuordnung ausschließlich zur Prüfung abgelegt, nicht gutgeschrieben.

Stand 06.11.2026. **Lokale Implementierung, nicht aktiviert.** Keine Installation, Store-/Cloud-/Rulesbereitstellung, Gitpush, GitHub Actions, echte Käufe, Modellaufrufe oder Änderungen an Livekonten. Build 10060 bleibt unverändert. Bestehende andere Änderungen auf `main` werden erhalten.

## Ergebnis für Betreiber und Nutzer

| Route im ausdrücklich aktivierten Finanzierungsmodus | Finanzierungsquelle | Verhalten bei fehlenden Mitteln |
| --- | --- | --- |
| Bereits zugelassene kostenlose/Team-/Owner-Textnutzung | Vorhandener gemeinsamer Betreiber-Textpool, unverändert 2 € Reservierungsgrenze/UTC-Kalendermonat und 0,03 € je begrenztem Textlauf | Ablehnen, kein Zugriff auf Kundenguthaben |
| Nicht-Staff-Konto mit Creator-/Studio-Entitlement | Eigener beleggebundener privater Nettoerlösbestand **und** genehmigte Monats-/Laufzeitkontingente | Ablehnen, niemals auf Betreiber-/Teamgeld zurückfallen |
| Andere unbepreiste Betreiberroute | Keine stillschweigende neue Quelle | Im neuen Modus geschlossen statt aus Textbudget querfinanziert |

Ein Staff-Konto bleibt in der Betreiberroute, auch wenn ein altes Abo im Profil steht. Die vorhandenen Auth-, Feature-, App-Check-, Rollen- und Zugangsprüfungen bleiben davor wirksam. Das ist **keine neue öffentliche Free-KI-Freischaltung**: der bisherige allgemeine Nicht-Staff-Zugangscheck verlangt weiterhin ein aktives Abo; die Kostenroute unterstützt einen später ausdrücklich zugelassenen Free-Zugang, öffnet ihn aber nicht von sich aus. FAQ und Nutzerchat werden nicht als Modellanfragen umgedeutet.

Der Betreiber-Textpool wird nicht erhöht, aus Verkäufen automatisch nachgefüllt oder in einen Rechnungsdeckel umbenannt. Auch 5-€-Betriebsziel, alter separater Ownerguard und bestehende Tages-/Missbrauchsgrenzen bleiben unverändert. Vollständig belegte Paid-Textnutzung ist nicht mehr an die 66 Betreiber-Textläufe gebunden; ihre Ausgaben müssen stattdessen aus ihrem eigenen bestätigten Nettoerlösbestand gedeckt sein.

## Eine Annahme statt zwei unabhängiger Abbuchungen

Der bestehende `authorizeAiUsage`-Transaktionsblock ruft jetzt den injizierten `prepareAiFundingAdmission` auf. `generateAiText` startet danach **keine zweite eigenständige Textreservierung** mehr. Der besondere begrenzte Textpfad wird nur durch einen internen Serverparameter markiert, nicht aus einem vom Client behaupteten Provider-/Budgettyp abgeleitet. Modell, Provider, EUR-Schätzung und Reservierungsuntergrenze werden für diesen Pfad zusätzlich geprüft.

Vor Writes werden aktuelles Konto/AI-Pause, aufgelöste Rolle, kanonischer Plan, Löschbarriere und dauerhafte Anfrage-ID geprüft. Stimmt die aktuelle Rolle oder der aktuelle Plan nicht mit dem ursprünglichen Serverkontext überein, wird abgebrochen. Die Poolentscheidung stammt aus diesen Daten; ein bezahltes, abgelaufenes oder ungeklärtes Konto wird nicht einfach als kostenlose Route behandelt.

Danach werden die erforderlichen Reservierungen vorbereitet, noch **nicht** geschrieben:

- Betreiber-/Kompatibilitätsroute: unveränderter Text-Monatsledger plus dessen vorhandene Anfrage-Deduplikation; gegebenenfalls bisheriger privater Paid-Vertrag.
- Erlösroute: genehmigter Schema-2-Vertrag, Konto-Monatsanker, festgeschriebene Bedingungen, Monats-/Laufzeitzähler, tatsächlicher Netto-Finanzierungsbestand und globale Belegzuordnung.
- Beide: dauerhaft gehashte Anfragekennung unter `aiRequestAdmissions`, bestehende Account-Lifecycle-, Owner-, Tages-, Mengen- und Missbrauchsprüfungen.

Erst nach allen erfolgreichen Elternprüfungen schreibt `commit()` in **derselben Firestoretransaktion** Reservierungen und die bisherigen Tages-/Global-/Monatszähler. Scheitert eine spätere Prüfung oder ein Write, bleiben beide Kontingente, Finanzierungsbestand und Betreiberpool unverändert. Bestehende separate Ablehnungs-Audits dürfen weiterhin außerhalb dieses finanziellen Commits entstehen. Firestore verlangt Reads vor Writes und kann Transaktionen wiederholen; die Vorbereitung enthält keine Provideraufrufe oder externen Seiteneffekte. [Firebase: Transaktionen](https://firebase.google.com/docs/firestore/manage-data/transactions).

Der bisherige Betreiber-Tages-Burnwert wird bei erlösfinanzierter Nutzung weder belastet noch als Betreiber-Kostensperre verwendet. Allgemeine tägliche Mengen-/Missbrauchsgrenzen bleiben bestehen. Gesamt-/Planstatistiken erhalten weiterhin die geschätzten Anfragemengen; sie sind kein echtes Billingkonto und dürfen nicht mit Betreiber-Eigenzuschuss gleichgesetzt werden.

Die normalisierte Anfrage-ID wird einmal pro Serveraufruf bestimmt und für alle Teilreservierungen verwendet. Neue dauerhafte Annahmemarker blockieren Wiederholungen auch über Kalenderwechsel oder Poolwechsel. Bereits vor dieser Änderung nur monatlich gespeicherte Altmarker werden nicht durch Scans erfunden: bekannte Marker im aktuellen alten Textfenster sowie private alte Paid-Anfrage-IDs bleiben wirksam, vollständige historische Migration ist separat zu prüfen. Alte Clients ohne ID erhalten eine neue Server-ID; identische Inhalte in zwei solchen Requests sind nicht automatisch dieselbe Anfrage.

## Nettofinanzierung: strikte interne Importgrenze

`createVerifiedFundingRecorder` ist ein **interner Speicheradapter für bereits extern geprüfte, korrekt dem Konto und Kauf zugeordnete Nettoerlöszeilen**. Er ist kein Callable, Webhook, Owner-UI-Top-up und keine Prüfung der Echtheit eines Finanzberichts anhand seiner Zeichenfolge. Das Backend exportiert keinen Endpunkt, mit dem ein Kunde oder Owner-Client selbst einen Betrag als bestätigt einstellen kann.

Zugelassene Quellverträge sind `apple_financial_report` und `google_reconciled_proceeds`: unterstützt wird eine konkret abgeglichene EUR-Nettozeile mit eindeutiger `evidenceId`, Produkt, Provider, Bestellreferenz, Zustand und Zeitstempel. Der sichere Importer muss davor Echtheit, Betrag, Bezugsperiode, Kontoattribution und die Eindeutigkeit der **einzelnen** Zeile prüfen. Ein aggregierter Monatsreport oder eine Banküberweisung darf nicht mit vollem Betrag mehreren Bestellungen zugeordnet werden. Brutto-IAP-Preise, historische Preislistenproceeds, bloße Aboaktivität, kostenlose Angebote und umbenannte Schätzwerte sind keine solchen Nachweise.

**Es ist in diesem Schritt noch kein echter Apple-/Google-Finanzimporter angeschlossen oder ausgeführt.** Bis ein solcher Nachweis kontrolliert eingebracht wird, bleibt Paid-Finanzierung geschlossen. Der Adapter wird lokal nur mit erfundenen abgeglichenen Zeilen geprüft. Apples Finanzübersicht unterscheidet Erlöse und Zahlungen; Googles Orders können Nettoerlösinformationen liefern, sind aber nicht automatisch eine Bestätigung des Bankeingangs. Diese Unterschiede darf ein späterer Importer nicht überspringen. [Apple: Payments and Proceeds](https://developer.apple.com/help/app-store-connect/getting-paid/view-payments-and-proceeds), [Google: Orders](https://developers.google.com/android-publisher/api-ref/rest/v3/orders).

Der Importer speichert auf die genehmigte Laufzeit begrenztes KI-Guthaben nur, wenn:

1. der aktuelle kanonische Kauf und der Schema-2-Vertrag passend und gültig sind;
2. EUR-Netto tatsächlich vorliegt, positiv ausreichend ist und den belegten Bruttobetrag nicht übersteigt;
3. die genehmigte Betriebsreserve und eine ausdrücklich eingetragene `refundReserveEurMicros` (Ganzzahl, auch bewusst 0 zulässig, niemals fehlend als 0) berücksichtigt sind;
4. `KI-Gutschrift + Betriebsreserve + Erstattungsreserve ≤ bestätigtes Netto` gilt und die genehmigte Nettoerlösuntergrenze erreicht wird;
5. weder dieser Providerkauf noch diese Nettoerlöszeile bereits für ein anderes Konto/eine andere Laufzeit verwendet wurden.

Die KI-Gutschrift ist höchstens das genehmigte Laufzeitbudget, nicht automatisch der ganze Erlös. Monatsgrenzen bleiben zusätzlich wirksam; Jahresgutschrift bedeutet keine sofortige Jahresnutzung. Der Kontext aus der vorherigen Monat-/Jahr-Implementierung wird wiederverwendet, nicht neu erfunden.

## Private Bestände und Wiederholungsschutz

| Pfad | Aufgabe |
| --- | --- |
| `users/{uid}/aiPaidFunding/{termHash}` | Bestätigtes Netto, getrennte Reserven, begrenzte KI-Gutschrift, monoton reservierter Betrag, Verfügbarkeit/Sperre |
| `aiFundingReceiptClaims/{receiptHash}` | Ein Providerkauf kann nicht mehrfach oder für ein fremdes Konto gutgeschrieben werden |
| `aiFundingEvidenceClaims/{sourceAndEvidenceHash}` | Eine konkrete Erlöszeile kann nicht zur Finanzierung mehrerer unterschiedlicher Käufe dienen |
| `aiRequestAdmissions/{uidAndRequestHash}` | Neue dauerhafte Wiederholungssperre über Monats-/Poolwechsel |

Diese Pfade sind für direkte Clients einschließlich Owner **weder lesbar noch schreibbar**. Kein Rohkauftoken, Prompt, kompletter Finanzbericht oder Credential wird dort abgelegt. Zuordnungen verwenden UID-/Beleg-/Anfragehashes und eine begrenzte prüfbare Finanzzeilenkennung; Hashes sind Pseudonyme, keine Garantie anonymer Daten.

Parallele identische Nettoimporte erzeugen genau eine Gutschrift. Ein erneuter identischer Nachweis ist idempotent, aber kein Nachfüllen. Fehlender Finanzierungsbestand bei bereits vorhandener Belegzuordnung ist ein Prüffall, kein leeres neues Konto. Geänderte Finanzdaten, Erstattung oder Dispute frieren den vorhandenen Bestand konservativ ein; Wiederholung des ursprünglichen positiven Nachweises hebt die Sperre nicht auf. Veraltete abweichende Zeilen dürfen neuere Zustände nicht überschreiben. Kein automatischer Refund, Reset oder stilles Wiederfreigeben.

Die rekursive Kontolöschung entfernt die privaten Userbestände. Globale Wiederholungsmarker werden hier **nicht** pauschal mitgelöscht, damit eine gelöschte Balance/ein neu angelegtes Konto keine identischen Finanzmittel erneut verbraucht. Aufbewahrung, Finanznachweiszweck und kontrollierte Pseudonymisierung/Erasure dieser Marker müssen vor Livebetrieb festgelegt werden. Keine neue TTL, kein Scan-/Cleanup-/Importscheduler.

## Default-off, Kompatibilität und Grenzen

Die neue Quellenaufteilung benötigt ausdrücklich `AI_REVENUE_FUNDING_ENABLED=true`; Paid-Nutzung zusätzlich den vorhandenen `AI_PAID_POLICY_V1_ENABLED=true` und eine gültige aktivierte Schema-2-Policy. Hier wird nichts davon gesetzt. Ohne neue Finanzierungsflag bleibt die bisherige gemeinsame Textgrenze erhalten, aber ihre vorbereitete Reservierung ist im Quellstand bereits atomar mit der normalen Autorisierung zusammengesetzt. Das ist kein Live-Rollout.

Nicht bepreiste Betreiber-Bild-/Agent-/Toolrouten werden im neuen Modus nicht plötzlich aus dem Textpool bezahlt. Paid-Routen brauchen exakte Preis-/Modellzuordnung, EUR-Schätzung, Kontingente und belegte Finanzierung. Legacy-Endpunkte bleiben bei ausgeschaltetem neuen Modus historischer separater Umfang; aus diesem Schritt folgt keine Freigabe sämtlicher KI-Funktionen.

Der Modellaufruf selbst kann nicht Teil der Firestoretransaktion sein. Nach erfolgreicher Annahme können Abbruch/Providerfehler weiterhin eine konservativ gebundene Reservierung hinterlassen. Kein automatisches Ergebnis-Replay oder ungeprüfter Geldrückfluss. Eine parallel eintreffende Erstattung verhindert neue Annahmen nach ihrer Sperre, stoppt aber nicht garantiert einen bereits laufenden externen Modellaufruf. Noch nicht importierte Erstattungen sind auch keine schon erkannte Sperre.

Geschätzte Kostenreservierungen und spätere bestätigte Erlöse sind verschiedene Daten. Bereits ausgezahlte Erlöse können sich durch Rückzahlungen ändern; Reserven können unzureichend sein. Firebase-, Medien-, Automationskosten und Modellpreis-/Steueränderungen bleiben gesondert zu überwachen. **Keine Zusage „garantiert keine Verluste“ und kein globaler Euro-Rechnungsdeckel.**

## Lokale Nachweise und weitere Freigabe

Evidenzverzeichnis: `/Volumes/SkyOS-Workspace/IDE/CI-2026-11-06/ai-funding-admission/`. Nur injizierte Fake-Nachweise/-Modelle und lokale `demo-`Firestoreemulatoren; keine echten Report-, Zahlungs-, Auth- oder Modellaufrufe. Geprüft werden parallele Gutschriften/Anfragen, ausgeschöpfte Betreiber-/Paid-Bestände, Rollen-/Planwechsel, atomarer Rollback, Wiederaufnahme, fehlende/ungültige Nachweise, Refunds und private Rules.

Abschluss dieses Durchgangs:

- **175 lokale Node-Testfälle bestanden**, keine fehlgeschlagen/übersprungen (`node.log`): neue Finanzierungsfälle und vorhandene Paid-/Perioden-/RTDN-/Admission-/Account-/Security-/Texttransport-/Ownerregressionen.
- **51 Firestore-Emulatorfälle bestanden**, keine fehlgeschlagen/übersprungen (`emulator.log`), inklusive 75 bezahlter Studio-Einheiten trotz ausgeschöpftem Betreiberpool, Konkurrenz, Rollback und eindeutiger Erlöszeilenbindung. Emulator danach beendet. `PERMISSION_DENIED`-Ausgaben stammen aus den erwarteten negativen Rulesfällen.
- **95 registrierte statische Guards erfolgreich**, **107 Produktions-Backendmodule** syntaktisch geprüft (`static.log`, `backend-syntax.log`). Das ist keine Initialisierung der produktiven Functions oder vollständige Abnahme des großen Autorisierungsroots; dessen neue Verbindung ist zusätzlich statisch geprüft, die injizierten Finanzmodule laufen tatsächlich im Emulator.
- `git diff --check` ohne Befund. Änderungen uncommitted auf `main`, letzter Commit weiterhin `78b2a292`; kein GitHublauf, kein neuer App-Build oder Clientwrite.

Geschützte Releaseartefakte unter `/Volumes/SkyOS-Workspace/IDE/Release-1.0.8-10060/` erneut nur gelesen, SHA-256 unverändert:

| Datei | SHA-256 |
| --- | --- |
| `export/22kydwn.ipa` | `73c5fee84da7a8c4006f97a64f90d23bbf2e4f226a53d72b200ec1890636afb9` |
| `android/androidApp-release.aab` | `9b238f34e5ecfffde438d26b90fa1274afc93a8f4a70025c491e21fec8a0cca5` |

Vor Aktivierung bleiben reale prüfbare Nettoerlösquelle und Kontozuordnung (insbesondere Apple-Berichtslaufzeiten/aggregierte Zeilen), Nachweis-/Refundaktualisierung samt geprüftem Wiederfreigabeweg, genehmigte Produkt-/Reserve-/Routenwerte, Bestandsmigration, verständliche Kundenkontingente und echte Store-/Cloud-/Geräteabnahme erforderlich. Der Importadapter setzt einen noch gültigen passenden kanonischen Kauf voraus; verspätete Berichte alter Laufzeiten werden nicht automatisch auf einen neueren Kauf umgebucht. Keine Installation oder Geräteabnahme in diesem Schritt.
