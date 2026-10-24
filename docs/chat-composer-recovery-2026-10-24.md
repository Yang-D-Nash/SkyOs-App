# Chat-Eingabe und KI-Verlauf: konkrete Zustände

## iOS tatsächlich umgesetzt

- `DirectChatComposer` als Binding-/Callback-basierte Präsentation extrahiert, keine
  Firebase-/Sendelogik im Eingabebaustein. Bestehendes 2.000-Zeichenlimit erhalten.
- Entwurf nicht still abschneiden. Ab 1.800 Zeichen Zähler, oberhalb 2.000 sichtbare
  Fehlermeldung plus Symbol; Senden gesperrt, Text bleibt bearbeitbar.
- Busy-Anzeige ist allgemeines „Wird verarbeitet“, kein behaupteter Zustellstatus.
  Bestehender Featurecallback leert den unveränderten Entwurf nur nach erfolgreichem
  `store.send`; währenddessen veränderter Text bleibt erhalten.
- Chat-Liste unterstützt interaktives Tastaturwegwischen. Keine automatische Nachricht,
  kein Autoscroll und keine neuen Push-/Lesebestätigungsversprechen.
- Gemeinsame iOS-KI-Verlaufsteuerung zeigt eine klar beschriftete Retry-Aktion bei
  Fehlern. Thread-Retry ruft bestehendes `loadOlderMessages` mit den bestehenden
  Cursor-/Account-/Selection-Grenzen auf, globaler Retry vorhandenes `reload`.
  Keine neuen Hintergrundwiederholungen oder erweiterten Readlimits.

## Wichtige Paritätsgrenze

Im aktuellen Android-Quellstand ist keine entsprechende Nutzerchat-Oberfläche vorhanden.
Dieser Durchgang ist deshalb ausdrücklich kein plattformübergreifender Chat-Abschluss.
Android benötigt eigene SDK-freie Verträge, accountgebundenen Transport/State und UI
für Anfragen, Konversationen, Sperren/Melden sowie Datenschutz-/Löschabnahme. Keine
schnelle UI-Attrappe ohne funktionalen Unterbau hinzufügen.

Auch die iOS-KI-Verlaufsteuerung ist kein Nachweis einer identischen Android-Pagination.
Der zuletzt bestätigte Live-Indexstatus READY ersetzt keinen funktionalen Handycheck.

## Grenzen

Keine Cloud-/Rulesänderung, Installation oder Freischaltung. Kein neuer Provider,
kein geändertes KI-Budget. Cursorfehler und Servicefehler werden nicht vom UI repariert.
Geräteprüfung für Unicode-/Emoji-Zeichenlimits, Einfügen langer Texte, Tastatur,
Screenreader, Entwurferhalt bei Fehler/Senden und Retry nach Netzwerkwechsel offen.
Keine Funktionstests ausgeführt.

## Nachweis

### Nachfolgende Recovery-Korrektur

Bestätigte Server-Snapshots löschen jetzt einen vorherigen Listener-Fehler und setzen
dessen Failure-Marker zurück. Cache-Snapshots gelten nicht als Recovery; ein separater
Paginationfehler wird durch einen gewöhnlichen Listener-Snapshot nicht gelöscht.
Explizites globales Retry wiederholt bei intaktem Listener die ältere Seite über den
bestehenden Cursor und dieselben Readlimits; bei Listenerfehler wird neu verbunden.
Während eines Fehlers gibt es nicht zusätzlich einen zweiten Reload-Button.
Keine automatische Wiederholung, keine erweiterten Datenrechte oder Readbudgets.
Android bleibt unverändert. Netzwerkwechsel-/Fehlerabnahme am Gerät weiterhin offen.
Statischer Gesamtcheck bestanden (`/tmp/skyos-history-recovery-quality.log`),
iOS unsignierter Debug-Build erfolgreich (`/tmp/skyos-history-recovery-ios.log`).

Gerätefreier Gesamtcheck inklusive Chat-/KI-/Komponentengrenzen bestanden
(`/tmp/skyos-chat-composer-quality.log`), iOS unsignierter Debug-Build `BUILD SUCCEEDED`
(`/tmp/skyos-chat-composer-ios.log`). Android nicht geändert oder neu gebaut.
Keine Laufzeit-/Security-/Datenschutzabnahme daraus ableiten.
