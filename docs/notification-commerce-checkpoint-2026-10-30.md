# Chat und Bestellungen: Prüf- und Übergabestand

Datum: 30.10.2026. Umfang: lokale Chat-/Benachrichtigungs-/manuelle Bestellabwicklung auf iOS und Android, Hygiene und lokaler Commit auf main. Kein Push zu GitHub, Deploy, Geräteinstallation, Storeupload, echtes Kauf-/Modell-/Providerereignis oder Zurücksetzen von Nutzerdaten. Kein Voll-Audit der gesamten App oder der Livekonfiguration.

## Verbindliche Dokumentationskarte

- [Architektur](architecture.md) und [Modulgrenzen](module-boundaries.md): Zuständigkeiten und Autorität.
- [Benachrichtigungsplan](notification-system-plan-2026-10-30.md): Recherche und Produktziele; Abschnitt 1 dokumentiert den historischen Ausgangsstand, nicht den heutigen Code.
- [V1-Implementierung](notification-system-implementation-2026-10-30.md): Transport, Limits, Tokenbesitz, Datenzugriff, Verlauf und bekannte Grenzen.
- [Manuelle Abwicklung](merch-order-progress-2026-10-30.md): Statuspicker, Versanddaten, private Kosten und kundenlesbarer Stand.
- [Umsetzungscheckliste](modernization-execution-checklist.md): bestehende Gesamtarbeit und offene Punkte; abgehakter Source ist kein freigegebener Produktivbetrieb.

Die älteren Berichte dokumentieren Prüfstände, keine fortlaufende Livebeobachtung. Frühere Angaben „nicht committed“ beziehen sich auf ihren damaligen Erstellungsstand. Dieser Checkpoint bildet den nachfolgenden lokalen Commitumfang ab; die tatsächliche Commit-ID wird aus Git berichtet, nicht als selbstreferenzierender Hash in dieses Dokument geschrieben.

## Nachvollzogener Vorgang und Beleggrenzen

| Schritt | Nutzerperspektive | Nachweis / Grenze |
| --- | --- | --- |
| Kontakt/Nachricht | Eigener autorisierter Chat ist Ziel eines neutralen Hinweises | Lokale Event-/Auth-/Block-/Replaytests; kein echtes Gerät oder APNs/FCM |
| Zahlung | Bestätigte Zahlung erscheint als Bestellhinweis | Serverbestätigter Status als Fixture, keine Zahlung simuliert oder ausgelöst; keine zweite Bestätigung/Rechnung |
| Produktion | Owner dokumentiert die extern veranlasste PODpartner-Bestellung | Referenzpflicht und gültige Folgestufen; keine automatische Lieferantenbestellung |
| Versand | Owner wählt Stufe und optional Dienstleister, ergänzt Nummer/HTTPS-Link und speichert | Emulator: tatsächlicher kundenberechtigter Listener empfängt öffentliche Felder; ohne Nummer kein gültiger Versand |
| Privatsphäre | Kunde sieht keine internen Kosten/Lieferantenreferenzen | Lokale Rules verweigern private/fremde Daten und Kundenschreibzugriff; keine Zusage über abweichende Liverules |
| Korrektur/Abschluss | Neues fachliches Ereignis; Abschluss bedeutet keinen Zustellnachweis | Ereignis dedupliziert; Stufen-/Refundunterdrückung im Dispatch geprüft |
| Antippen/Lesen | Konkretes Ziel erneut autorisiert; fehlendes eigenes Ziel separat quittierbar | API-/Quellprüfung; reale Kalt-/Warmstartnavigation und OS-Interaktion noch nicht am Gerät akzeptiert |

Dies sind zusammengesetzte Belege aus gezielten lokalen Tests, Quellprüfung und nativen Builds, **kein durchgehender Produktions-End-to-End-Lauf**. Verhalten unter OS-Fokus, Prozessende, Offlinebetrieb und echten Providerunsicherheiten bleibt praktische Abnahme.

## Drei Perspektiven

### Nutzer

Nach dem späteren Server-/Approllout gibt es einen neutralen Hinweis und einen privaten Verlauf mit Kategorien, Filtern und bewusst auf geladene Einträge begrenztem Ungelesenzähler. Die App bleibt bei verweigerter Pusherlaubnis über Fachverläufe benutzbar. Kategorienänderungen sind explizit speicherbar; Aktualisieren überschreibt keinen offenen Entwurf. Keine still aktivierte Werbung oder Inhalte-/Dropbenachrichtigung. Bestellhinweis ersetzt weder Rechnung noch Liefernachweis.

Abnahmeziel: Auf beiden Plattformen denselben Chat/dieselbe Bestellung erreichen, große Schrift und Bedienhilfen prüfen, keine fremden Inhalte nach Kontowechsel und keine störenden Doppelhinweise im offenen Gespräch. Noch kein WhatsApp-Funktionsumfang, keine E2EE-Zusage und keine globale echte Unreadzählung.

### Entwickler

Views/Compose binden Feature-State; native Repositories und Koordinatoren besitzen IO/OSadapter. Backendmodule trennen Copy, Zugriff, API, Quellereignisse, Dispatch und Bereinigung. index.js verdrahtet nur neue Notificationmodule; seine sonstigen Legacyprobleme bleiben bestehen. Eventidentität, Gerätegeneration, Revisionen, Kontolöschbarriere und Limits bleiben serverseitig. Finanzautorität liegt nicht in UI oder Push.

Ziel: reproduzierbarer Sourcecheckpoint ohne notwendige untracked Featureabhängigkeiten. Die vorhandenen nativen Chat-/Supportbausteine sind für Taprouting notwendig und gehören deshalb zum Commit. Ältere KI-/Kosten-/Releaseänderungen werden nicht still mitpubliziert. Nur zusammengehörige Hunks von functions/index.js und Testskripten werden gestaged. Native Versionsanhebungen bleiben außerhalb dieses Checkpoints.

Hygiene: fokussierte Formatierung, Schicht-/Dateigrößengrenzen, Backendsyntax, JSON-/Stringprüfung, Diff-Whitespace, begrenzte Prüfung des Commitinhalts auf offensichtliche private Schlüssel. Kein vollständiger Secret-, Dependency-, Penetrations- oder Rechtsaudit. Kompilation beweist keine visuelle Parität; lokale Rulesprüfung keine produktive Rulesgleichheit.

### Product Owner / Betreiber

Owner pflegt Bestellfortschritt und Versand; private Einkaufskosten sind kein Kundentext und keine abschließende Steuer-/Gewinnrechnung. Bezahlte Bestellung und Anbieterannahme eines Pushs sind unterschiedliche Fakten. Globale und nutzerbezogene Versandreservierungen begrenzen Fanout, nicht die gesamte Firebase-Rechnung. Kein garantierter 1-/5-Euro-Deckel, kein neu aktivierter Billingexport.

Vor Freischaltung entscheiden: Kategorien/Limits explizit bestätigen, Inbox-/Job-/Tombstone-Aufbewahrung und Datenschutztexte festlegen, Verantwortliche für unbekannte Zustellung und Kapazitätspausen bestimmen. Es gibt noch kein vollständiges Owner-Versanddashboard oder Alarm-/Wiederanlaufverfahren; keine automatischen Replayjobs aktivieren, um dies zu kaschieren.

## Geordnete nächste Ziele

1. **Lokaler Checkpoint:** zugehörige Tests, beide Kompilationen und statische Prüfungen sichern; Scope/übrige Änderungen mit Commit-ID berichten.
2. **Weitere Offlinequalität:** globale Einstiegssichtbarkeit, geschützte Einstellungsentwürfe bei Schließen/Prozessende, Accessibility und relevante Screens prüfen. Globale Badges nicht aus einer geladenen Teilseite erfinden.
3. **Betriebsentscheidung:** Aufbewahrung, Versandlimit-/Fehlerprozess, Ownerkontrolle, Kostenbeobachtung und Einwilligung festlegen. Marketing, Refund-/Stornoadapter und per-chat Mute bleiben eigene Arbeit.
4. **Separat autorisierter Rollout:** Ziel-Liverules und Reminder-/Löschpfade abgleichen; erforderliche Functions und Index gezielt bereitstellen. Zunächst Versand deaktiviert lassen. Altes Backend ignoriert neue Carrierfelder, deshalb Server vor entsprechendem Appstand bereitstellen.
5. **Separat autorisierte Geräteabnahme:** iOS und Android, Vorder-/Hintergrund, Logout, Kontowechsel, Fokus, echte Zustellung, Versand-/Zahlungsziel und Trackinglink prüfen. Keine echten Käufe ohne eigene Freigabe.
6. **Erst danach:** begrenzt freischalten und gesondert Storeupdates vorbereiten. Kein blindes Deploy aller Dateien auf main. Keine Aussage „rundum produktiv fertig“ vor dieser Abnahme.

## Prüfprotokoll

Die autorisierten fokussierten Tests verwenden ausschließlich Demo-Projekte auf localhost, erfundene Bestellungen und injizierte Provider. Reproduktion aus functions: `npm run test:notifications:local`, `npm run test:notifications:emulator`, `npm run test:manual-fulfillment:local`, `npm run test:manual-fulfillment:emulator`. Erneut bestanden: **8 lokale und 27 Emulatorfälle (35/35)**, keine Fehler. Erwartete PERMISSION_DENIED-Ausgaben stammen aus absichtlich abgewiesenen Ruleszugriffen, nicht aus echten Nutzerkonten.

Native Prüfung: Android compileDebugKotlin und vollständiger unsignierter iOS-Debugbuild erneut erfolgreich, jeweils Exit 0. Gemeinsame statische Prüfung `node scripts/check_device_free_quality.mjs` ebenfalls bestanden. Kompilierung und Tests beziehen sich auf den lokalen Sourceumfang; Versions-/KIänderungen außerhalb des Commits werden ausdrücklich nicht als mitgeprüfter Release ausgegeben. Kein Releaseartefakt oder installiertes Gerät aus diesen Builds ableiten.
