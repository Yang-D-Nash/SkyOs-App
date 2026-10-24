# Activepieces: Betrieb, Kontrolle und Wirtschaftlichkeit

Stand 24.10.2026. Activepieces Free durch Owner bestätigt. Kein Tarifwechsel,
keine neue Cloud-/Flowaktivierung. Dieses Handbuch trennt Zielvertrag und echten
Implementierungsstand. Keine Garantie eines kostenlosen oder verlustfreien Betriebs.

## Für Konsumenten

Du kannst Aufgaben, Notizen und Erinnerungen selbst anlegen. Dafür soll keine
KI nötig sein. Die KI kann Vorschläge vorbereiten; Änderungen bestätigst du, bevor
sie gespeichert werden. „Gespeichert“, „Automation läuft“ und „Erinnerung erledigt“
sind unterschiedliche Zustände. Ein erreichtes KI-Limit soll deine gespeicherten
Inhalte nicht verschwinden lassen. Eine externe Automation kann vorübergehend
pausiert sein. Ein geteiltes WhatsApp-Briefing ist eine Momentaufnahme, keine sich
selbst aktualisierende Nachricht. Diese Aussagen sind Zielverhalten; vollständige
native und produktive Abnahme steht noch aus.

## Für den Firmenbetreiber

Firebase ist das Hauptsystem; Activepieces ist der beauftragte Ausführer für
ausgewählte externe Schritte. Standard-CRUD, Listen und normale Erinnerungsläufe
werden nicht aus Komfort in zusätzliche Activepieces-/KI-Aufrufe verwandelt.

### Owner-Kontrollfläche — zu implementieren

| Anzeige/Bedienung | Aussage |
| --- | --- |
| Provider und Tarif | Activepieces Free; tatsächlich verifizierter Kontingentstand mit Zeitpunkt |
| Freigabe/Pause | Nur neue externe Läufe stoppen, laufende Aufträge separat kennzeichnen |
| Veröffentlichtes Flow-Mapping | zugelassene Flow-ID und Version pro Fähigkeit |
| Laufkontingent | reservierte/verwendete App-Läufe, nicht fälschlich alle AP-Kontoläufe |
| Monatskosten | bestätigte Istwerte, offene Reservierungen, Schätzungen getrennt |
| Sicherheitsreserve | nicht frei verfügbare Budgetreserve |
| Fehlende Preise | deutlich „nicht kalkulierbar“, keine Nullwerte |
| Wiederholung | nur bei sicherer Idempotenz oder bewusster Prüfung |
| Änderungsverlauf | handelnder Owner, Zeitpunkt, Revision, Begründung und vorher/nachher |
| Sparmodus | neue teure Aufträge begrenzen; keine versehentliche Sperre eigener Datenpflege |

Noch keine solche vollständige Kontrollfläche oder Livekontingentprüfung vorhanden.
Ein grüner Flow-Schalter ist kein Kosten- oder Sicherheitsnachweis.

### Kalkulation

Deckungsbeitrag je Abo und Abrechnungszeitraum:

`bestätigter Nettozufluss − KI − Firebase − Activepieces − Supportanteil − Rückerstattungsreserve`

Nettozufluss nach tatsächlich belegten Store-/Zahlungsgebühren, steuerlicher
Behandlung und Erstattungen zuliefern. Keine pauschale Gebühren-/Steuerquote erfinden.
Fixkosten und weitere Betriebskosten fehlen ggf.; Deckungsbeitrag ist nicht Gewinn.
Kosten pro aktivem Nutzer UND pro zahlendem Nutzer zeigen; Free-Nutzer verbrauchen
ebenfalls Ressourcen. Niedrige, typische und hohe Nutzung sowie Missbrauchsfall
berechnen. Preis oder Quoten erst freigeben, wenn hohe plausible Nutzung plus Reserve
wirtschaftlich tragbar ist. Bei unbekannten Kosten bleibt die Freigabe unentschieden.

15 EUR betreffen bisher nur die geschätzte Owner-KI-Reservierung. Dieses Budget nicht
auf alle Nutzer, Firebase oder AP umdeuten. Keine neuen Eurogrenzen ohne Ownerentscheidung.

## Für Techniker

### Autorisierter Ablauf

1. Client sendet accountgebundenen Entwurf und stabile commandId, keine vertraute Rolle.
2. Firebase prüft Auth/App Check, Kontolöschstatus, servergültiges Abo und Fähigkeit.
3. Transaktion liest versionierte Ownerpolicy und Zeitfensterledger. Derselbe Auftrag
   liefert bei Wiederholung denselben Zustand statt eine zweite Reservierung.
4. Reservierung berücksichtigt bestätigte Preisquelle, maximales Laufbudget, tägliche
   App-Läufe, Parallelität, Monatsbudget und Sicherheitsreserve.
5. Private Outbox leitet nur erlaubnisbegrenzte Daten an genau den freigegebenen Flow.
   Webhook-URLs/Secrets bleiben serverseitig. Keine Zahlungsdaten, Chatverläufe oder
   fremden Kontoinhalte im generischen Payload oder Log.
6. Activepieces prüft Vertrag/Signatur und requestId, führt begrenzte Schritte aus.
   Schutz gegen Schleife Firebase → AP → Firebase → AP gehört an beide Enden.
7. Authentifizierter Callback meldet zur selben ID queued/running/completed/failed.
   Übergänge revisionsgeprüft; spätes running darf completed nicht zurückdrehen.
8. Bei Timeout bleibt unklarer Ausgang prüfbar. Nicht automatisch denselben externen
   Schreibvorgang neu starten. Clientabbruch ist kein Beweis eines Serverabbruchs.
9. Ergebnis und belegter Verbrauch werden abgeglichen. Reservierung nicht doppelt
   als Istkosten zählen. Ohne Nachweis nicht als kostenfrei erstatten.

### Preis-/Kontingentquellen

AP-Free-Kontingent im tatsächlichen Konto prüfen: öffentlich beworbene Limits können
sich ändern oder von Bestands-/Selfhost-Tarifen abweichen. Appledger sieht weder
manuelle AP-Läufe noch fremde Projekte, Editor-Tests oder andere Trigger vollständig.
Für eine echte Providergrenze braucht es den passenden AP-Kontrollmechanismus oder
bewusst eingeplante Reserve. Free-Kontingent erschöpft: verständlich pausieren statt
ungeprüft auf bezahlte Alternativen wechseln.

Google-Budgetwarnungen begrenzen Ausgaben nicht automatisch. Neuere serviceabhängige
Spend Caps sind separat auf Berechtigung, abgedeckte Dienste und Verzögerungen zu
prüfen; auch sie sind kein universeller sofortiger Projektdeckel. Instanzlimits
begrenzen Parallelität, nicht alle monatlichen Kosten oder Datenzugriffe.

### Datenminimierung und Überwachung

Privates Laufledger: uid, requestId, capability, erlaubte Flowversion, Policyrevision,
Status, Reservierung, Zeitfenster, Redaktionsstatus, erlaubte Fehlercodes. Niemals
Secrets oder vollständige Prompts zum Kostenmonitoring speichern. Owner erhält
aggregierte Nutzungs-/Kostensicht, nicht pauschale Leserechte auf private Nutzerchats.
Aufbewahrung und Kontolöschung für Outbox/Ledger müssen vor Rollout definiert sein.

## Im Quelltext dieses Schritts

`functions/src/security/automation-cost-policy.js` enthält zwei reine Funktionen:
Zulassungsarithmetik für AP Free und Deckungsbeitragsberechnung. Ungültige/fehlende
Währungs-, Policy-, Berechtigungs-, Usage- oder Preisangaben sperren die Rechnung.
Ganzzahlige EUR-Mikrobeträge, keine Fließkomma-Eurorechnung. Keine erfundenen Limits.

Wichtig: noch nicht in den aktiven Gateway verdrahtet. Kein persistentes Ledger,
keine Ownerkonfiguration, keine neue Kostenabsicherung im Livebetrieb aus diesem
Modul allein. sourceVerified/canAutomate sind Vertragswerte, keine kryptografischen
Beweise; sie müssen vom autorisierten Server ermittelt werden, nie aus Clientinput.
Policyzeitfenster, Revisionmigration, Idempotenz und tatsächliche Reservierung sind
vom künftigen transaktionalen Adapter zu prüfen.

## Nächste Umsetzung

- [ ] Bestehenden Gateway extrahieren; einen autoritativen Eintritt statt neuer paralleler Pfade.
- [ ] Private versionierte Policy, transaktionales Ledger und Outbox mit Löschvertrag.
- [ ] AP-Flowvertrag und Callbackstatus auf beide Seiten anwenden; veröffentlichte Version prüfen.
- [ ] Owneroberfläche mit Freigabe, Quoten, Schätz-/Istvergleich und Audit.
- [ ] Consumeranzeige für Abo/Restkontingent/pausierte externe Automation auf beiden Plattformen.
- [ ] Rollen-, Parallelitäts-, Retry-, Aboablauf-, Lösch- und Kostenabnahme separat freigeben.

Referenzen, am 24.10.2026 gelesen:
- https://www.activepieces.com/pricing
- https://docs.cloud.google.com/billing/docs/how-to/budgets
- https://docs.cloud.google.com/billing/docs/how-to/budgets-spend-caps
- https://firebase.google.com/docs/functions/manage-functions
