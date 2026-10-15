# Konsolidierung – 15. Oktober 2026

## Nachweis dieser Etappe

- iOS Debug für generic/platform=iOS erfolgreich gebaut, bestehende automatische Signierung. Keine Installation, kein Start, kein Store-Upload.
- Android `:androidApp:compileDebugKotlin` erfolgreich. Kein APK-/Release-/Signierungsnachweis. Keine Instrumentierung oder Tests.
- JavaScript-Syntaxprüfung für Functions-Einstieg und beide neuen Fulfillmentmodule erfolgreich.
- Statische Shop-Grenzprüfung, `git diff --check` und DE-/EN-iOS-Strings-Syntaxprüfung erfolgreich.
- Kein CI-Lauf ausgelöst, kein Push und kein Firebase-/Rules-/Hosting-Deployment. Lokaler Quelltext ist nicht produktiver Stand.

Buildprotokolle (temporär, nicht versioniert):
- `/tmp/skyos-iphone-20261015.QGZGEM/consolidation-build-final.log`
- `/tmp/skyos-iphone-20261015.QGZGEM/consolidation-android-final.log`

## Gefundene und behobene Integrationsfehler

- SwiftUI-Import für PhotosPickerItem im ausgelagerten Uploadmodul ergänzt.
- Katalog-Body in kleinere ViewBuilder aufgeteilt, komplexen Dialogtext separat berechnet und onMove vor type-erasing Modifier angeordnet.
- Android-Produktkarte: beschädigte Artwork-/BoxWithConstraints-Verschachtelung und Pagerindikatorbereich repariert; responsiver Artwork/Metadata-Aufbau bleibt erhalten.
- Nullable rememberSaveable-Zustand im Projektanfrage-Dialog korrekt als State initialisiert.
- Android-Build scheiterte zuerst an AppleDouble-Dateien (`._*`) im externen Buildverzeichnis. Nur für die Sitzung Ausgaben per temporärem Gradle-Initskript auf lokalen /tmp-Pfad gelegt. Keine Quelldateien oder Cacheverzeichnisse gelöscht. Dauerhaftes portables Buildverzeichnis-Konzept bleibt offen.

## Sicherheits-/Betriebsnacharbeit

- Manueller Fulfillment-Handler bindet Owner-Kontolifecycle transaktional ein.
- Private Hash-Zuordnung verhindert, dass dieselbe manuelle Lieferantenreferenz zwei App-Bestellungen zugeordnet wird. Nach initialem ordered darf diese Referenz nicht still ersetzt werden; Korrekturen erfordern einen gesonderten Prozess. Eine versehentlich extern doppelt ausgelöste Produktion kann die App dadurch nicht rückgängig machen.
- Zweistellige Kostenerfassung ist serverseitig auf ausdrücklich unterstützte Währungen begrenzt, nicht blind auf alle ISO-Codes anwendbar. Keine Währungsumrechnung.
- Vorhandener Admin-Mail-/Push-Trigger ist jetzt durch einen privaten Einmal-Claim gegen parallele/redundante Triggerausführung geschützt. Versandstatus liegt privat; Rohfehler werden nicht in Kundenbestellungen gespeichert. SMTP nutzt den vorhandenen TLS-/Timeout-Helper. Farb-/SKU-Angaben in Owner-Mail ergänzt; keine Lieferfreigabe allein aus Zahlungsbestätigung behauptet.
- iOS-Fulfillment zeigt privaten Benachrichtigungsstatus. Processing nach Abbruch bedeutet unklar: kein blinder automatischer Retry, stattdessen manuelle Zustellprüfung erforderlich. Dies priorisiert Doppelsendeschutz, garantiert aber keine Zustellung und implementiert keinen vollständigen Outbox-Recoverybetrieb.
- Vor Deployment bereits bestehende Benachrichtigungen werden nicht rückwirkend dedupliziert. Alte öffentliche Benachrichtigungsfelder werden nur bei durchlaufendem neuen Trigger entfernt; kein globaler Datenumbau.

## Weiterhin offene Releasearbeit

Android-Adminbearbeitung hat keine iOS-Parität. Kundenrechnungen, Belegdateien, tatsächliche Zahlungsgebühren und Erstattungs-/Stornoabgleich sind nicht vollständig abgeschlossen. Aktive KI-Budgetabsicherung und verbleibende Shopify-Backend-/Schema-Aufräumarbeiten sind offen. Provider-/SMTP-/Push-Konfiguration und verifizierte Zahlungsfälle wurden nicht praktisch nachgewiesen.

Die Betreiber-Abnahme ist in `manual-release-acceptance.md` vorbereitet. Keine Zusage von Fehlerfreiheit, Steuerkonformität, endgültigem Gewinn oder vollständiger Releasebereitschaft. KI/Firebase-/CI-Ausgabenlimits sind getrennte Themen. GitHub-Schutzregeln und finanzielle Accountlimits wurden nicht remote geändert.
