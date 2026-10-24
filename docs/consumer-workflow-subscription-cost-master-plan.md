# Consumer-Workflow, Abos und Kosten — verbindlicher Gesamtumfang

Stand 24.10.2026. Ergänzt den visuellen Modernisierungsplan. Keine neue Cloud-
Freischaltung, Preisentscheidung oder Behauptung einer fertigen Gesamtintegration.

## Produktziel

Ein Nutzer kann manuell oder mit KI planen, Vorschläge prüfen, Aufgaben/Notizen/
Erinnerungen speichern, bearbeiten und abschließen. Er sieht eindeutig, ob etwas
nur vorgeschlagen, wirklich gespeichert, zur Benachrichtigung eingeplant oder von
ihm erledigt wurde. KI-Abos steuern erlaubte Fähigkeiten und Verbrauch, nicht den
Zugriff auf bereits eigene gespeicherte Inhalte. Technische Bestätigungen beruhen
auf Serverresultaten, nicht auf Formulierungen eines Sprachmodells.

Beispiel: „Erinnere mich morgen um 18 Uhr an den Videodreh.“ KI erstellt höchstens
einen strukturierten Entwurf. Die App zeigt Datum, Uhrzeit, Zeitzone und Inhalt;
bei Mehrdeutigkeit fragt sie nach. Nach Bestätigung validiert und speichert der
Server mit stabiler Aktions-ID. Bearbeiten/Abbrechen aktualisiert denselben Vorgang.
Erst der Nutzerabschluss setzt die Aufgabe auf erledigt.

## Verantwortungen

| Modul | Verantwortung | Darf nicht |
| --- | --- | --- |
| Abos & Berechtigungen | Store-validierte Kontoberechtigung, Ablauf, Wiederherstellung, Fähigkeiten | Client-Planname als Kaufbeweis akzeptieren |
| KI-Gateway | Auth/App Check, Modellrouting, begrenzter Kontext, Reservierung, Ergebnis/Usage | bei Quotenfehler heimlich zu unkontrolliertem Provider wechseln |
| Workflow-Domain | validierte Entwürfe, Bestätigung, Aktions-ID, Zustandsübergänge | Cloud-SDK oder UI konstruieren |
| Ausführung | accountgebundenes Schreiben, Revision, Deduplizierung, Wiederaufnahme | nach Timeout blind eine zweite Bestellung/Aufgabe erzeugen |
| Erinnerungen | Zeitpunkt/Zeitzone, Bearbeitung, Abbruch, Benachrichtigungszustand | Push-Annahme mit Zustellung oder Nutzerabschluss gleichsetzen |
| Activepieces-Adapter | ausdrücklich gewählte externe Automationen, Lauf-ID, redigierter Kontext | alle Nutzeraktionen oder private Chats pauschal weiterleiten |
| Kosten & Betrieb | Schätzung, Reservierung, Reconciliation, Quoten, Warnungen, gezielte Sperren | geschätzte Kosten als vollständige Firebase-Rechnung ausgeben |
| Native Präsentation | iOS/Android gleicher Vertrag, Fehler/Offline/Quota/Restore verständlich | Erfolgsanzeigen vor bestätigtem Speichern zeigen |

Firebase bleibt kanonisch. Standard-CRUD und normale Erinnerungen benötigen keinen
Activepieces-Lauf und keine KI. Activepieces Free bleibt bestehen; kein Upgrade.
Abos sind über den vorhandenen serverseitigen Store-/Accountpfad zu validieren.
Abgelaufenes KI-Abo bedeutet: keine weitere bezahlte KI, aber bestehende persönliche
Inhalte nicht stillschweigend löschen oder als Bezahlgeisel sperren.

## Quelltextbefunde, nicht Live-Abnahme

- KI: iOS-Textservice verwendet bereits ServerStreamingAITextService; Backend-
  Text-/Agentpfade enthalten authorizeAiUsage. Historische Aussagen im Audit vom
  14.10. über einen ausschließlich direkten Clientpfad sind nicht der heutige
  Gesamtstand. Nicht alle Provider-/Visual-/Fallbackpfade damit nachgewiesen.
- Ownerbudget: owner-ai-budget.js reserviert geschätzte EUR-Kosten bis 15 EUR/Monat,
  Warnung ab 10 EUR. Es ist kein globales Projekt-/Kundenbudget und kein Beleg der
  tatsächlich an Google/Apple/Activepieces gezahlten Kosten.
- createReminder speichert unter users/{uid}/reminders. Die sichtbare Implementierung
  erzeugt eine neue Dokument-ID; Wiederholung derselben Benutzeraktion ist dort
  nicht allein durch eine stabile Request-ID dedupliziert.
- processDueReminders sucht alle fünf Minuten maximal 200 fällige Einträge. Ohne
  transaktionalen Claim können parallele Läufe denselben Eintrag bearbeiten.
- Der Worker setzt status=completed sowohl nach Pushversuch als auch bei fehlenden
  Tokens/Fehlern. Das vermischt Nutzerabschluss und Benachrichtigungsverarbeitung.
- Ein Pushresultat sentCount belegt Annahme durch den Transport, nicht Lesen oder
  garantierte Zustellung. Bei fünfminütiger Suche keine minutengenaue Server-
  Benachrichtigungszusage. Lokale Notificationpfade existieren zusätzlich und
  benötigen eine eindeutige geräteübergreifende Zuständigkeitsentscheidung.
- Abos haben eigene Apple-/Google-Servermodule. Ihre Existenz beweist noch keine
  vollständige Ablauf-/Restore-/Kontowechsel-/Parallelgeräteabnahme.
- Owner-Briefings können denselben KPI-Sync über Activepieces und Firebase erneut
  auslösen. Nicht als Consumer-Erinnerungspfad kopieren.

## Kostenvertrag

Pro kostenpflichtigem Lauf: accountgebundene requestId, Fähigkeit, Modell/Provider,
Reservierung, Status, Quotenfenster und idempotentes Endergebnis. Verbrauchsmetrik
und Euro-Schätzung getrennt; Provider-Istwerte und Projekt-Billing mit Zeitverzug
separat abgleichen. Fehlt ein Preis oder eine Rechnungsquelle, „unbekannt“, nicht 0.

Keine neue Modellanfrage für Listen, Sortierung, Formatierung, Speichern, Erledigen,
Zeitstempel oder Öffnen des Verlaufs. Kontext begrenzen, nicht bei jeder Nachricht
den vollständigen Verlauf senden. Kein minutenweises Polling jedes Nutzers/Flows.
Listener auf sichtbare kleine Abfragen beschränken, bei Kontowechsel/Hintergrund
beenden. Wiederholungen benötigen Idempotenz und begrenztes Backoff.

Free-/Abo-Quoten erst anhand echter Nutzung und Deckungsbeitrag festlegen; keine
willkürlichen „unlimitiert“-Zusagen oder erfundenen Tarifpreise. Kosten pro aktivem
Nutzer und Fähigkeit getrennt beobachten: KI, Functions, Firestore, Storage/Traffic,
Activepieces und gegebenenfalls externe Dienste. Aggregiert und datensparsam;
Nachrichtentexte gehören nicht in Kostenlogs.

Budgetwarnungen sind kein harter Gesamtdeckel. Vorhandenes applyBudgetLockdown
schaltet sehr breit Schreibzugriffe ab; ein produktiver Sparmodus soll zunächst
teure KI/Exporte/Automationen begrenzen, nicht unbemerkt notwendige Nutzerverwaltung
und Erinnerungsbearbeitung zerstören. Externe Billing-Verknüpfung ist ungeprüft.

## Ausführungsreihenfolge und Abnahme

### P0 — Verträge und Erinnerungssicherheit

- [ ] Persönliche Planung/Erinnerungen aus historischen fachfremden ViewModels und
  Backendwurzel schrittweise in fokussierte Module extrahieren, bestehende IDs erhalten.
- [ ] Aufgabenstatus und deliveryStatus trennen, Legacy-Interpretation explizit halten.
- [ ] Stabiler commandId-Vertrag für Create/Retry, transaktionaler Claim mit Lease,
  revisionsgeprüfte Bearbeitung/Abbruch und accountgebundene Rückmeldungen.
- [ ] Unklaren Push-Ausgang nicht blind erneut senden; prüfbaren Fehlerzustand bieten.
- [ ] Zeit-/Zeitzonen-/Sommerzeitvertrag und lokale-vs-Server-Benachrichtigung festlegen.

### P1 — Abo → Berechtigung → Kosten

- [ ] Fähigkeiten zentral definieren; Clientanzeige nicht zur Zahlungsautorität machen.
- [ ] Aktive Berechtigung vor jedem kostenpflichtigen Lauf serverseitig prüfen.
- [ ] Ablauf, Kündigung, Wiederherstellung, Kulanz, Rückerstattung, mehrere Geräte und
  Kontozuordnung über die vorhandenen Storemodule sauber behandeln.
- [ ] Reservierung/Verbrauch/Ergebnis unter derselben ID; Wiederholungen nicht neu berechnen.
- [ ] Modell-/Providerpfade einschließlich Visuals und Fehlerfallbacks vollständig erfassen.

### P2 — Durchgängiger Consumer-Flow

- [ ] KI-Entwurf → Bestätigen → Speichern → Detail → Bearbeiten/Abbrechen → Erledigen.
- [ ] Keine Chattext-Heuristik als alleiniger Beweis einer erfolgreich erstellten Erinnerung.
- [ ] Fehlende Pushberechtigung/Token, Offline, Timeout und erreichtes KI-Limit verständlich.
- [ ] Manuelle Planung ohne KI möglich; bestehende Daten bleiben zugänglich.
- [ ] Gleiche Verträge auf iOS/Android, inklusive großer Schrift und Tastatur.

### P3 — Activepieces und Ownerbetrieb

- [ ] Nur benötigte externe Schritte integrieren; Free-Kontingent und veröffentlichte
  Flowversion prüfen, keine Endlosschleife App → AP → App → AP.
- [ ] Laufstatus getrennt von gespeichertem Nutzerdatensatz; Stoppen der App bestätigt
  keinen Abbruch einer bereits gestarteten Cloudausführung.
- [ ] Deduplizierte KPI-Aggregation; Owner-Liveübersicht klein/accountgebunden lesen.
- [ ] Messbare Warnungen, verbrauchsabhängige Sperren und nachvollziehbare Freigabe.
- [ ] Team-/WhatsApp-Export als Snapshot; private Kosten/Daten getrennt. Live-Link nur
  mit eigener geprüfter Freigabe-/Widerrufsoberfläche.

### P4 — Freigabe

Statische Checks und Builds laufen ohne Funktions-Test-Suites. Vor Cloudfreigabe
braucht es gesondert bestätigte Laufzeit-/Sicherheitsprüfungen für Rollen, doppelte
Requests, Parallelität, Offline/Timeout, Aboänderungen, Löschung und Kostenlimits.
Keine produktiven Datenmigrationen, Rules-/Flowaktivierungen oder Storeupdates
allein aus diesem Plan ableiten. Quellstand, Installation und Livebetrieb getrennt berichten.

Offizielle technische Referenzen, am 24.10.2026 geprüft:
- https://firebase.google.com/docs/functions/schedule-functions — mögliche parallele Scheduleraufrufe.
- https://firebase.google.com/docs/cloud-messaging/customize-messages/setting-message-lifespan — Transportannahme ist keine Zustellbestätigung.
- https://firebase.google.com/docs/firestore/pricing — Zugriffe und Listenerkosten.
- https://www.activepieces.com/pricing — tatsächliches Free-Kontingent zusätzlich im Konto prüfen.
