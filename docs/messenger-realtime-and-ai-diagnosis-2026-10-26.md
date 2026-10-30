# Messenger: erster nativer Echtzeit-Umbau und separater KI-Ausfall

## Auftrag und Status

Mobiler, flüssiger Nutzerchat mit automatisch eintreffenden Nachrichten statt manueller Aktualisierung. Owner hat gezielte lokale Firebase-Emulator-Tests ausdrücklich genehmigt. Diese Änderung ist lokal: keine Rules-/Functionsbereitstellung, keine Installation/Storeeinreichung, keine neue Livefreischaltung, keine privaten Nachrichten oder echten Modellaufrufe. Der Chat-Serverdeploy vom 25.10. bleibt davon getrennt.

## Umsetzung iOS

- SDK-freier Beobachtungsvertrag unter Models; Firebase-Listener separat im Chat-Service.
- Livefenster maximal 30 eigene Inbox-Einträge und 40 Nachrichten im ausgewählten Gespräch. Keine Vollkatalogabfrage, keine periodischen Vollabfragen und keine erfundenen Online-/Lesesignale.
- Listener werden bei Navigation und Hintergrundwechsel entfernt. Rückkehr verbindet erneut. Generationstoken und Kontoabgleich verwerfen verspätete Rückmeldungen. Verbindungsstatus mit bewusster Wiederverbindung und manueller Aktualisierung als Rückfall.
- Nachrichten benötigen weiterhin serverseitige Sendefreigabe; keine direkten Clientwrites. Anzeige einer eigenen Nachricht erst nach Serverbestätigung, sofort ohne zusätzlichen Nachrichtenabruf; Request-ID bleibt bei Fehlversuchen stabil. Vorläufige lokale Zeit wird durch einen späteren Serversnapshot ersetzt, nicht als Zustell-/Lesebestätigung ausgegeben.
- Zeitlich ältere Nachrichten werden beim Senden nicht mehr durch die jüngste Seite ersetzt. Ein veralteter initialer Abruf überschreibt keinen inzwischen eingetroffenen Live-Snapshot. Kein persistenter Outbox-/Offline-Sendevertrag; unbestätigte Entwürfe bleiben in der Ansicht.
- Verlauf startet unten, zurückhaltendes automatisches Nachführen am Ende, interaktives Tastaturausblenden und Reduce-Motion-Berücksichtigung. Die ganze Chatansicht wird nicht mehr pauschal blockiert. Sendespinner von allgemeinem Laden getrennt; Support-Komponente an den geänderten Composervertrag angepasst.
- Der Firestore-Service verwendet die bestehende appweite Cachekonfiguration. Keine Zusage „nur RAM“: SDK-Cache kann auf dem Gerät bestehen bleiben. Cache-Snapshots werden nicht als autorisierte Liveantwort an die UI gegeben; Authkonto und serverbestätigte Snapshots sind erforderlich. Vollständige Offline-/Logout-/Gerätespeicherabnahme offen.

## Rules und Sicherheit

Zusätzliche direkte Leserechte sind standardmäßig aus: `system/runtimeConfig.directChatRealtimeEnabled` muss ausdrücklich true sein. Bestehende Chat-, Moderations-, Lösch- und Lockdowngates bleiben erforderlich. Keine Ownerausnahme für fremde Nachrichten. Nur eigene Inbox, aktive 2er-Mitgliedschaft und Nachrichten eines nicht gesperrten/nicht zu löschenden Teilnehmerpaars. Queries müssen ein explizites Limit <=30/40 haben; direkte Writes/Deletes, Chatparentdaten und private Quoten-/Moderationsdaten bleiben gesperrt.

Emulatortests enthalten Gateausfälle, anonyme/fremde/Ownerzugriffe, unbeschränkte Abfragen, Schreibumgehungen, Sperren und Kontolöschung. Erste Annahme „reine Änderung des Parentstatus erzeugt sofort einen Fehler in einem laufenden Messages-Listener“ wurde im Emulator **nicht** bestätigt (Timeout). Das ist dokumentierte Verifikationsgrenze, nicht durch einen neuen Test beseitigt. Ein nach Blockierung neu erzeugtes lokales Fixture-Nachrichtenereignis wird dem aktiven Listener dagegen mit permission-denied verweigert. Die App beobachtet zusätzlich die Inbox und beendet ihren Nachrichtenlistener bei gemeldeter Blockierung. Geräte-/Mehrgeräte-/Statusentzugsabnahme bleibt vor Rollout erforderlich.

## Kosten und Auslieferungsgrenzen

Liveabonnements verursachen Datenbankreads inklusive ggf. Security-Rule-abhängiger Dokumentreads, Initialfenster und Wiederverbindungen. Das sind **keine** kostenlosen/unbegrenzten Events. Die bisherigen Callable-Tageszähler zählen diese direkten Listenerreads nicht. Deshalb vor Freischaltung eigene Read-/Session-Kostensicht, Missbrauchsprüfung, App-Check-Enforcement für Firestore und aktive Geräte-/Reconnecttests abgleichen. Querylimits sind kein garantierter Rechnungsdeckel. Keine bestehende 200-Aktionen-Quote als Schutz dieser Listener behaupten.

Android-Nutzerchatparität ist hier nicht umgesetzt; die gefundenen Android-Chatdateien betreffen KI, nicht diesen Nutzer-Messenger. Push, Ungelesen, Tippindikator, sichere Offline-Outbox und Ende-zu-Ende-Verschlüsselung werden nicht als fertig behauptet. Diese Änderung erreicht keine vollständige WhatsApp-/Telegram-Parität. Neuer Client plus gezielt freigegebene Rules/Runtimekonfiguration erforderlich; kein unsichtbares UI-Update der installierten App.

## Separate KI-Diagnose (nur lesend)

Cloud-Functions-Metadaten: generateAiText, skydownAgent und authorizeAiUsage ACTIVE, letzte Aktualisierung jeweils 13.10.2026. AI_ESTIMATE_CURRENCY fehlt in deren sichtbarer Laufzeitumgebung; neues Paid-Policygate nicht aktiviert. Ein Quelltextbudget gilt deshalb nicht automatisch als dort bereits ausgerollt. Die Logs wurden nur auf Fehlerklassen/Modellnamen aggregiert, ohne Prompts/Nutzerinhalte auszugeben: zwei generateAiText-ERRORs seit 25.10. mit NOT_FOUND für gemini-2.5-flash-lite. Damit ist ein tatsächlicher Modellaufruffehler nachgewiesen, nicht nur ein möglicher veralteter Default.

Google dokumentiert Retirement 20.10.2026 für Vertex gemini-2.5-flash-lite. Blaze aktiviert nicht automatisch einen gültigen Modell-/Regionspfad. Ersatz braucht Modell-/Region-/SDK-/Fallbackmigration zusammen mit konservativem Requestkostenvertrag und Ausgabe-/Thinkinglimits. Keine beliebige EUR-Umbenennung alter Schätzzahlen, kein ungeprüfter Full-Backenddeploy. Kein Provideraufruf, keine Modell-/Preis-/Livekontomigration in diesem Arbeitspaket. KI ist damit **noch nicht repariert**.

Quellen: [Google Modelllebenszyklen](https://docs.cloud.google.com/gemini-enterprise-agent-platform/models/model-versions), [möglicher Ersatz 3.1 Flash-Lite und Regionen](https://docs.cloud.google.com/gemini-enterprise-agent-platform/models/gemini/3-1-flash-lite).

## Verifikation

Unsignierter vollständiger iOS-Debug-Gerätebuild nach Composer-Korrektur erfolgreich (Exit 0); gezielte Chat-/Shop-Schichtengrenzen und Whitespaceprüfung bestanden. Vollständiger finaler Firestore-Emulatorlauf: **13 bestanden, 0 fehlgeschlagen**, festes lokales Projekt demo-skydown-chat, darunter aktiver Listener mit neuer Nachricht nach Blockierung. Erster Lauf mit 12 Fällen erfolgreich; zwischenzeitlicher ursprünglicher Revokationstest scheiterte und wurde wie oben beschrieben fachlich eingegrenzt, nicht als erfolgreich ausgegeben. Kein funktionaler Geräte-/Offline-/Multiaccountnachweis aus einem Compilerfolg ableiten.
