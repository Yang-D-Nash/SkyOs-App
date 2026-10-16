# Übernahme des freigegebenen Planungsrahmens: 15 Pieces

Der Betreiber hat nach Vorlage der konkreten Budgetrechnung deren Übernahme und
das zusätzliche Zurückstellen des HORIZON Tank bestätigt. MAIN Full-Zip bleibt
ebenfalls zurückgestellt. Keine Freigabe zum Öffnen des Shops daraus ableiten:
die Nachfrage hielt den Shop ausdrücklich bis zur abschließenden Freigabe geschlossen.

## Private Kostenänderung

Für die 15 Start-Pieces: unitCost = bisherige Original-/Angebotsreferenz +
5 % FX-Budget (auf Cent aufrunden) + 5 EUR Beschaffungs-/Brandingbudget.
minimumProfitAmount = 10 EUR pro Piece, davon 5 EUR Retouren-/Handlingreserve
und 5 EUR Zielbeitrag. Reserven nicht zusätzlich in unitCost doppelt einrechnen.
Kein finaler Gewinn und keine Belegkostenbehauptung. Alte costReference erhalten;
launchBudgetReference erklärt Originalbetrag, Aufschläge und Betreiber-Planfreigabe.
Schreibweg nur private merchandiseCosts über normale Console-Oberfläche;
keine Lieferantenkosten in öffentliche Produkte oder App-Bundles.

Einzelne Änderungen wurden gegen den erwarteten bisherigen Basiswert geprüft.
Erster MAIN-Hoodie-Update erfolgreich, danach verzögerte Dokumentansicht erkannt;
Fortsetzung wartet auf geladenes Dokument. Abschluss pro Eintrag getrennt prüfen.
Bestehende eigenständige Preispläne würden vor Überschreiben abbrechen.
Tank/Full-Zip-Basiswerte und Produkt-/Variantenverkaufsflags bleiben unverändert.

## Serverplan und Scope

Planwerte profitProtection in commerceSettings:
enabled=true, requireCostData=true, paymentFeePercent=5.5, paymentFeeFixed=0.35,
minimumOrderProfit=10, domesticFulfillmentShippingCost=7.5,
domesticFulfillmentAdditionalShippingCost=4.5. Nur DE ist geplant, keine EU-/INTL-
Kosten erfunden. Dies sind bewusst freigegebene Budgetansätze, keine verifizierten
individuellen Anbieter-Vertragstarife. Kundenversand unverändert 4,90 EUR / kostenlos
ab 199 EUR; bei unzureichendem Beitrag darf der Schutz einen Warenkorb ablehnen.

Backend-Allowlist auf 15 Pieces ohne Tank und Full-Zip reduziert, neues Scope-Label
de-stripe-15-v1. Historisches de-stripe-16-v1 wird während geschlossener Migration
weiter erkannt, aber ebenfalls mit der neuen engeren 15er-Liste geprüft.
Gezielter Rollout submitMerchOrder und startMerchCheckout erfolgreich: beide
Successful update operation, Deploy complete, CLI Exitcode 0.
Log /tmp/skyos-merch-15-scope-deploy-20261016.log. Keine anderen Funktionen/Rules.

## Abschluss der Übernahme

Alle 15 Privatkosten-Updates vom normalen Console-Schreibweg bestätigt (MAIN Hoodie
erster Lauf, weitere 14 Fortsetzung ohne Fehler). Die sieben profitProtection-Felder
einzeln gespeichert; verschachteltes ungespeichertes Formular zuvor verworfen, nachdem
das Console-Rerendering Typzuordnungen geändert hatte. Keine fehlerhafte Zwischenform
persistiert. Maskierter REST-Readback bestätigt alle sieben Werte mit korrekten
Zahl-/Booltypen. EU-/International-Fulfillmentkosten bewusst weiterhin unbekannt.

launchScope im Store auf de-stripe-15-v1 geändert und zurückgelesen,
isOpen=false / launchCostsReviewed=false bestätigt. Individueller Privatkosten-
Readback zusätzlich gegen erwartete Kosten und Mindestbeitrag abgeschlossen:
15/15 exakte unitCost-Werte und minimumProfitAmount=10 bestätigt, kein Fehler.

Shop bleibt
isOpen=false; launchCostsReviewed nicht als komplette Liefer-/Steuer-/Zahlungsabnahme
markieren. Keine Käufe/Produktion/Zahlungen, keine Funktionstests, Installation,
Gitcommit/Push oder App-Store-Veröffentlichung. Statische Grenzen/Syntax bestanden.
