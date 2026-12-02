# KI-Budgetvertrag: Monat und Jahr — lokale Implementierung

Folgecheckpoint: [Nettoerlöspools und gemeinsame atomare Annahme](ai-funded-pools-atomic-admission-2026-11-06.md).
Der dortige zusätzliche Finanzierungsmodus verlangt neben den hier beschriebenen Kostenannahmen
auch tatsächlich geprüfte Nettoerlösbestände und explizite Refundreserven. Er ist nicht aktiviert;
die nachfolgenden Zahlen dokumentieren den ursprünglichen Monats-/Jahrescheckpoint.

Stand: 06.11.2026. Nur lokale Quellen auf externer SSD, auf `main`, uncommitted. Kein Gitpush, keine GitHub Actions, Installation, Store-/Cloud-/Rulesänderung, keine echten Käufe oder Modellaufrufe. Build 10060 wird nicht ersetzt. Der neue Vertrag wird nicht in eine Livekonfiguration geschrieben.

## Was der Vertrag bedeutet

Storezahlung und KI-Verbrauch sind zwei getrennte Freigaben. Ein bestätigter Kauf ist noch kein unbegrenzter Modellzugang. Der neue Schema-2-Vertrag begrenzt sowohl jeden Nutzungsmonat als auch die gesamte belegte bezahlte Laufzeit. Ein Jahresabo gibt deshalb nicht zwölf Monatsbudgets sofort frei. Nicht verbrauchte Monatsmengen werden weder angespart noch vorgezogen.

Das Nutzungsmonat beginnt am ersten **belegten Kaufzeitpunkt**, nicht am ersten Appstart oder Kalendermonat. Der ursprüngliche UTC-Anker bleibt privat pro Konto erhalten, auch bei Verlängerung, Laufzeit-, Produkt-, Plan- oder Anbieterwechsel. Der 31. Januar führt beispielsweise zum letzten Februartag und danach wieder zum 31. März, bei identischer UTC-Uhrzeit. Zeitumstellung und Gerätezeit beeinflussen den Serververtrag nicht.

Monatszähler liegen unter einer stabilen Konto-/Anker-/Monats-ID. Auch ein wirklich neu bezahltes Produkt erzeugt im selben Nutzungsmonat keinen leeren Zähler. Ein höherer genehmigter Plan kann eine höhere Grenze haben, bereits verbrauchte Beträge/Mengen werden aber angerechnet. Ein niedrigerer Plan kann sofort ausgeschöpft sein. Es gibt keine automatische Prorationsgutschrift oder Rückzahlung.

Zusätzlich wird ein Laufzeitzähler anhand der belegten Provider-/Produkt-/Bestell-/Periodenidentität geführt. Bei Jahresabos darf dessen Budget höchstens zwölf Monatsbudgets umfassen. Das verhindert ein dreizehntes volles Budget, wenn ein alter Kontoanker und eine neue Jahreslaufzeit nicht genau zusammenfallen. Das aktive Store-Entitlement und die nachgewiesen finanzierte Laufzeit müssen beide noch gültig sein; eine Grace-Verlängerung allein erzeugt kein unfinanziertes zusätzliches KI-Kontingent.

## Verifizierte Nachweise statt erfundener Perioden

- Apple: bereits signatur- und kontogeprüfte Transaktion; aktuelles `purchaseDate`, `expiresDate`, Transaktions-/Produktkennung sowie positiver signierter EUR-Preis. Nicht `originalPurchaseDate`. Sandbox, widerrufene/ersetzte Transaktionen und nicht gesondert kalkulierte Angebote geben kein neues Budget frei. Apple dokumentiert die Transaktionsdaten und deren Preis-/Datumsfelder in [JWSTransactionDecodedPayload](https://developer.apple.com/documentation/appstoreserverapi/jwstransactiondecodedpayload).
- Google: aktueller aktiver Produktionszustand aus `subscriptionsv2` **plus** passende verifizierte Bestellung aus `orders.get`. Bestell-ID, gehashter Kauftoken und exakte Produktkennung müssen übereinstimmen. Nur ein bezahltes, verarbeitetes einzelnes Basispreis-Line-Item mit positivem EUR-Betrag ist in diesem Vertrag eingepreist. Das ursprüngliche `SubscriptionPurchaseV2.startTime` ist kein erneuerter Monatsbeginn. [Google: SubscriptionPurchaseV2](https://developers.google.com/android-publisher/api-ref/rest/v3/purchases.subscriptionsv2).
- Googles Bestellperioden sind ein **Abrechnungssnapshot**, kein eigenständiger Nachweis für aktuellen Zugang. Der interne Finanzierungszähler verwendet diesen Snapshot; der aktuelle Zugriff bleibt zusätzlich durch das aktuelle Aboablaufdatum begrenzt. Erstattungen, ungeklärte Bestellungen, Fremdwährungen, unbekannte Preisphasen und Multi-Item-Fälle werden nicht als bezahlt geraten. [Google: Order und SubscriptionDetails](https://developers.google.com/android-publisher/api-ref/rest/v3/orders).
- Stripe-/RevenueCat-Finanzierungsbelege werden im Schema-2-Vertrag nicht aus alten Profilwerten abgeleitet. Ohne passenden unterstützten Nachweis bleibt diese kostenpflichtige KI-Freigabe geschlossen. Der bestehende Schema-1-Pfad bleibt erhalten; es findet keine automatische Kundenmigration statt.

Gespeichert wird nur ein normalisiertes `paidAiPeriod` mit Quelle, Provider, Produkt, Bestellreferenz, Start/Ende und positivem EUR-Bruttobetrag. Keine rohen Kauftokens, kompletten Bestellantworten, Käuferadressen oder signierten Transaktionspayloads im Budgetvertrag. Der eigene Kunde kann seinen kanonischen Berechtigungsdatensatz lesen; private Nettoannahmen, Reserven und Kostengrenzen liegen ausschließlich in gesperrten Unterkollektionen.

## Preis-/Kostenvertrag ohne stille Preiserfindung

`adminConfig/aiPaidPolicy` muss ausdrücklich `enabled: true`, `schemaVersion: 2`, `currency: EUR` und eine gültige Revision tragen. Zusätzlich bleibt die vorhandene Serverflag `AI_PAID_POLICY_V1_ENABLED=true` notwendig. Der historische Flagname gilt auch für den vorbereiteten Nachfolger; hier wird er nicht gesetzt. Der Autorisierungseinstieg wendet den Paid-Zweig nur auf Creator-/Studio-Routen an, nicht auf Free-/Staff-Routen. Deren vorhandene Tages-, Routing- und Betreibergrenzen werden nicht abgeschaltet.

Jeder Plan benötigt ein positives monatliches `budgetEurMicros`, explizite Ganzzahlkontingente für Text/Bild/Agent und exakt eingepreiste Provider-/Modellrouten mit positiver Reservierungsuntergrenze. Null Kontingent bedeutet gesperrt, nicht unbegrenzt.

Jedes Produkt braucht genau einen passenden Datensatz mit:

| Feld | Verbindliche Bedeutung |
| --- | --- |
| `provider`, `productId`, `billingPeriod` | Exakte Storezuordnung; `monthly` oder `yearly`, kein Namensraten |
| `termsVersion`, `economicsReviewed` | Geprüfter Leistungsstand und ausdrücklich bestätigte Wirtschaftlichkeitsannahmen |
| `minimumGrossEurMicros` | Mindestens belegter EUR-Bruttobetrag; kein unbekannter Gratis-/Rabattfall |
| `netRevenueFloorEurMicros` | Konservativ geprüfte Nettoerlösuntergrenze nach relevanten Abzügen, nicht aus Brutto gleichgesetzt |
| `operatingReserveEurMicros` | Nichtnegative Reserve für übrigen Betrieb |
| `termBudgetEurMicros`, `termQuotas` | Gesamte finanzierte Laufzeitgrenzen, höchstens 1× bzw. 12× die Monatsgrenzen |

Der Validator verlangt `termBudget ≤ Nettoerlösuntergrenze − Betriebsreserve` und `Nettoerlösuntergrenze ≤ Mindestbrutto ≤ belegtes Brutto`. Die Nettoannahme bleibt eine explizite geprüfte Betreiberannahme; die Implementierung berechnet keine echten Storegebühren/Steuern aus einem Namen oder pauschalem Prozentsatz. Unbekannte/ungültige Werte verweigern die Freigabe. Testpreise in Fixtures sind erfunden und kein Preisvorschlag für Kunden. Keine Storepreise oder bestehenden Kundenverträge werden hier geändert.

Beim ersten angenommenen Request einer belegten Laufzeit wird der vollständige relevante Vertragsstand privat festgeschrieben. Eine spätere Änderung von Revision, Preisen, Kontingenten, Routen oder Reserven überschreibt ihn nicht stillschweigend: derselbe Zeitraum verlangt dann eine kontrollierte Migration. Dokumentreihenfolge ist dabei irrelevant. Eine neue belegte bezahlte Laufzeit kann neue genehmigte Bedingungen erhalten, behält aber den Kontomonatsanker und die bereits verbrauchten Monatsmengen.

## Atomare Speicherung und Wiederholung

`paid-ai-period` / `paid-ai-terms` / `paid-ai-allocation` enthalten SDK-freie Regeln. `paid-ai-allocation-store` nutzt ausschließlich die injizierte Firestoretransaktion des bestehenden Autorisierungseinstiegs. Er liest aktuellen Nutzer, Löschbarriere, Policy, kanonisches Entitlement, Anker, festgeschriebene Bedingungen, Monats-/Laufzeitzähler und stabile Anfrage-ID, bevor irgendein Write oder Modellaufruf erfolgt.

| Privater Pfad unter `users/{uid}` | Zweck |
| --- | --- |
| `aiPaidContracts/anchor` | Unveränderter ursprünglicher UTC-Kontoanker |
| `aiPaidTerms/{termHash}` | Festgeschriebener genehmigter Vertragsstand der belegten Laufzeit |
| `aiPaidBudgets/{windowHash}` | Gemeinsam angerechneter monatlicher Verbrauch |
| `aiPaidTermBudgets/{termHash}` | Zusätzlicher Laufzeitgesamtverbrauch |
| `aiPaidRequests/{requestHash}` | Dauerhafte Wiederholungssperre, auch nach Verlängerung |

Die Reservierung, beide Zähler, gegebenenfalls neue Bedingungen/Anker und der Lifecycle-Konfliktmarker werden zusammen mit den bestehenden Tages-/Globalzählern atomar geschrieben. Ein paralleler Request muss den neuen Verbrauch erneut lesen. Ein Fehler rollt alle Writes zurück. Eine bereits angenommene Anfrage-ID autorisiert keinen zweiten Modelllauf. Fehlgeschlagene angenommene Läufe behalten ihre Kostenreservierung konservativ; keine ungeprüfte Erstattung.

Direkte Kunden- **und Owner-Clients** dürfen die neuen privaten Pfade weder lesen noch verändern. Bestehende rekursive Kontolöschung des Userbaums umfasst sie. Keine TTL, kein Cleanupjob und keine vorzeitige Löschung der Anker-/Verbrauchs-/Idempotenzdaten werden eingeschaltet. Bestehende Schema-1-Verbrauchszähler ohne Schema-2-Anker verhindern eine automatische leere Neuanlage: kontrollierte Migration statt Budgetreset.

## Google-Kaufbestätigung bleibt von Kostendaten getrennt

Nur bei explizit aktiver Kostenflag und aktiver Schema-2-Policy kommt ein zusätzlicher begrenzter `orders.get`-Aufruf hinzu. Fehlende Rechte oder ein unklarer Finanzierungsnachweis verhindern **nicht** die Bestätigung eines sonst korrekt verifizierten Kaufs. Stattdessen bleibt das neue KI-Budget geschlossen; ein tokenfreier Owner-Prüffall wird gemeinsam mit dem sicheren Finanzbestand gespeichert. Ein später erfolgreicher verifizierter Abgleich kann nur den fehlenden Nachweis ergänzen, ohne individuelle Kontolimits erneut auf Planstandard zu setzen. Bereits vorhandene gültige identische Nachweise werden bei einem fehlgeschlagenen erneuten Kostenlookup nicht gelöscht.

Das ist kein automatischer unendlicher Kosten-Retry und keine automatische Supportauflösung: vorhandene Prüffälle bleiben zur kontrollierten Nachbearbeitung sichtbar. Ein erfolgreich bestätigter Kauf kann deshalb vorübergehend bezahlten KI-Zugang mit Klärungsbedarf haben; dieser UX-/Supportfall muss vor Verkaufsfreigabe verständlich erklärt werden.

RTDN reserviert jetzt konservativ **vier** API-Aufrufe je Versuch: aktuelles Abo, gegebenenfalls Bestellung, Bestätigung und erneutes Abo. Das explizite Tageslimit liegt deshalb zwischen 4 und 300; höchstens drei Verarbeitungsversuche. Auch ein günstigerer Versuch verbraucht die volle Reservierung. Keine neuen Scheduler, Modellaufrufe, Webhooks oder Cloudressourcen.

Firestoreaufwand im Schema-2-Request: zu den bisherigen Nutzer-/Policy-/Entitlement-/Lifecycle-Lesevorgängen kommen ein Ankerread und vier gezielte Dokumentreads; ohne Anker einmal eine auf einen Treffer begrenzte Migrationsabfrage. Erfolgreich geschrieben werden Monats-/Laufzeitzähler, Anfrage und Lifecycle, bei Erstaufnahme zusätzlich Anker und Bedingungen. Auch abgewiesene Transaktionen und Retries können Reads kosten. Diese Maßnahmen sind **kein globaler Firebase-/Provider-Eurodeckel**, keine Rechnung und keine garantierte Gewinnkalkulation.

## Lokale Nachweise und Betriebsgates

Reproduzierbare Nachweise liegen unter `/Volumes/SkyOS-Workspace/IDE/CI-2026-11-06/paid-ai-allocation/`. Nur synthetische Belege, Fake-Provider und explizit lokale `demo-`Firestoreemulatoren; keine Auth-/Play-/Apple-/Modell-/Kundenänderung. Geprüft werden Monats-/Jahreslimits, UTC-/Schaltjahrgrenzen, kein Vorziehen/Aufsparen, Gesamtdeckel, Produkt-/Anbieterwechsel, feste Bedingungen, Duplikate, Parallelität, Rollback, fehlender Finanzierungsnachweis, private Rules und Google-Abschluss bis KI-Reservierung.

Abschlussnachweise dieses Durchgangs:

- **148 lokale Node-Testfälle** bestanden, keine fehlgeschlagen/übersprungen (`node.log`). Enthalten sind 29 neue Vertrags-/Quellkompositionsfälle und die bestehenden Paid-AI-/Perioden-/RTDN-/Admission-/Account-/Securityregressionen.
- **34 Firestore-Emulatorfälle** bestanden: elf neue Vertrags-/Transaktionsfälle, acht bestehende Paid-AI-Fälle, acht RTDN- und sieben Admissionfälle. Emulator ordnungsgemäß beendet (`emulator.log`). Erwartete `PERMISSION_DENIED`-Meldungen stammen aus den ausdrücklich negativen Rulesfällen, nicht aus fehlgeschlagenen Tests.
- **94 registrierte statische Guards** erfolgreich, **104 Backend-Produktionsmodule** syntaktisch geprüft; keine Providerinitialisierung daraus abgeleitet (`static.log`, `backend-syntax.log`). `git diff --check` ohne Befund.
- Keine nativen Quellen in diesem Durchgang geändert oder kompiliert; kein Commit/Push. Branch `main`, letzter Commit weiterhin `78b2a292`. Bestehende andere Änderungen erhalten.

Releaseartefakte unter `/Volumes/SkyOS-Workspace/IDE/Release-1.0.8-10060/` erneut nur gelesen, SHA-256 unverändert:

| Datei | SHA-256 |
| --- | --- |
| `export/22kydwn.ipa` | `73c5fee84da7a8c4006f97a64f90d23bbf2e4f226a53d72b200ec1890636afb9` |
| `android/androidApp-release.aab` | `9b238f34e5ecfffde438d26b90fa1274afc93a8f4a70025c491e21fec8a0cca5` |

Vor **separater späterer Aktivierung** bleiben erforderlich: echte genehmigte Produkt-/Netto-/Routenwerte, verständliche Anzeige des monatlich freigegebenen Leistungsumfangs und Vertragsmigration, Google-`orders.get`-Rechte, echte Store-/Refund-/Restore-/Cloudabnahme, geprüfter Umgang mit Angeboten/Fremdwährungen/Altbelegen und kontrollierte Supportauflösung. Schätzreservierungen müssen zu maximalen Modellkontexten/Ausgaben/Tools passen; Kosten-Reconciliation und ein globaler Eurodeckel werden hier nicht erfunden. Native Darstellung wurde nicht verändert oder neu kompiliert. [RTDN-Betriebscheckliste](../release/google-play-rtdn-activation-runbook.md).
