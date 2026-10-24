# Chat: begrenzter Start, noch nicht live

Stand 24.10.2026. Backendquoten im Quelltext verdrahtet. Kein Deploy, keine
Aktivierungsflags oder produktive Limits geändert. Kein Testlauf/Modell-/Pushaufruf.
Der früher geprüfte Chatendpunkt liefert 404; Infrastruktur nicht bereitgestellt.

## Technischer Vertrag

Runtime-Config erhält directChatCostPolicy mit vier expliziten ganzzahligen Grenzen:
dailyActions, dailySendAttempts, perUserDailyActions, perUserDailySendAttempts.
Keine erfundenen Gratis-Defaults. Fehlende/ungültige Angaben sperren den Dienst.
Sanitizer akzeptiert maximal 100.000 globale Aktionen, 20.000 globale Sendeversuche,
2.000 Kontoaktionen und 500 Kontosendeversuche pro UTC-Tag. Das sind technische
Konfigurationsobergrenzen, keine Empfehlung oder bestätigte Ownerkontingente.

Der vorhandene accountgebundene Quotentransaktionspfad reserviert zusätzlich im
serverprivaten directChatOperations/dailyCapacity. Tageswechsel setzt die Zähler
logisch zurück; nur ein Aggregatdokument, keine monatlich wachsende UID-Sammlung.
Alle zugelassenen Aktionen zählen, send zusätzlich als Sendeversuch. Auch später
fehlgeschlagene/duplizierte Aktionen verbrauchen ein admission-Kontingent: der Server
hat bereits Ressourcen verbraucht. Die Nachrichten-ID verhindert weiter doppelte
Nachrichten, nicht automatisch doppelte Infrastrukturkosten.

Limits werden innerhalb derselben Transaktion wie Kontolimit/Löschbarriere gelesen
und geschrieben; parallele Zugriffe konkurrieren um dieselbe Tageskapazität.
Unplausible Ledgerwerte werden abgelehnt, nicht als kostenloser Rest ausgegeben.
Runtimecache kann eine Owneränderung bis zu 15 Sekunden verzögern. Bestehende
Moderations-/Löschfreigaben und App-Check-Prüfung bleiben zwingend.

## Für Owner

Vor Aktivierung vier Limits ausdrücklich entscheiden und dokumentieren. Keine
Grenze aus einer geschätzten Nutzerzahl ableiten. Das globale Ledger begrenzt
zugelassene Aktionen, nicht den gesamten Providerverbrauch: fehlgeschlagene oder
abgewiesene Anfragen, Retries, Rules, Speicherung und andere Appbereiche kosten
gegebenenfalls zusätzlich. Ein globales Dokument ist bei höherer Last ein
Contentionpunkt; vor Skalierung Queue-/Quotaarchitektur neu bewerten.

Der bisherige Schätzwert „3–5 Schreibvorgänge je Nachricht“ ist keine belastbare
Messung des aktuellen Backendpfads. Allein Admission schreibt nun Kontobarriere,
Kontolimit und Tagesledger. Danach schreibt send Nachricht, Chatkopf, zwei Inboxen
und zwei Kontobarrieren: insgesamt bis zu neun Schreiboperationen im Erfolgsweg,
zuzüglich Reads/Transaktionswiederholungen. Kosten pro aktivem Nutzer erst anhand
gemessener Nutzung und Datenbankregion bestimmen; bisherige 100–300-Nutzer-
Daumenregel nicht als Freigabe- oder Abrechnungsgrenze verwenden.

## Für Nutzer

Textchat mit Kontaktanfrage und Blockieren/Melden. Kein Activepieces und keine KI
pro Nachricht. Zunächst begrenztes Laden auf Abruf; Echtzeit, Push und Ungelesen sind
noch nicht umgesetzt. Cloudchat ist nicht Ende-zu-Ende-verschlüsselt. Bei Tageslimit
wird weiteres Chatten vorübergehend pausiert; eigene Kontolöschung und Owner-
Moderation laufen über ihre separaten Funktionen, nicht das Chataktionskontingent.

## Rollout-Sperren

Aktualisierung: gezielte lokale Tests inzwischen vom Owner freigegeben, 12 Node-
und 5 Emulatortests bestanden. Blockieren/Melden nutzt jetzt eigenes begrenztes
Kontingent unabhängig von normalen/globalen Tagesgrenzen. Die folgenden ursprünglichen
offenen Punkte gelten insoweit als teilweise überholt; vollständige Betriebsfreigabe
bleibt ausstehend. Siehe `chat-local-verification-2026-10-24.md`.

- Sicherheits-/Rollen-/Parallelitäts-/Quoten-/Kontolöschabnahme weiterhin offen.
- Gemeinsame Aufbewahrungs-/Löschentscheidung, Support und Entsperrverfahren fehlen.
- Blockieren/Melden unterliegt aktuell ebenfalls dem Aktionskontingent: vor größerem
  Rollout separaten missbrauchsgeschützten Sicherheitskanal vorsehen.
- Owneroberfläche zum Konfigurieren/Lesen der neuen Kapazität noch nicht vorhanden;
  Konfiguration nicht aus unautorisiertem Clientinput übernehmen.
- Android-Nutzerchat, Echtzeit/Push und Übersetzungsparität weiter offen.
- Keine pauschale Functionsveröffentlichung: Chat, Moderation und Löschintegration
  gezielt zusammen freigeben. Native Appinstallation ist davon getrennt.

Verifikation: Backend-Syntax und erweiterter statischer Chat-Guard. Keine funktionale
oder ökonomische Sicherheitsgarantie aus diesen Prüfungen.
