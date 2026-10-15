# Gezielter Shop-Rules-Rollout

Projekt: `skydown-a6add`, Release `cloud.firestore`.
Vom Betreiber ausdrücklich freigegeben nach bestätigten Permission-Fehlern beim Öffnen der Shopverwaltung.

## Veröffentlichter Stand

- Vorher: `projects/skydown-a6add/rulesets/b9661ef8-4760-489c-baed-f5a89dfc6a61`
  (Release vom 2026-08-06).
- Nachher: `projects/skydown-a6add/rulesets/7826a6c8-4ce4-4c4e-8e50-04684da0c1c8`.
- Aktiviert: 2026-10-15, 18:00:50 UTC.
- SHA-256 des veröffentlichten Quelltexts:
  `a2dcde12ba8362eb0227d8198f02ee4c0d290c38852d9934479062a180162389`.

`firestore.before.rules` ist die gesicherte vorherige Livequelle.
`firestore.shop-patch.rules` ist die neue Livequelle, nicht die vollständige lokale Modernisierungsdatei.

Einzige Änderung: drei neue, vorher fehlende Collection-Matches:

| Collection | Lesen | Schreiben |
| --- | --- | --- |
| merchCategories | öffentlich, wie Produktkatalog | nur bestehende Ownerprüfung |
| merchandiseCosts | nur bestehende Ownerprüfung | nur bestehende Ownerprüfung |
| orderFinancials | nur bestehende Ownerprüfung | kein Clientzugriff |

Keine personenbezogenen Bestell-/Kontodaten gelesen oder verändert. Keine Rollen-/Claimänderung.
Storage-Regeln, App Check, Cloud Functions, Zahlungsanbieter und App Store unverändert.
Es wurden keine funktionalen Tests oder echten Bestellungen ausgeführt.

## Nachweis und Rücknahme

1. Vor Veröffentlichung Live-Ruleset mit erwarteter ID und gesicherter Quelle abgeglichen.
2. Geprüft, dass Entfernen der einzigen Shop-Ergänzung exakt die vorherige Quelle ergibt.
3. Firebase Rules API hat neuen Ruleset erstellt und damit die Quelle syntaktisch/semantisch akzeptiert.
4. Unmittelbar vor Aktivierung Release-ID erneut gegen Ausgangsstand geprüft.
5. Nach Aktivierung Release erneut gelesen; aktive Ruleset-ID und vollständiger Quelltext exakt bestätigt.

Eine Rücknahme ist durch erneutes Verknüpfen des alten Rulesets möglich, aber nur nach bewusster
Freigabe und Prüfung, dass seitdem keine anderen Änderungen aktiv wurden. Keine automatische Rücknahme.

## Wichtige Grenzen

Die große lokale `firestore.rules` enthält weitere, noch nicht gemeinsam veröffentlichte Änderungen.
Ein pauschales `firebase deploy --only firestore:rules` wäre daher **nicht** derselbe gezielte Rollout.
Der alte Live-Order-Owner-Schreibzugriff wurde ausdrücklich nicht als Nebeneffekt verändert. Weitere
Security-/Lifecycle-Änderungen erfordern gesonderte Freigabe/Abnahme und Backend-Kompatibilitätsprüfung.

Manuelle Fulfillment-Funktion und ihre privaten Lese-/Historienregeln sind damit nicht ausgerollt.
Dies aktiviert keine neue Zahlungsart, Produktion, Rechnung oder Mailzustellung. Betreiber soll nun
Shopverwaltung neu öffnen und Kategorien/Entwürfe/Kostenpflege auf dem Handy abnehmen. Ein leerer
Serverkatalog ist gültig. Bleibende Fehler erfordern den konkreten Bereich/Fehlertext, nicht eine
pauschale Freigabe privater Daten.
