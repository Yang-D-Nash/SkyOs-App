# Merch-Shop: lokaler QM-Zwischenstand

Stand: 13. Oktober 2026. Keine Bereitstellung in Produktion erfolgt.

## Verifiziert

- Aktueller Node-Testlauf: 51 Tests erfolgreich, darunter 12 Shop-/Zahlungs-/Bestandstests.
- Neuer gezielter Emulator-Test erfolgreich: Bei zwei gleichzeitigen Bestellungen des letzten Stücks kann genau eine Bestellung den Bestand reservieren; der Bestand endet bei null.
- Vor der Reservierungserweiterung war der vollständige Emulator-Testlauf mit 101 Tests erfolgreich, inklusive privater Kostendaten und servergeschützter Zahlungsfelder. Nach der Erweiterung vollständigen Lauf erneut ausführen; der erste erweiterte Lauf hatte einen inzwischen behobenen Testadapterfehler. Die Zahlen verschiedener Läufe sind nicht zu addieren.
- JavaScript-Syntax und Swift-Syntax der neuen Adminansicht, des Katalogmodells und des Shop-ViewModels geprüft. Swift-Syntaxprüfung ersetzt keinen vollständigen Build.
- Zahlungsereignisse müssen zur gespeicherten Stripe-Session, zum Betrag und zur Währung passen. Unbezahlter Checkout bestätigt keine Zahlung.
- Gleichzeitige Fehlerereignisse dürfen bestätigte Zahlungen nicht zurücksetzen. Unbekannte Bestellungen führen zu einem wiederholbaren Webhook-Fehler.
- Einkaufskosten werden separat vom öffentlichen Katalog gespeichert. Kategorien-Sichtbarkeit wird serverseitig und in beiden Apps ausgewertet.
- Bestellungen reservieren lokale Produkt-/Variantenbestände in derselben Transaktion wie Bestellung und Finanzbeleg; doppelte Warenkorbzeilen werden berücksichtigt. Ein abgelaufener Stripe-Checkout gibt reservierte Bestände transaktional frei. Zahlungen nach Bestandsfreigabe werden zur Prüfung markiert, nicht automatisch produziert.
- Finanzsummen werden je Währung getrennt dargestellt. Deckungsbeitrag basiert auf hinterlegten Kosten, nicht auf garantierten tatsächlichen Gewinnen.

## Vor einem Release noch erforderlich

### Fortschreibung: Checkout und Löschung koordiniert (ungetestet)

Die nachfolgende vorläufige Einzelprüfung ist um eine gemeinsame transaktionale Barriere für neue Merch-Bestellungen und Kontolöschung erweitert. UID-/aktuelle E-Mail-Bestellungen sowie UID-Finanzbelege werden vor dem Lösch-Claim berücksichtigt. Lösch-/Fehlerzustände lassen keine neuen Bestellungen durch; fehlgeschlagene Bereinigung wird nicht still auf aktiv zurückgesetzt. Beide Apps unterscheiden neue Löschfehler und verlangen eine ausdrückliche Serverbestätigung. Kontowechsel während des Requests wird bei der Sessionbereinigung berücksichtigt.

Implementierung, Grenzen, Wiederaufnahme und neun Gruppen geplanter Nachweise stehen in `docs/account-deletion-commerce-safety.md`. Keine Tests/Builds ausgeführt, keine Cloudzustände verändert. Die vorher dokumentierte Konkurrenzlücke ist damit für die integrierten Bestellerstellungswege im Quelltext bearbeitet, nicht praktisch verifiziert; andere Schreibpfade bleiben separat offen.

### Kontolöschung: vorläufiger Bestellschutz (ungetestet)

Der Backend-Bereinigungspfad prüft vor seiner ersten Löschung auf Bestellungen nach Konto-UID sowie normalisierter aktueller E-Mail (jeweils maximal ein Treffer nötig). Bei Treffern wird `failed-precondition` mit `reason: account_deletion_requires_order_review` zurückgegeben; Profil-/Storage-/Auth-Bereinigung wird nicht gestartet. Beide Clients zeigen für diesen Grund einen DE/EN-Supporthinweis statt der irreführenden erneuten Anmeldung. Der frühere Bestell-Löschhelper und sein Aufruf sind entfernt; `deletedOrders: 0` bleibt als kompatibles Antwortfeld bestehen.

Dies ist bewusst eine vorläufige Sperre, keine endgültige Umsetzung von Aufbewahrung/Anonymisierung oder einer Datenschutz-/Store-Anforderung. Support muss den geprüften Prozess erst erhalten. Auch abgeschlossene Bestellungen führen derzeit zur Sperre. Frühere abweichende E-Mail-Adressen und bereits verwaiste Finanzbelege sind damit nicht vollständig erfasst. Zwischen Prüfung und Bereinigung kann außerdem eine neue Bestellung entstehen; der Bestell-Löschpfad ist zwar entfernt, aber eine gemeinsame Checkout-/Löschsperre fehlt. Privilegierte direkte Auth-/Datenbanklöschungen werden hierdurch nicht allgemein verhindert. Fehler nach Beginn einer sonst zulässigen Kontobereinigung bleiben eine mögliche Teilbereinigung.

Vor Veröffentlichung: fachlichen Lösch-/Aufbewahrungsvertrag, Checkout-Konkurrenz, aktive/abgeschlossene/Legacy-Bestellungen, leeres Konto, Abfragefehler, Reauthentifizierung und Clientfehlertexte prüfen. Keine Tests, Builds, Cloudlöschung, Migration oder Veröffentlichung durchgeführt; bestehende Daten nicht verändert.

### Finanzbelege: Client-Schreibzugriff lokal gesperrt (ungetestet)

Die lokalen Rules erlauben bei `orderFinancials` jetzt nur Owner-Lesen; Erstellen, Ändern und Löschen sind für alle Clientrollen ausdrücklich gesperrt, einschließlich Owner. Quelltextsuche ergab als App-Verbraucher den lesenden iOS-Finanzlistener. Erzeugung und Zahlungsabgleich liegen in Backend-Admin-SDK-Transaktionen und wurden nicht umgeschrieben. Öffentlicher Katalog, private bearbeitbare Produktkosten und Bestellstatusregeln bleiben unverändert.

Dies ist ein vorbereiteter Schutz gegen Client-Manipulation, kein unveränderliches/revisionssicheres Buchführungssystem. Admin SDK, Cloud-IAM, privilegierte Konsole und sonstige Serverpfade werden durch Firestore Client-Rules nicht beschränkt. Auditierte Korrekturen, Finanz-/Bestellaufbewahrung und Kontolöschpfad bleiben offen. Die bereits veröffentlichte App und aktive Cloudregeln wurden nicht verändert oder überprüft.

Vor Veröffentlichung nach erneuter Testerlaubnis prüfen: Owner kann Finanzbelege lesen, aber nicht erstellen/ändern/löschen; normale Nutzer und Gäste können sie weder lesen noch schreiben; Backend-Erstellung und Zahlungsabgleich funktionieren weiter; Produktkosten bleiben vom berechtigten Admin pflegbar. Keine Tests, Builds, Regelvalidierung oder Deployments in dieser Etappe.

### Ergänzung: iOS-Admin-Bestandskonflikte (ungetestet)

Das Speichern eines Piece erfolgt jetzt in einer Firestore-Transaktion zusammen mit den privaten Kostendaten. Für bestehende Produkte werden Stückzahl, Varianten-IDs/-Bestände und Inventory-Tracking gegen den beim Öffnen des Editors erfassten Stand verglichen. Hat eine Bestellung oder andere Bearbeitung diese Werte geändert, wird Speichern mit einem Hinweis zum erneuten Öffnen abgebrochen, statt alte Bestände zurückzuschreiben. Gelöschte Produkte werden nicht aus einem alten Editor wiederhergestellt. Firestore-Transaktionswiederholungen lesen erneut und prüfen denselben ursprünglichen Stand.

Auf Nutzerwunsch kein Test und kein Build ausgeführt. Diese Änderung ist noch ungeprüft; Android-Parität und sonstige konkurrierende Metadaten-/Preisänderungen bleiben offen. Das ist keine allgemeine Versionskontrolle für alle Katalogfelder und keine Absicherung gegen jeden manuellen Bestandsfehler. Kein Deployment oder produktiver Schreibaufruf ausgeführt.

- Vollständiger iOS- und Android-Build sowie echte Stripe-Testmodus-End-to-End-Bestellungen.
- Bestandsreservierung im realen Checkout testen. Abbruch im Browser ist noch keine Freigabe: Diese erfolgt nach dem verifizierten Ablaufereignis. Für Fehler während der Session-Erstellung, ausbleibende Webhooks und manuelle offene Bestellungen fehlt eine kontrollierte Wiederherstellung; nicht blind freigeben, solange eine Zahlung möglich ist. Verfügbare Bestände dürfen im Admineditor nicht versehentlich durch ältere Werte überschrieben werden.
- Wiederholbare Checkout-Anfragen, persistente Wiederaufnahme abgebrochener Zahlungen und Gebühren-/Erstattungsabgleich.
- Benachrichtigungen benötigen Deduplizierung und Wiederholungsstrategie. Fehlende SMTP-Konfiguration oder Push-Tokens sind kein erfolgreicher Versand.
- Fulfillment heißt im vorhandenen Code zwar `podpartner`, wird aber über Shopify ausgelöst. Eine direkte PODpartner-Anbindung ist damit NICHT implementiert. Auch nach einem extern erfolgreichen Auftrag mit anschließendem Datenbankfehler muss eine doppelte Produktion verhindert werden.
- Android-Adminpflege vollständig nachziehen; bestehende lokalisierte PayPal-Texte und Kontoverbindungsanzeigen an Hosted Checkout anpassen.
- Neue Regeln verhindern direktes Löschen von Bestellungen und Änderungen an Zahlungsfeldern auch für den Owner. Alte Löschaktionen in der Oberfläche müssen angepasst werden. Finanzbelege dürfen nicht versehentlich verloren gehen.
- Vorhandene öffentliche Einkaufskosten migrieren/entfernen und Regeln für öffentliche Katalogfelder validieren.
- Falls die neue Benachrichtigungsfunktion veröffentlicht wird, den alten Trigger `notifyOrderCreated` kontrolliert ablösen; nicht beide parallel aktiv lassen.

## Erforderliche Betreiber-Konfiguration

Stripe-Konto/aktivierte Zahlarten, Live-Webhooks und Secrets, SMTP, Owner-Push-Tokens sowie tatsächliche Produkt-, Zahlungs- und Versandkosten müssen eingerichtet und getestet werden. Steuerbehandlung ist mit der Buchhaltung zu bestätigen; eine konfigurierte MwSt.-Rate alleine deckt keine internationale Steuerlogik ab. Rückgaben, Chargebacks und laufende Betriebskosten sind nicht automatisch abgesichert.

Cloud Functions benötigen den Firebase-Blaze-Tarif. Der Betreiber hat am 13. Oktober 2026 bestätigt, Blaze aktiviert zu haben; die Abrechnungskonfiguration wurde nicht unabhängig geprüft. Kein Tarifwechsel und keine kostenpflichtige Produktionsaktion wurde durch den Agenten vorgenommen. Die Aktivierung ist keine Freigabe für Deployments oder kostenpflichtige Modelltests.
