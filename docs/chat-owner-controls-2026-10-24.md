# Kostenloser Textchat: Ownersteuerung im Quelltext

Stand 24.10.2026. Kein kostenpflichtiges Chatabo, kein KI-/Activepieceslauf pro
Nachricht. Bestehender Chat erfordert Anmeldung und ein eigenes Chatprofil, keine
KI-Planberechtigung. „Kostenlos für Nutzer“ ist keine Zusage kostenlosen Betriebs.
Keine Cloudfreischaltung, produktiven Quotenänderungen oder Geräteinstallation.

## Ownerbedienung

iOS: Home → Chats → Flaggen-Icon (Chat-Meldungen) → Chatbetrieb & Tageslimits.
Die Steuerung bleibt erreichbar, auch wenn der Nutzerchat noch nicht freigegeben ist;
vor Deployment des neuen Callables erscheint jedoch ein Serverfehler.

Ansicht zeigt gelesenen Serverzeitpunkt, UTC-Tag, zugelassene Aktionen und
Sendeversuche, aktuellen Freigabe-/Moderations-/Löschstatus und vier Tagesgrenzen.
Fehlende Werte sind unbekannt, keine Verbrauchs- oder Billingnull. Keine
Nachrichteninhalte, Nutzerlisten oder fingierte Eurobeträge im Betriebsstatus.

Grenzen bearbeiten: alle vier Werte, Begründung und serverseitige Revision notwendig.
Clientvalidierung ist nur Eingabehilfe; Server prüft Typ, technische Obergrenze und
Konsistenz (Senden ≤ Aktionen, persönliche Grenze ≤ globale Grenze). Gleichzeitige
Bearbeitung verursacht Revisionskonflikt statt stilles Überschreiben. Erfolgreiches
Speichern setzt den heutigen Verbrauch nicht zurück und schaltet den Chat nicht ein.

Pausieren: ausdrücklich bestätigen, Begründung protokollieren. Nur directChatEnabled
wird false; übrige App-/Shop-/KI-/Uploadflags und Moderations-/Löschfreigaben bleiben
unverändert. Bereits laufende Aufrufe können abschließen, Runtimecache bis 15 Sekunden.
Eine Erst-/Wiederfreischaltung hat diese erste UI bewusst noch nicht.

## Backend und Datenvertrag

Neuer gezielter Callable directChatOperations, App Check zwingend, assertOwner plus
expliziter signierter owner-Claim. Keine E-Mail-Fallbackberechtigung für diese Aktion.
Aktive Kontolöschbarriere sperrt Bedienung. Keine Client-Firestore-Freigaben.

status liest lediglich system/runtimeConfig und directChatOperations/dailyCapacity.
saveLimits/pause schreiben ausgewählte Felder transaktional mit
directChatOperationsRevision. Audit liegt serverprivat in directChatOperationAudit:
Actor-UID, Zeitpunkt, Aktion, Begründung, alte/neue Policy und Freigabestatus.
Keine Secrets, Chatnachrichten oder beliebige Datenbankpfade aus dem Request.
Audit-Aufbewahrung/Anonymisierung im Kontolöschprozess vor Livefreigabe entscheiden;
der neue Auditpfad darf nicht als bereits vollständig bereinigt bezeichnet werden.

## Kosteninterpretation

Das Tagesledger misst normale zugelassene Chataktionen, nicht alle Infrastruktur-
zugriffe: Sicherheitsaktionen, abgewiesene Anfragen, Retries, Ownerstatusaufrufe und
Speicher verursachen gegebenenfalls weitere Kosten. Kein Echtzeit-Billingfeed.
Status wird bewusst manuell geladen, kein Polling/Listener und kein Activepiecesaufruf.
Jede protokollierte Änderung und jeder Statusaufruf hat selbst Datenbankkosten.

Vorgeschlagene Startwerte 3.000/500 appweit und 200/50 je Konto sind kein bestätigter
Liveverbrauch oder garantierter 5-EUR-Monatsdeckel. In dieser Umsetzung wurden keine
Limits live geschrieben und keine Gratis-Defaultwerte still eingesetzt.

## Verifikation und weitere Arbeit

17 lokale Chat-/Operationsfälle und 6 echte Firestore-Emulatorfälle bestanden.
Neuer Parallelfall: zwei Owneränderungen mit derselben Revision erzeugen genau
einen Commit und einen Auditeintrag. Clientdeny umfasst jetzt auch den Auditpfad.
iOS-Debug-Gerätebuild erfolgreich; zunächst falschen NavigationLink-Initializer
im Build erkannt und vor erfolgreichem Wiederholungsbuild korrigiert.
Kein Beweis der produktiven IAM-/Transport-/App-Check-/Geräteintegration.
Keine allgemeine Freigabe anderer Tests, Reminder-/Billing-/Storeänderungen.

Offen: tatsächlicher Billingadapter mit Zeitraum/Währung/Verzögerung; kontrollierte
Erstfreigabe; Budgetalarm-/Auswertungsprozess; Support/Entsperren/Aufbewahrung;
Android-Owneransicht und Android-Nutzerchat; native visuelle Abnahme. Nur gezieltes
Deployment der fertigen Chatfamilie nach gemeinsamer Freigabe, kein breiter Release.
