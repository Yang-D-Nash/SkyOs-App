# Modernisierung bis zur Geräteinstallation

## Verbindliche Grenzen

Betreiberfreigabe: ausführliche Umsetzung bis Installation auf Yang D. Nashs iPhone. Weiterhin keine
funktionalen Testläufe, Providerkäufe, echten Bestellungen, Cloud-/Rules-Deployments oder Store-Releases.
Kompilierung, statische Prüfungen und lokale Geräteinstallation sind Teil dieses Pakets.

## Arbeitspakete und Nachweise

1. Iststand/Release-Risiken und gekoppeltes Gerät prüfen. Ziel ist ausschließlich
   `00008140-000A05163E98801C`, nicht Darinkas iPhone oder ein Simulator.
2. Android-Bestellliste: Konto-/Rollenwechsel beendet alte Beobachtung, leert personenbezogene Daten,
   verhindert verspätete Ladeantworten und startet im neuen Kontext neu.
3. Android manuelle Abwicklung: getrennte DTOs, Repository, ViewModel und Compose-Editor. Nur Owner,
   Serverlesen, revisionsgeprüfte Dokumentation, nullable Minor-Unit-Kosten, Tracking, Historie,
   getrennte Fehler, Schutz ungespeicherter Eingaben. Keine Bestellung oder Zahlung bei PODpartner.
4. Kritische iOS-Admin-UX: fehlendes Backend sichtbar erklären, keine erfolgreiche Aktivierung oder
   Zustellung simulieren. Operator-Abnahmeliste pflegen.
5. Zahlungs-/Abrechnungs-/KI-Lücken anhand vorhandener Implementierung festhalten. Keine erfundenen
   Buchhaltungs- oder Steuerzusagen und keine ungeprüften Wechselkurse/Preisannahmen implementieren.
6. Beide Plattformen kompilieren, JS-Syntax und statische Architekturgrenzen prüfen; kein Testlauf.
7. Auf main sichern/pushen mit bewusst übersprungener CI-Testausführung. Signierten iOS-Debugbuild
   auf Betreibergerät installieren. Nicht automatisch starten, damit keine Netz-/Provideraktion als
   Geräteprüfung ausgelöst wird. Ergebnis und Einschränkungen dokumentieren.

## Nicht durch Installation erledigt

- Vollständige Android-Katalog-CRUD-Parität (Produkte, Varianten, Bilder, Kategorien, Konflikte).
- Provider-Konfiguration und verifizierte Zahlungs-/Rückerstattungsfälle, Offline-Belegabgleich.
- Rechnungsstellung, Lieferantenbelege, Gebührenabgleich und belastbare Nachkalkulation.
- Verifizierte KI-EUR-Kostenschätzungen und Sperren direkter Zugriffe alter App-Versionen.
- Vollständige Design-/Accessibility-Abnahme von Home, Music, Video, Galerie, Profil und Settings.
- Produktionskonfiguration, Cloud-/Rules-Rollout und Veröffentlichung.

Ein installierbarer Zwischenstand ist keine abgeschlossene Gesamtmodernisierung. Offene fachliche
und externe Voraussetzungen werden als solche übergeben, nicht durch Häkchen kaschiert.

## Ausführungsergebnis

- Android-Fulfillment-Editor mit Modell/Vertrag, Firebase-Repository, ViewModel und Compose-Dialog
  ergänzt. Kosten mit exakter Dezimal-/Minor-Unit-Umwandlung, Status-/Trackingprüfung, revisionsgeprüftem
  Servercall, getrenntem History-/Zustellabruf und Verwerfbestätigung. Vollständige Katalogpflege bleibt offen.
- Dialog besitzt einen eigenen ViewModelStore; Schließen beendet dessen Coroutines/Authbeobachtung.
  Konto-/Rollenverlust leert private Eingaben; alte Antworten werden nicht angezeigt. Bereits abgesendete
  Serverwrites können durch Schließen nicht zurückgenommen werden.
- Android-Bestellliste beobachtet Konto/Rolle und verwirft Antworten mit veraltetem Kontext. Manuelles
  Neuladen kommt vom Server, nicht aus einem möglicherweise alten Cache.
- iOS-Editor sperrt Felder ohne geladenen Serverstand und erklärt Backend-/Rules-Voraussetzungen.
  Katalog-Plusbutton hat einen beschreibenden Accessibility-Namen. Keine vollständige UI-Abnahme.
- iOS-Gerätebuild: `installation-device-build.log`, BUILD SUCCEEDED; Signatur mit codesign geprüft.
- Android: `installation-android-verified.log`, BUILD SUCCESSFUL; späterer finaler Build im Handofflog.
- Logs unter `/tmp/skyos-iphone-20261015.QGZGEM/` sind lokale temporäre Nachweise, keine Repoartefakte.
- `devicectl device install app` meldete erfolgreich `App installed` für com.skydown.ios auf dem
  expliziten Zielgerät. Geräte-App-Liste zuvor: Version 1.0.5 / Build 10053. Kein Versionsbump,
  kein App-Store-Upload und kein automatischer Start. Installation erfolgte ohne Deinstallation.
- Kein Rules-/Functions-Rollout und keine Dienstkonfiguration geändert. Neue backendabhängige
  Funktionen können auf dem Gerät deshalb bis zum freigegebenen Rollout nicht verfügbar sein.

## Externe/fachliche Voraussetzungen vor Verkaufsfreigabe

1. Zahlungsanbieterzugänge und aktivierte Methoden kontrollieren; keine Behauptung, dass Klarna,
   PayPal oder Karten allein durch lokale Konfigurationsschalter live funktionieren.
2. Webhooksignaturen, Betrag/Währung, Abbruch, Doppelzustellung und Erstattung durch Betreiber abnehmen.
3. Rechnungsnummern-/Beleg-/Korrekturprozess festlegen und umsetzen. Lieferantenkosten sind bislang
   dokumentierte Bruttowerte/Minor Units, keine automatisch geprüfte Vorsteuer oder Gewinnermittlung.
4. SMTP-Absender/Empfänger, Owner-Pushgerät und Zustellstatus kontrollieren. `processing` bedeutet
   nicht zugestellt; kein blindes Neuversenden. Kundenbenachrichtigungsabnahme bleibt offen.
5. Für KI belastbare EUR-Schätzungen je Modell/Output/Fallback konfigurieren und alte direkte
   API-Zugriffe separat sperren; der lokale Routingwechsel ist kein Cloud-Ausgabenlimit.
6. Fachliche Abnahme der restlichen App-Oberflächen, Accessibility und Android-Katalogpflege.

Diese Voraussetzungen können nicht durch weitere lokale Kompilierung oder Installation ersetzt werden.
