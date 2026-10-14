# Projektanfragen: vorbereitete dauerhafte Mailwarteschlange

Stand: 15. Oktober 2026. Implementierter Quelltext, keine Tests/Builds, Scheduleraufrufe, Mailzustellung oder Veröffentlichung. Lokale Formulare bleiben ohne Versandfunktion.

## Ablauf

### Betriebssperre und fehlerhafte Aufträge · 15. Oktober (ungetestet)

Der vorbereitete Worker verlangt jetzt einen expliziten Freigabe-Callback; ohne ihn wird nicht verarbeitet. Der Scheduler prüft den separaten Versand-Schalter sowie frisch gelesenen globalen Lockdown/userWritesEnabled-Zustand vor dem Lauf und erneut vor jedem Claim. Pausieren beansprucht keinen weiteren Auftrag und verbraucht keinen SMTP-Versuch. Eine Sperre nach dem letzten Check kann eine bereits begonnene Zustellung nicht rückgängig machen; kein global atomarer Cloud-/SMTP-Abbruch wird behauptet. Bereits angelegte Aufträge können später unabhängig vom Schalter für neue Einreichungen verarbeitet werden, wenn Versand wieder ausdrücklich aktiviert wird.

Ein unerwarteter Jobstatus oder widersprüchliche requestId wird nach erfolgreicher Transaktion als job_invalid ohne weitere Fälligkeit zur Prüfung geparkt. Terminale Jobs mit versehentlich verbliebenem dueAt erhalten keinen neuen Versand; nur die Fälligkeit wird entfernt. Ein einzelner Fehler beim Claim-/Abschlusscommit wird gezählt und unterbricht nicht sämtliche weiteren geladenen Aufträge. Nach möglicherweise erfolgtem SMTP und fehlgeschlagenem Abschluss bleibt die Lease bestehen; die nächste Bearbeitung parkt delivery_unknown. Defekte/fehlende dueAt-Werte, die die fällige Abfrage gar nicht erreicht, brauchen weiterhin einen eigenen Datenabgleich.

Zusammenfassungen enthalten Fehler-/Prüfzähler ohne Kontakt-/Briefingkopien. Prüf- oder Datenbankfehler erzeugen zusätzlich ein Server-Errorlog. Das ist noch keine konfigurierte Betreiberalarmierung, Pushmeldung oder nachgewiesene Log-Überwachung. Wiederholt nicht schreibbare erste Aufträge können spätere Daten trotz Einzeljob-Isolation weiter verzögern; ein allgemeiner Datenbankausfall ist nicht lokal heilbar.

Zusätzlich vor Freigabe prüfen: global pausierter Lauf ohne SMTP/Claim, Sperre zwischen zwei Jobs, Falschreferenz, unbekannter Status, terminaler Job mit dueAt und Commitfehler bei einem von mehreren Aufträgen. Nicht ausgeführt. Neuer job_invalid-Status wird in den bestehenden UI-Ansichten bis zu eigener Beschriftung als unbekannter prüfpflichtiger Zustand angezeigt; keine falsche Erfolgsanzeige. Keine Tests/Builds oder echte Nachrichten.

### Android-Owneransicht nachgezogen (ungetestet)

Die Android-Shopsteuerung bietet jetzt Projekt-Benachrichtigungen als separaten lesenden Einstieg. Der vorhandene serverbasierte Owner-Leser ist auf zwei feste Quellkonfigurationen beschränkt; Compose-State wird per Quelltyp getrennt. Outbox nutzt createdAt-Sortierung, 100 Datensätze pro Seite, explizites Nachladen und lokale Referenz-/Statussuche. Zahlungsumgebungsfilter und Stripe-Felder erscheinen dort nicht. DE/EN erklären Status, Versuche und Fälligkeit/Lease; eine SMTP-Annahme heißt ausdrücklich nicht Inboxzustellung. Konto-/Ownerprüfung und keine persistierten Saveable-Belegdaten bleiben erhalten.

Kein Versand-/Lösch-/Freigabebutton und keine Livekonfigurationsprüfung. Die vorangehende iOS-Etappe ist damit in ihrer Leseoberfläche nachgezogen, nicht im operativen Review-/Alarmprozess. Gemeinsame Geräteprüfung, Fehlerfälle und Indexbedarf bleiben offen. Keine Tests/Builds/Datenbankabfragen durch Werkzeuge oder Veröffentlichung.

### Erste iOS-Owneransicht (ungetestet)

Unter Shop verwalten → Finanzen → Projekt-Benachrichtigungen ist eine lesende Outboxübersicht ergänzt. Sie verwendet denselben beschränkten Server-Leser wie die Zahlungsprüffälle, konfiguriert für projectInquiryOutbox/createdAt. Je Seite 100 Datensätze, explizites Nachladen, lokale Referenz-/Statussuche, Anzeige von Rohstatus und DE/EN-Erklärung, Anfragekennung, Transportversuchen und geplantem Prüf-/Leasezeitpunkt. Keine Kontaktdatenkopie und keine Versand-, Lösch- oder Freigabeaktion.

Die vorhandene Owner-/UID- und Generationprüfung des Lesers bleibt erhalten. Beide Quellen verwenden feste interne Collectionnamen, keine vom Nutzer eingegebenen Datenbankpfade. Ein Fall „sent“ heißt ausdrücklich nur Transportannahme. Fälligkeit ist keine garantierte Zustellzeit und die Oberfläche behauptet nicht, die deaktivierte Verarbeitung sei bereits aktiv. Aktuelle Schedulerkonfiguration wird hier nicht live ausgelesen. Android-Parität, Alarmierung und kontrollierter Supportabgleich bleiben offen. Keine Tests/Builds/realen Datenbankabfragen durchgeführt.

Nur für den neuen Typ `project_inquiry`: Die Einreichung legt Anfrage und `projectInquiryOutbox/{requestId}` in derselben Firestore-Transaktion an. UUID-/Fingerprintprüfung und Mengenlimits bleiben erhalten. Bestätigt wird die Speicherung mit `notificationStatus: pending`, nicht Mailzustellung. Identische erneute Einreichung liefert den bestehenden Stand, ohne einen zweiten Auftrag zu erzeugen. Support und Produktionsrechner behalten ihren bisherigen direkten Versandpfad.

Vorbereitete Schedulerfunktion `processProjectInquiryNotifications`: alle fünf Minuten, maximal drei fällige Aufträge pro Lauf, eine konfigurierte Instanz, 120 Sekunden Timeout. Aufrufe sind durch `PROJECT_INQUIRY_NOTIFICATIONS_ENABLED=true` separat freizuschalten; die Umgebungsvorlage hält diesen Schalter und `PROJECT_INQUIRIES_ENABLED` auf false. Ein deployter Scheduler könnte auch bei deaktiviertem Funktionspfad Infrastrukturaufrufe/Kosten verursachen; es wurde nichts deployt.

Der Worker liest nur fällige `dueAt`-Belege und beansprucht jeden Auftrag transaktional. Er setzt eine fünfminütige Lease sowie einen Claim-Identifier und maximal einen äußeren SMTP-Versuch. Es erfolgt kein SMTP-Aufruf innerhalb einer Firestore-Transaktion. Abschluss aktualisiert Auftrag und noch vorhandene Anfrage gemeinsam, sofern der Claim weiterhin passt; fehlende Anfragen werden nicht neu angelegt.

## Zustände und Wiederaufnahme

- `queued`: dauerhaft gespeichert, noch kein SMTP-Versuch.
- `smtp_missing`: keine nutzbare Konfiguration; SMTP wurde nicht aufgerufen. Neuer Versuch frühestens nach 30 Minuten, ohne Kontingent eines Versandversuchs zu verbrauchen. Auch ungültige neue SMTP-Konfiguration wird so aufgeschoben und ohne Secretinhalt geloggt.
- `sending`: Versuch beansprucht; Lease-Zeitpunkt steht in dueAt.
- `sent`: Transport meldet mindestens einen angenommenen und keinen abgewiesenen Empfänger. Das bestätigt keine Inbox-Zustellung, keinen menschlichen Empfang und keine Projektannahme.
- `delivery_unknown`: SMTP-Fehler, nicht eindeutige Annahme oder abgelaufener sending-Claim nach Prozessabbruch. Kein automatischer zweiter Versand; kontrollierte Provider-/Supportprüfung nötig.
- `request_missing`: Anfrage fehlt oder hat einen unerwarteten Typ; kein Versand und keine automatische Wiederanlage.

Stabile Message-ID dient dem Providerabgleich, ist aber keine garantierte Deduplizierung durch SMTP. Sie verwendet eine technische `.invalid`-Domain, die vor Produktionsfreigabe auf eine vom Betreiber kontrollierte Domain umzustellen ist. Scheitert der Datenbankabschluss nach möglicher SMTP-Annahme, bleibt zunächst sending stehen und wird später delivery_unknown. Das ist bewusst keine behauptete Genau-einmal-Zustellung. Terminale Prüfzustände haben kein dueAt mehr und werden nicht endlos abgearbeitet.

## SMTP-Konfiguration und Datenschutz

Der neue Worker akzeptiert eine einfache smtp-/smtps-Verbindungs-URL ohne Query, Fragment oder Pfad. Port 465/smtps verwendet direktes TLS; sonst ist STARTTLS erforderlich. Zertifikatsprüfung wird nicht abgeschaltet. Verbindungs-/Begrüßungs-/Socketzeitlimits werden am Transport gesetzt. URL-Sonderoptionen aus dem bisherigen Direktversand werden nicht still übernommen; Kompatibilität ist vor Freigabe zu bestätigen. Fehlende Konfiguration löst keine kostenpflichtige Versandprobe aus.

Outbox enthält Referenz, Status, Versuchszähler, Claim und Zeitpunkte, nicht noch eine Kopie des Briefings. Der Worker liest das Briefing erst zum Versenden. Owner kann Aufträge laut lokalen Rules lesen; alle Client-Schreibzugriffe sind verboten. Es gibt noch keine Admin-Outbox-Oberfläche, kein Pushsignal, keine dauerhafte Fehlalarmierung und keine Lösch-/Aufbewahrungspolitik für Anfrage-/Outboxdaten. Ein fehlender Empfangskanal darf deshalb nicht als vollständig gelöster Betriebsprozess gelten.

## Vor Aktivierung prüfen

Nach erneuter Testerlaubnis: atomare Anlage und Doppelaufruf, parallele Worker, Fehlkonfiguration, fehlende Anfrage, Transportannahme/-ablehnung/-timeout, Prozessabbruch vor/nach SMTP, DB-Abschlussfehler, abgelaufene Lease und alter Claim gegen neuen Stand. Sicherstellen, dass Support/Rechner unverändert bleiben. Index-/Scheduler-/Secretzugriff und reale Anbietersemantik im ausdrücklich freigegebenen Testmodus prüfen. Aktuelle Implementierung braucht weiterhin Zugriffsschutz, Operatorprozess für delivery_unknown, passende Message-ID-Domain, Privacytexte und sichtbare Status-/Versandintegration. Keine automatische Aktivierung aus dieser Vorbereitung ableiten.
