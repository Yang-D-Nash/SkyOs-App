# Bestätigen → Fortschritt → Statusprüfung — 06.11.2026

## Umfang

Lokale Fortsetzung der [Bestellübersicht](checkout-review-parity-2026-11-06.md). Die Review bleibt nun auch auf Android während des bestehenden Aufrufs geöffnet. Kleine SDK-freie Zustandsverträge trennen UI-Zulassung, laufenden Vorgang und unklaren Ausgang. Keine neue Bestellung, serverseitige Idempotenz, Zahlungsart, Cloudfunktion oder Freigabe durch diesen Entwicklungsschritt.

## Für Nutzer

| Zustand | Anzeige und mögliche Aktion |
| --- | --- |
| Bereit | Angaben prüfen, genau einmal bestätigen oder zum Warenkorb zurückkehren |
| Wird vorbereitet | Bestehender Ladeakzent und erklärender Text; Bestätigung und Schließen vorübergehend gesperrt |
| Status prüfen | Unklaren/fehlgeschlagenen Abschluss erklären; kein direkter Wiederholungsbutton, zurück zum Warenkorb und dort Bestellungen/offene Checkouts prüfen |
| Aufruf abgeschlossen | Übersicht schließen und vorhandenen Zahlungs-/E-Mail-Rückweg nutzen; keine Aussage, dass bezahlt oder geliefert wurde |

- Keine Prozentzahlen oder zusätzliche Mindestwartezeit. Die vorhandene Lottie-Pendinggrafik ist nur beim tatsächlichen lokalen Wartezustand aktiv; ihre bestehenden Hintergrund-/Bewegungs-/Energiegrenzen bleiben erhalten. Der Statushinweis löst keine Transportaktion aus.
- Android behält die vorhandene fixierte Reviewquelle im Dialog. iOS hält die sichtbaren Produkt-/Preis-/Kontakt-/Adress-/Zahlartwerte ab dem Bestätigen fest, damit die reservierungsbedingte Warenkorbleerung nicht die laufende Übersicht leerräumt. iOS verwendet jetzt eine große statt einer 420er/Medium-Präsentation.
- Nach einem unklaren Ergebnis wird nicht behauptet, dass keine Bestellung existiert. Der Rückweg führt zur bestehenden Status-/Journalprüfung, nicht zu einem automatischen neuen Bestellversuch. Berechtigte vorhandene Vorgänge werden dadurch nicht storniert.
- Android nutzt eine höfliche Live-Region für das Feedback; iOS ergänzt eine VoiceOver-Ankündigung bei nötiger Statusprüfung. Native Lesereihenfolge und Sprachansagen sind weiterhin abzunehmen.

## Für Entwickler

`CartReviewSubmissionState` liegt als kleiner Swift-/Kotlin-Vertrag ohne UI-/Firebase-/Providerabhängigkeit vor. Der jeweils aktuelle Reviewkontext und eine pro Tipp neue Vorgangskennung begrenzen Start und Abschluss. Start wird synchron vor dem asynchronen Aufruf reserviert; ein weiterer Tipp kann diesen Slot nicht erneut belegen. Abschluss benötigt denselben Kontext, dieselbe Kennung und den laufenden Zustand. Nach Abschluss oder Invalidierung wird eine wiederholte/alte Antwort abgelehnt. Dies ist UI-Admission, kein verteilter Lock und kein Ersatz für das vorhandene Bestelljournal oder serverseitige Idempotenz.

Die bestehenden Account-/Cartgenerationen bleiben maßgeblich. Android publiziert im `finally` nur bei unverändertem Account-/Cartkontext und derselben Reviewinstanz; Cancellation wird weitergeworfen. Ein akzeptiertes Ergebnis setzt ausschließlich den lokalen Abschlusszustand und verwendet vorhandene URL-/E-Mail-Handoffs. Ein Browser-/E-Mailproblem macht eine bereits bestätigte Bestellung nicht rückgängig. Alte Callbacks können weder eine neue Review schließen noch deren Slot freigeben.

iOS verwendet zusätzlich `CartReviewSourceSnapshot<Commerce, Payments>` für reine In-Memory-Gleichheit. Beim Öffnen erfasst es die bestehende minimale `CheckoutResumeLine`-Auswahl über sortierte JSON-Schlüssel, sämtliche Kontakt-/Adress-/Nachrichten-/Zahlartfelder, Commerce-/Paymentsettings und die Store-/Ownerflags. Direkt vor `submitOrderAsync` muss diese Quelle noch übereinstimmen; ein Encodingproblem öffnet die Review nicht und zeigt eine Erklärung. Quelle oder Account geändert: keine neue Übermittlung aus dieser Bestätigung, sondern explizite Statusprüfung. Vergleiche und sichtbare Momentaufnahme sind keine neue Preisautorität. Einstellungen werden nicht geloggt, persistiert oder in Kunden-/Bestelldokumente kopiert.

Die ursprünglichen Submit-/Checkout-/Zahlungsadapter, Journale, Persistenzreihenfolgen, Preis-/Steuer-/Versandberechnungen und Serverprüfungen bleiben unverändert. Root-Bindings komponieren weiterhin bestehende Featureaufrufe; große Legacy-Cart-Roots und deren verbleibende Orchestrierung sind damit nicht vollständig modularisiert.

## Für Product Owner

Kein echter Kauf, Zahlungsversuch, Provider-/KI-Aufruf, Firebasezugriff durch die Tests oder neuer laufender Dienst. Keine neue Bibliothek oder zusätzliche Abrechnungseinrichtung. Source-/UI-Schutz ist keine Kostenobergrenze oder Garantie gegen jede mögliche Doppelbestellung. Insbesondere wird ein Transport bei Appabbruch nicht als sicher abgebrochen oder unbezahlt klassifiziert.

Nur lokal auf `main`, uncommitted. Kein Push, GitHub Actions, Installation, Archiv/Export, Store- oder Cloudänderung. Lokaler unsigned iOS-Build ausschließlich mit Kommandozeilen-Override 1.0.9/10061, nicht als Ersatz für 1.0.8/10060.

## Tatsächliche Verifikation

- Autorisierte lokale Speicherprüfung: 7 gemeinsame Szenarien / 47 Übergänge auf beiden Produktionsverträgen, darunter Doppeltipp, falsche/doppelte Antworten, unklarer Ausgang, Invalidierung, erneutes Öffnen sowie A→B→A bei wiederverwendeten Testkennungen.
- Swift: 299 Assertions erfolgreich. Darin simulierte Effektzähler und generische Quellgleichheit mit erfundenen Auswahlbytes/Form-/Konfigurationswerten. Kein echter SwiftUI-/Keychain-/Firebase-/Zahlungscontroller wird ausgeführt.
- Android: 8 gezielte JVM-Tests erfolgreich, 4 für den neuen Vertrag/einfache Fake-Ports und 4 Regressionen der tatsächlichen vorhandenen `CartCheckoutReviewPolicy`. Keine ViewModel-/Firestore-/Providerinitialisierung. Die gemeinsamen Vektoren liegen in `scripts/tests/fixtures/cart-review-submission.json`.
- 82 Quellguards einschließlich neuem `check_cart_review_submission.mjs`, bestehender Checkout-/Recovery-/Sessiongrenzen und Apple-Strings-/Plistprüfung erfolgreich. `git diff --check` und Shellsyntax des lokalen Swift-Runners sauber. Keine bestehenden Modul-/Rootlimits angehoben.
- Android Debug-/Release-Kotlin und vollständiger unsigned iOS-Debugbuild erfolgreich. Unveränderter Xcode-Toolhinweis: AppIntents-Metadatenextraktion mangels Frameworkabhängigkeit übersprungen.
- Protokolle: `/Volumes/SkyOS-Workspace/IDE/CI-2026-11-06/review-submission-state/`.
- Geschützte 10060-Artefakte erneut per SHA-256 unverändert: IPA `73c5fee84da7a8c4006f97a64f90d23bbf2e4f226a53d72b200ec1890636afb9`, AAB `9b238f34e5ecfffde438d26b90fa1274afc93a8f4a70025c491e21fec8a0cca5`.

## Offen und Grenzen

Native Abnahme für Doppeltipp/Gesten, VoiceOver/TalkBack, Rückkehr aus Browser/E-Mail, Schließen/Neustart/echten Netzabbruch, lange Antworten und schnelle Accountwechsel bleibt offen. Die Speichermodelle prüfen bewusst simulierte Ereignisse; sie beweisen keine OS-, SDK-, Persistenz- oder serverseitige Transaktionssicherheit. Insbesondere ersetzt das lokale `finally` keine Prüfung der ViewModel-/Adapter-Aufräumpfade bei realer Cancellation.

iOS kann vor dem Tipp weiterhin neue sichtbare Werte erhalten und verlangt dann eine neue Review, statt aus der seit Öffnung geänderten Quelle zu bestellen; Android zeigt seine fixierte Quelle bis zur bestehenden Quellprüfung. Das ist keine vollständig identische Snapshot-Lebensdauer. Ebenso sind echte Zahlungsbestätigung, Bestellung/Rechnung und produktive Wiederaufnahme nicht durch diesen lokalen UI-Schritt abgenommen.
