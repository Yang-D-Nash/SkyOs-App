# Rückkehr aus Zahlung und gesicherte Anfragen — 06.11.2026

## Tatsächlicher Umfang

Lokale Präsentationsfortsetzung nach der [Bestätigungsphase](review-submission-state-2026-11-06.md). Checkout-Rückkehr und gesicherte Direktanfrage erhalten eine gemeinsame ruhige Darstellung und eindeutige Aktionshierarchie. Keine neue automatische Statusabfrage, Bestellwiederholung, Zahlungsentscheidung, Cloudquelle oder Bibliothek.

## Für Nutzer

- Gemeinsamer nativer `CartRecoveryHeader` mit Sektionsschrift, vollständig umbrechendem Haupttext und lesbarem Hinweis. Nur ein tatsächlicher Arbeitszustand aktiviert die vorhandene lokale Pendinggrafik; die bisherigen Bewegungs-/Hintergrund-/Energiegrenzen bleiben. Android trennt dafür Aktivität (`working`) von der allgemeinen Aktionssperre (`busy`, beispielsweise bei fehlender Anmeldung).
- Status prüfen und Auswahl zurückholen bleiben getrennte Aktionen. Ist die Auswahl bereits wiederherstellbar, wird sie zur Hauptaktion, die Statusabfrage zur Nebenaktion. Ein bekannter Checkout lässt sich weiterhin separat öffnen; dadurch wird keine neue Bestellung gestartet.
- „Bestellungen ansehen“ steht vor optionalem Schließen/Verwerfen. Wenn weder ein offener Checkout noch eine wiederherstellbare Auswahl gemeldet wird und nichts arbeitet, ist der Bestellrückweg hervorgehoben. Die Oberfläche leitet daraus selbst keinen bezahlten Status ab.
- Aufräumaktionen bleiben gesondert bestätigungspflichtig. Die Erklärung, dass die Rückkehr aus dem Zahlungsfenster weder Zahlung noch Stornierung bestätigt, bleibt sichtbar. Vorhandene Speicherblockaden und Bestätigungs-Kontexte bleiben erhalten.
- Die gesicherte Direktbestellanfrage bleibt eine eigene Karte. Wiederaufnahme, zugehörige Warnung und lokale Ladeaktion sind nun DE/EN lokalisiert. Die Erklärung benennt dieselbe ursprüngliche Vorgangs-ID, die gesicherten statt nachträglich bearbeiteten Angaben und den möglichen tatsächlichen Bestellstart nach Bestätigung. Es ist keine bloße Statusabfrage.
- Bei der Direktbestätigung zeigt iOS die schon im Controller bestehenden Busy-/Resumegrenzen jetzt auch als deaktivierte Bestätigungsaktion wie Android. Neue Titel und Farbrollen erteilen keine Bestellberechtigung.

## Für Entwickler

Die neuen Header empfangen ausschließlich Text und Aktivität. Keine Tasks, Navigation, Listener, Persistence oder Aktionscallbacks im Header. Bestehende native Designrollen/Quietflächen und mindestens 48er-Aufräum-/Ladeziele werden wiederverwendet. Kein bestehendes Modulbudget erhöht: Swift-Checkoutkarte bleibt unter 80 Zeilen; Header erhalten eigene 60er-Grenzen.

Die vorhandenen `CheckoutResumeStore`-/ViewModel-/Adapterpfade wurden nicht geändert. Insbesondere bleiben Request-/Account-/Cartkontexte, gespeicherte Checkout-URL-Zuordnung, Speicherfehlergates, ausdrückliche Restore-/Discard-/Closebestätigung, Original-ID bei Direktwiederaufnahme und serverseitige Zahlungsprüfung getrennte Verantwortungen. Backend-/Keychain-/Android-Speicher-/Journaldateien und Zahlungsberechnung wurden in diesem Schritt nicht bearbeitet.

Der bestehende Checkoutguard folgt den neuen Button-/Laderollen, ohne seine Kontext-/Speicher-/Recoveryprüfungen zu entfernen. Der neue `check_cart_recovery_presentation.mjs` kontrolliert Headergrenzen, Haupt-/Nebenaktionsrollen, Reihenfolge vor Cleanup, gemeinsame Ziele sowie identische DE-/EN-Ressourcen für die Direktanfrage. Das sind gezielte Quellverträge, keine native Sicherheits- oder Zahlungsabnahme.

## Für Product Owner

Keine neuen Hintergrundpolls, Bilddownloads oder Medienassets. Explizite Nutzeraktionen führen weiter zu den vorhandenen Status-/Bestell-/Resumeaufrufen; deren bestehende Firebase-/Providerkosten sind dadurch nicht null oder gedeckelt. Es wurde nichts live abgefragt, bestellt, bezahlt, storniert oder gelöscht. Tatsächliche Store-Nachrichten und gespeicherte Zusammenfassungen können weiterhin aus älteren, teilweise deutschen Quellen stammen; die neuen DE-/EN-Aktionstexte übersetzen diese nicht automatisch.

Nur lokal auf `main`, uncommitted. Kein Push, GitHub Actions, Installation, Archiv/Export oder Cloud-/Storeeingriff. Lokaler unsigned iOS-Build nur per Kommandozeilen-Override 1.0.9/10061; geschützter Build 10060 bleibt separat.

## Verifikation und Grenzen

- 83 Quellguards einschließlich bestehender Checkout-/Direct-order-/Session-/Speichergrenzen und Apple-Strings-/Plistprüfung erfolgreich; `git diff --check` sauber.
- Android Debug-/Release-Kotlin und vollständiger unsigned iOS-Debugbuild erfolgreich. Unveränderter Xcode-Toolhinweis: AppIntents-Metadatenextraktion mangels Frameworkabhängigkeit übersprungen.
- Keine neuen funktionalen oder Emulator-Testläufe in diesem Präsentationsschritt. Die vorherigen 299 Swift-Assertions/8 JVM-Tests sind getrennte ältere Evidenz der Bestätigungsphase, keine neue Recoveryabnahme.
- Protokolle unter `/Volumes/SkyOS-Workspace/IDE/CI-2026-11-06/recovery-presentation/`.
- 10060-SHA-256 erneut unverändert: IPA `73c5fee84da7a8c4006f97a64f90d23bbf2e4f226a53d72b200ec1890636afb9`, AAB `9b238f34e5ecfffde438d26b90fa1274afc93a8f4a70025c491e21fec8a0cca5`.

Offen: native Sicht-/Sprach-/Gestenabnahme, lange gespeicherte Daten, kleine/querformatige Fläche und große Schrift, echte Browser-/E-Mail-Rückkehr, Netz-/Speicherfehler, schnelle Accountwechsel sowie das tatsächliche Zuordnen aktueller Bestellstatusmeldungen. Keine neue Aussage über serverseitige Idempotenz, SDK-Cancellation oder automatische Zahlungsbestätigung. Systemdialoge bleiben nativ unterschiedlich; keine pixelidentische Gesamtapp-Abnahme.
