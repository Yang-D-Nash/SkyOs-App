# Erinnerungsversand: erste isolierte Zuverlässigkeitsschicht

Quellstand 24.10.2026, nicht bereitgestellt. Kein Push versendet, keine Live-Daten
geändert. Kein vollständiger Abschluss von P0 des Consumer-Workflow-Plans.

Der Scheduler delegiert an ein eigenes injiziertes Modul. Eine serverprivate,
aus dem Dokumentpfad abgeleitete Operations-ID wird transaktional mit create
reserviert. Parallele/erneute Läufe sehen die bestehende Operation und senden
nicht blind erneut. Eine unklare Providerantwort wird review_required, nicht Erfolg.
Ein Prozessabbruch nach der Reservierung lässt claimed stehen und benötigt Prüfung;
es gibt absichtlich kein automatisches Lease-Replay eines möglicherweise versendeten Push.

Der Worker ändert den Aufgabenstatus nicht mehr. Er schreibt ausschließlich
notificationStatus/Transportzahlen, solange das Dokument noch existiert, scheduled
ist und derselbe Zeitpunkt vorliegt. Kein Wiederanlegen gelöschter Erinnerungen.
accepted_by_transport bedeutet nicht, dass das Gerät die Nachricht angezeigt hat.
Ein abschließender Nutzerstatus bleibt completed/cancelled; Altbestände werden nicht
automatisch umgedeutet. Ein fehlender Token bleibt ein sichtbarer Fehlerzustand.

Vor Claim wird eine aktive Kontolöschbarriere berücksichtigt; nach Claim erfolgt
eine erneute Prüfung des Erinnerungsdokuments. Zwischen Prüfung und externem Push
bleibt eine Race-Bedingung bei Abbruch/Löschung. Genau-einmal-Zustellung ist nicht
garantiert. Maximal eine Functioninstanz mit concurrency=1 ergänzt die Transaktion,
ersetzt sie aber nicht.

## Vor Deployment zwingend offen

- Eigene indexierte Deliveryqueue statt wiederholtem Scannen offener Aufgaben.
  Aktuell maximal fünf Seiten à 200 Dokumente und 90 Sekunden pro Lauf. Bereits
  benachrichtigte offene Aufgaben bleiben scheduled: ein großer Altbestand kann
  dadurch spätere Aufgaben verdrängen. Das ist eine bekannte Rollout-Sperre, kein
  produktionsfertiges Queueverfahren und keine Kosteneinsparungszusage.
- Prüfung/Wiederaufnahme von claimed/review_required mit Operationszuständen,
  Zustellrevision und bewusster Betreiberentscheidung; keine automatische Doppelzustellung.
- Gleichzeitige Bearbeitung, Neuterminierung und lokale Notifications: eine Operation
  gilt derzeit je Reminder-ID, nicht je Zustellrevision. Neu terminierte bestehende
  Erinnerungen werden nach altem Claim nicht automatisch nochmals versendet.
- Kontolöschung muss private reminderDeliveryOperations nachweislich einbeziehen.
  Aktueller Rules-Deny schützt vor Clientzugriff, ersetzt keine Aufbewahrungsstrategie.
- Clientdarstellung für notificationStatus, eindeutige lokale-vs-Server-Zuständigkeit,
  vollständige Index-/Rules-/Parallelitäts-/Timeout-/Crashabnahme.
- Keine bestehende Schedulerfunktion isoliert deployen, bevor diese Punkte und der
  gemeinsame Client-/Datenvertrag geklärt sind.

Verifikation: Syntaxprüfung aller Backendmodule und gezielter statischer Guard;
keine Funktionstests nach bestehender Betreiberentscheidung. Die Guards prüfen
Quelltextmerkmale, keine tatsächliche Transaktions-/Versandsicherheit.
