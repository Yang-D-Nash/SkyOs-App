# Nutzerchat: gezielte lokale Abnahme

24.10.2026. Owner hat gezielte lokale Chat-/Limit-/Löschprüfungen ausdrücklich
freigegeben. Ausnahme von der bisherigen Keine-Testsuites-Vorgabe ausschließlich
für diese Prüfungen; keine allgemeine Freigabe weiterer Funktionstests.

## Ergebnisse

12 Node-Tests mit deterministischer In-Memory-Datenbank bestanden:
Auth/App Check/Releasegates/Kostenpolicy, Nachrichtendeduplizierung und ID-Konflikt,
Fremdzugriff, Kontaktannahme, Blockieren, Kontosperre, Kontolöschbarriere, globale/
persönliche Grenzen, Tageswechsel, Sicherheitspfad, Pagination, Meldungsausschnitt,
Moderationsclaim/Revisionskonflikt und paketweise Löschung von 105 Nachrichten.
Das lokale Double erzwingt Lesen-vor-Schreiben in Transaktionen, bildet jedoch
Firestore-Regeln, Netzwerk, Indexe oder Transaktionsparallelität nicht nach.

5 zusätzliche Firestore-Emulatortests bestanden, mit echten Firestore-Transaktionen
und dem Repository-Regelsatz im isolierten Projekt demo-skydown-chat:

1. Parallele Wiederholung derselben Nachricht speichert genau eine Nachricht.
2. Zwei Konten können den letzten globalen Admissionplatz nicht doppelt verbrauchen.
3. Blockieren gegen gleichzeitiges Senden: Chat endet blockiert, spätere Sends scheitern.
   Eine schon vor der Sperre bestätigte Nachricht darf bestehen bleiben.
4. Löschbarriere verhindert neue Nachrichten, Purger entfernt gemeinsame Historie
   und beide Inboxreferenzen.
5. Clientzugriffe auf private Chat-, Nachrichten-, Inbox-, Quoten-, globales
   Capacity- und Reportdokument werden beim Lesen/Schreiben/Löschen abgelehnt,
   sowohl für normales Konto als auch Ownerclaim. Keine Owner-Chatlesefreigabe.

Emulator an localhost, JBR-Java aus Android Studio, Demo-Projektkennung und
Hostprüfung im Test verhindern versehentliche Produktionsnutzung. Emulator wurde
nach Ende heruntergefahren. Keine echten Nachrichten oder Cloudaufrufe für Chat,
keine KI, keine Änderung produktiver Daten/Rules/Functions.

## Im Zuge der Tests korrigiert

Blockieren/Melden hat ein eigenes lokales Admissionkontingent (10/Minute,
20/UTC-Tag je Konto) statt am erschöpften normalen Nutzer-/Globalbudget zu scheitern.
Eigene Zähler bleiben atomar im Kontolimitdokument; das globale Nutzungsledger wird
dabei nicht erhöht. Gates, Auth/App Check, Teilnahme- und Löschprüfung bleiben
zwingend. Der Sicherheitspfad ist nicht unbegrenzt und nicht kostenfrei; Supportweg
und bewusste Limitentscheidung vor Livebetrieb weiterhin nötig.

## Grenzen

Kein vollständiger Sicherheitsnachweis. Keine Callables-Transport-/IAM-/produktive
App-Check-Abnahme, keine Geräte-/Push-/Androidabnahme und keine Bewährungszeit unter
echter Last. Emulatortests prüfen ausgewählte Parallelfälle, nicht jeden möglichen
Interleaving-/Timeout-/Crashfall. Aufbewahrung, Beschwerde/Entsperren, konkrete
Livekontingente und Ownerbedienung bleiben Produkt-/Betriebspunkte.

Chat ist weiterhin nicht veröffentlicht/freigeschaltet. Separate Briefingkorrekturen
und unfertiger Reminderworker sind nicht durch diese Tests freigegeben.

Reproduktion:

```
npm run test:chat:local --prefix functions
npm run test:chat:emulator --prefix functions
```

Java muss auf PATH liegen. Zweiter Befehl verwendet Firebase Demo-Projekt und lokalen
Emulator, nicht skydown-a6add. Installierte Dependencies aus npm ci --ignore-scripts;
Lockfile blieb unverändert. Keine Abhängigkeitsaktualisierung durchgeführt.
