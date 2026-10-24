# Supportanfragen und angefragte Live-Unterstützung

Stand 24.10.2026: erste Anfrage-/Zuständigkeitsschicht im Quelltext. Nicht deployed,
nicht auf Nash installiert, nicht als fertiger Livechat freigegeben. Vorhandener
privater Nutzerchat bleibt unabhängig davon live; E-Mail-Support bleibt erhalten.

## Nutzer

iOS: Chats → Kontakt & Support. Kein privater Chatname des Betreibers erforderlich,
kein eigenes Nutzer-Chatprofil für die Supportanfrage erforderlich; Anmeldung bleibt
nötig. Betreff, Anliegen, optional „Live-Unterstützung anfragen“. Rückmeldung nur nach
Serverbestätigung, stabile Anfrage-ID bei Wiederholung. Eigene letzte 30 Anfragen
mit Status und Datum; keine vollständige Inbox oder Echtzeit behauptet. Schließen
beendet die Anfrage, nicht ein Abo/Bestellvorgang. E-Mail-Alternative vorhanden.

Status: requested=Eingegangen, assigned=Zugewiesen, in_progress=In Bearbeitung,
closed=Geschlossen. Live-Wunsch ist Metadatum, kein Verbindungs- oder Wartezeitversprechen.
Noch keine Nachrichtenfunktion im Supportticket. „Verbunden“ wird deshalb nirgends
angezeigt. private Nutzerchats werden nicht automatisch in Support umgewandelt.

## Owner und Bearbeiter

iOS: Chat-Meldungen → Support-Eingang. Owner sieht Supportanliegen, nicht dadurch
private Chats. Zuweisung an eigenes Konto oder exakte UID eines bestätigten
Owner-/Adminkontos. Firebase Auth bestätigt Rolle/Sperrstatus des Zielkontos;
Clientrolle allein reicht nicht für das Zuweisungsziel. Ziel-Kontolöschbarriere greift.
Revisionskonflikt verlangt Neuladen. Nur zugewiesener Support kann übernehmen.

Backend „assigned“ liefert ausschließlich Anfragen der zugewiesenen Person; normale
Nutzer können nicht den globalen Eingang abrufen. Separate native Bearbeiteransicht
und komfortable rollenberechtigte Kontoauswahl noch offen; UID-Feld ist vorläufige
Ownerbedienung, keine fertige Premium-Zuweisungsoberfläche.

## Modul- und Datenvertrag

Neuer App-Check-erzwungener Callable supportRequests in us-central1, maxInstances=1,
Timeout30s. Gate supportRequestsEnabled standardmäßig false. Eigene Collections:
supportRequests, supportRequestLimits, supportRequestOperations. Keine Client-Rules-
Freigabe; nur autorisierte Callables. Kein Activepieces-/KI-/Mailversand pro Aktion.

Request-IDs deterministisch je Nutzer und lokaler commandId. Erneute identische
Anlage erzeugt kein zweites Ticket; geänderte Nutzdaten unter derselben ID scheitern.
Jede API-Aktion zählt zur persönlichen Maximalzahl von 200 pro UTC-Tag, auch spätere
Fehler. Erstellung zusätzlich maximal drei pro Konto / 50 appweit pro UTC-Tag.
Diese konservativen Quellgrenzen sind keine live bestätigte Betriebsentscheidung
oder Garantie eines bestimmten Eurobetrags. Abgewiesene Requests verursachen
gegebenenfalls weiterhin Infrastrukturkosten. Keine automatischen Pollschleifen.

Zwei benötigte zusammengesetzte Indexe sind im Manifest ergänzt: requester/createdAt
und assignedTo/createdAt. Noch nicht live erstellt. Erforderliche Aufbewahrung und
Datenschutzinformation für Support sind gesondert zu prüfen; keine Rechtsfreigabe
aus dieser Technikdokumentation ableiten.

Kontobereinigung erweitert: eigene Tickets und Supportlimits löschen; zugewiesene
fremde Tickets entzuweisen, revision erhöhen und nicht abgeschlossene Tickets wieder
requested. Kein Wiederanlegen gelöschter Konten. Die Erweiterung ist noch nicht in
der heute früher veröffentlichten Kontolöschfunction aktiv: Supportgate bis zum
gemeinsamen gezielten Rollout zwingend geschlossen halten.

## Prüfung

Sieben lokale neue Supportfälle plus 17 bestehende Chat-/Ownerfälle bestanden.
Geprüft: Anmeldung/App Check/Gate, Retry, Fremdzugriff/Queue, Owner-Zuweisung und
Staffübernahme, Revision, persönliche Erstellungslimits und Löschbereinigung.
In-Memory-Double, kein Support-Firestore-Emulator-/IAM-/Geräte-/Lastnachweis.
iOS-Debug-Gerätebuild erfolgreich, statischer Chat-Guard/Backendsyntax geprüft.
Keine weiteren Test-Suites, keine echten Anfragen/Nachrichten/Benachrichtigungen.

## Bis zur eigentlichen Live-Unterstützung

- Nachrichtenkanal pro Ticket erst nach Übernahme, ausschließlich Requester und
  aktuell zugewiesene Person; bei Neuzuweisung Rechte sofort serverseitig prüfen.
- Bestätigter Zustell-/Wartestatus, Push und Verfügbarkeit; keine falsche Onlineanzeige.
- Owner- und Bearbeiter-Audit, saubere Suche/Kontoauswahl, Support-/Beschwerdeprozess.
- Statusfenster paginieren, ausdrückliches Abschließen mit Bestätigung, Übersetzungen.
- Android-Parität, eigener Settings-/Gastkontakt-Einstieg statt nur angemeldetem Chat.
- Emulator-/Rules-/Parallelitäts-/Neuzuweisungs-/Löschabnahme, dann gezielter Deploy
  von Supportcallable, nötigen Indexen und Löschintegration; erst danach Gate setzen.
