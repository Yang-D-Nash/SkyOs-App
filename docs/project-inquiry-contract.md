# Projektanfragen · vorbereiteter Backend-Vertrag

Stand: 14. Oktober 2026. Nur Quelltext, nicht getestet oder veröffentlicht. iOS und Android bieten lokale Entwurfsvorbereitung; kein neuer Versand-Einstieg aktiviert.

Fortschreibung 15. Oktober: Für neue Projektanfragen wird eine Outbox nun atomar mitgespeichert. Ein gesondert deaktivierter Scheduler verarbeitet Aufträge; der neue Anfragetyp sendet nicht mehr inline. Sichere Vorab-Konfigurationsfehler werden aufgeschoben, unklare Versandversuche separat zur Prüfung geparkt statt blind wiederholt. Details und weiterhin offene Operator-/UI-/Prüfarbeit in `project-notification-delivery.md`. Ältere Aussagen unten zur fehlenden dauerhaften Wiederaufnahme beschreiben den vorherigen Zwischenstand. Keine Tests oder Veröffentlichung.

## Android-Entwurfsoberfläche ergänzt

### Feldgenaue Eingabehinweise · 15. Oktober (ungetestet)

Alle sechs Textfelder auf iOS/Android zeigen nun den getrimmten UTF-16-Zähler gegen ihr jeweiliges Limit und einen lokalen Hinweis bei Überlänge. Android markiert das betroffene Feld zusätzlich mit dem Material-Fehlerzustand. Keine stille Kürzung, keine erzwungene vollständige Anfrage fürs lokale Speichern. E-Mail nutzt passende Tastatur ohne Satzkapitalisierung/Autokorrektur; die übrigen Texte bleiben mehrzeilig. Feld-IDs für spätere UI-Prüfungen sind ergänzt. Unverändert: gemeinsame Speichersperre bei Überlänge, lokale Entwurfsspeicherung und deaktivierter Versand. Große Schrift, Tastatur, VoiceOver/TalkBack und Emoji-Grenzen sind vor Freigabe praktisch zu prüfen; keine Tests/Builds ausgeführt.

### Fortsetzung: lokale Löschung und Längengrenzen

Beide Entwurfsoberflächen bieten für gespeicherte, nicht eingefrorene Entwürfe eine eigene lokale Löschaktion. Die Bestätigung benennt ausdrücklich auch ungespeicherte Änderungen und fehlendes Undo. Erst nach erfolgreichem Store-Aufruf wird die Oberfläche auf einen neuen leeren Entwurf zurückgesetzt; Android prüft nach AtomicFile.delete zusätzlich, ob Haupt-/Backup-/temporäre Datei tatsächlich entfernt sind. Es werden keine Serveranfragen, Bestellungen oder Finanzbelege gelöscht. Eingefrorene Einreichungen bleiben in dieser Oberfläche von der Löschaktion ausgeschlossen.

Die Oberflächen erklären die Eingabelimits und sperren Speichern bei Überlänge; keine automatische Textkürzung. Gezählt werden getrimmte UTF-16-Einheiten, nicht sichtbare Grapheme; die UI weist auf Emoji hin. Unvollständige kurze Entwürfe bleiben speicherbar. Präzise Hinweise je betroffenem Feld und weitere Formatvalidierung können folgen; die zentrale Servervalidierung bleibt maßgeblich für einen späteren Versand. DE/EN ergänzt, keine tatsächlichen Nutzerdaten durch Werkzeuge gelöscht, keine Tests/Builds/Veröffentlichung.

Die Android-Leistungsübersicht öffnet jetzt ebenfalls „Projekt vorbereiten“. Der eigenständige Compose-Dialog enthält Leistungswahl, Projekttext, Umfang, Terminwunsch, Budget/Währung und Kontakt. Die Inhalte sind DE/EN lokalisiert; Aktionen haben mindestens 48 dp Höhe. Scrollfläche berücksichtigt Systemleisten und Tastatur. Es gibt nur lokales Speichern, keinen Versand, keine Kontaktfreigabe für eine tatsächliche Übermittlung und keine Buchung.

Laden/Speichern läuft auf Dispatchers.IO. Geladene gesperrte Snapshots bleiben schreibgeschützt; fremde Konto-Kontexte oder defekte Journale werden nicht ersetzt. Normales Schließen/Zurück fragt bei ungespeicherten Änderungen nach; ein Kontowechsel schließt ohne Übernahme in das neue Konto. Während des Speicherns sind Änderungen und normales Schließen gesperrt. Unfertige Eingaben werden bei normalen Compose-Konfigurationswechseln über Saveable-State vorbereitet; ein Prozessende ohne explizite Dateispeicherung ist keine zugesicherte dauerhafte Ablage. Saveable-State ist kein zusätzlicher Verschlüsselungsschutz.

Die Oberfläche verwendet ausschließlich den lokalen Store, nicht den Netzwerk-Client oder Coordinator. Sie wurde nicht auf Geräten, mit Screenreader, unter Rotation oder bei Schreibfehlern geprüft. Keine Tests/Builds oder Veröffentlichung. Keine reale Entwurfsdatei durch Werkzeuge erzeugt.

## Sichtbare lokale Entwurfsvorbereitung auf iOS

Die iOS-Leistungsübersicht enthält jetzt im Quelltext „Projekt vorbereiten“. Das öffnet einen nativen Form-Sheet mit Leistung, Beschreibung, Umfang, Wunschtermin, Budget/Währung und Kontakt. DE/EN sind ergänzt. Es gibt ausdrücklich nur „Auf diesem Gerät speichern“, keinen Senden-Button, keinen Coordinator-/Firebase-Transport und keine Terminbuchung. Unvollständige Angaben können als Entwurf gespeichert werden; Backend-/Versandvalidierung wird dadurch nicht umgangen, weil kein Versand angeboten wird.

Der Sheet lädt den Journalstand, hält Konto-Kontext und vorhandene Frozen-/Receipt-Sperren ein, zeigt lokale Fehler ohne Rohdaten und bestätigt nur erfolgreiche lokale Speicherung. Ungespeicherte Änderungen benötigen beim Schließen eine Bestätigung; interaktives Wegwischen ist dann gesperrt. Kontowechsel schließt den Sheet. Andere Konto-Journale werden nicht angezeigt oder überschrieben. Android-Formular steht noch aus. Keine Tests, Builds, tatsächlichen Gerätedaten oder Cloudänderungen in dieser Etappe.

Der Eingangssatz bezieht sich auf den zuvor gesperrten Versand-Einstieg: Ein lokaler Vorbereitungs-Einstieg ist nun auf iOS verdrahtet, der tatsächliche Anfrageversand bleibt deaktiviert. Vor Freigabe ist zusätzlich zu den technischen Prüfungen zu entscheiden, wie mit nicht versendeten Kontakt-/Projektentwürfen bei Logout/Kontolöschung verfahren wird.

`submitAppRequest` akzeptiert zusätzlich `kind: project_inquiry`. Support und Produktionsrechner behalten ihre bisherigen Verträge. Neue Validierung/Benachrichtigungsformatierung liegt im Modul `functions/src/requests/project-request.js`.

Eingabe:

- `clientRequestId`: UUID v4, vom Client für dieselbe Einreichung dauerhaft beizubehalten. Nicht bei jedem Retry neu erzeugen.
- `contact`: Name (maximal 120 UTF-16-Einheiten), gültige E-Mail (maximal 254) und `acceptsContact: true` erforderlich. Falsche Typen sowie CR/LF/NUL in diesen Kontaktfeldern werden abgelehnt. Andere Kontaktangaben werden für diesen Anfragetyp nicht übernommen. Das ist eine technische Kontaktfreigabe, kein Nachweis rechtlicher Vollständigkeit.
- `project.service`: `video`, `recording`, `mixing`, `mastering`, `app_development`, `ai_project` oder `undecided`.
- `project.description`: erforderlich, maximal 2.500 UTF-16-Einheiten; `scope` optional maximal 500, `preferredTiming` und `budgetNote` optional jeweils 160. Diese Projekttexte werden getrimmt, falsche Typen/Überlänge/NUL abgelehnt, nicht still gekürzt.
- `source`: bestehender normalisierter Herkunftsbezeichner. Termin und Budget sind Freitext-Wünsche, keine bestätigte Buchung/Preiskalkulation. Kein Datei-Upload oder Modellaufruf.

Neue Anfragen sind standardmäßig gesperrt: nur `PROJECT_INQUIRIES_ENABLED=true` erlaubt die neue Branch. Die Umgebungsvorlage führt ausdrücklich `false`. Vor Aktivierung sind Missbrauchsschutz, Datenschutztexte, Clientimplementierung und Recovery zu vervollständigen und zu prüfen. Zusätzlich ist ein gültiger App-Check-App-Kontext für diesen Typ erforderlich, unabhängig vom bestehenden globalen Monitor-Modus. Anmeldung ist für diesen vorbereiteten Vertrag nicht erforderlich. App Check allein ist kein vollständiger Spamschutz.

## Vorbereitete Ratenbegrenzung

### Vorbereiteter Coordinator auf beiden Plattformen

Ein explizit konstruierter `ProjectInquiryCoordinator` verbindet Journal und Client. Versand ist lokal standardmäßig deaktiviert und braucht einen ausdrücklich injizierten Freigabe-Callback; der Backend-Schalter bleibt unabhängig davon bestehen. Kein AppContainer-/Home-Einstieg instanziiert ihn derzeit.

Ablauf: aktuellen Konto-Kontext erfassen → vorhandenen Beleg ohne Transport zurückgeben oder Journal prüfen/einfrieren → Konto/Freigabe erneut prüfen → einmaliger Transport → Konto erneut prüfen → Beleg speichern. Netzfehler und Cancellation entsperren/erneuern den Snapshot nicht. Gleichzeitige Versandaufrufe an derselben Coordinatorinstanz werden abgelehnt statt als Warteschlange zu späteren Retries zu führen. Mehrere Coordinatorinstanzen bleiben durch diese lokale Sperre nicht global serialisiert; die Backend-Idempotenz bleibt erforderlich.

Die Rückgabe unterscheidet bestätigten Serverbeleg und erfolgreiche lokale Belegspeicherung. Scheitert nur das lokale Schreiben, bleibt der bestätigte Eingang erhalten und `receiptStoredLocally` ist false; keine falsche Meldung „nicht gesendet“. Android führt Journalarbeit auf Dispatchers.IO aus und propagiert Cancellation weiter. Beim Kontowechsel werden keine Belegdaten an den neuen Kontext zurückgegeben. Eine Accountänderung inmitten des Transports kann den bereits begonnenen Serveraufruf nicht rückgängig machen; Auth-Snapshot/Sessionwechsel und Logoutbereinigung bleiben Integrationsprüfpunkte.

Der Coordinator ist ein vorbereiteter Dienst, noch kein sichtbarer Formularablauf. Dauerhaft abgelehnte Anfragen, bewusste Freigabe eines gesperrten Snapshots, lokalisierte UI-Zustände und Benachrichtigungs-Recovery bleiben offen. Keine Tests, Builds, Instanziierung mit echten Nutzerdaten oder Cloud-Aufrufe durchgeführt.

### Vorbereitete Client-Verträge

iOS `ProjectInquiryService.swift` und Android `ProjectInquiryClient.kt` enthalten eigene serialisierbare Entwürfe, feste Leistungsarten und injizierbare Transporte. Ein neuer Entwurf bekommt eine UUID; erneutes Senden desselben Werts behält die Kennung. Payloads verwenden denselben Backend-Vertrag mit plattformspezifischer Herkunft. Erforderliche Felder, Kontaktfreigabe, Textlängen und Kennungsformat werden vor dem Transport geprüft. Das ersetzt keine Servervalidierung. Die lokalen Prüfungen sind noch nicht mit Grenzfalltests verifiziert.

Beide Adapter rufen den Transport pro Einreichung einmal auf, ohne den bisherigen App-Check-Retry-Wrapper. Cancellation wird vor/nach dem Transport geprüft; sie garantiert keinen Serverabbruch. Ein bestätigter Eingang benötigt `status: received` und eine passend formatierte `project_`-Dokumentkennung. Benachrichtigungsstatus wird separat weitergegeben; fehlender Status wird `unknown`, nicht Erfolg. Fehler nach einem möglichen Servereingang sind unbestätigte Ergebnisse, kein Nachweis gescheiterter Speicherung.

Die Adapter sind nicht in Home/AppContainer verdrahtet. Formular, Integration der Entwurfsspeicherung, Authwechsel-UI, Zustandsanzeige und Fehlerlokalisierung fehlen noch. Vor Nutzung muss eine angefangene Einreichung unverändert wiederaufgenommen werden können; Felder nach einem unklaren Versand nicht unter derselben Kennung ändern. Keine sichtbare Senden-Funktion aktiviert, keine Netzwerkanfrage ausgeführt, keine Tests oder Builds.

### Vorbereitetes lokales Einreichungsjournal

`ProjectInquiryDraftStore` auf beiden Plattformen speichert einen versionierten Einzelentwurf samt Kennung, Konto-Kontext (UID oder Gast), eingefrorenem Versand-Snapshot und optionalem Empfangsbeleg. `prepareSubmission` validiert und schreibt zuerst den eingefrorenen Stand; erst danach darf der spätere UI-Coordinator den Transport starten. Bei unklarem Ergebnis bleiben Felder und Kennung gesperrt. Ein bestätigter Beleg wird separat gespeichert. Ohne Beleg kann ein eingefrorener Stand nicht über die normale Löschen-/Neuanfrage-API ersetzt werden. Eine explizite spätere Klärung für dauerhaft abgelehnte Anfragen fehlt noch; deshalb nicht sichtbar aktivieren.

iOS nutzt atomare Dateiablage mit vollständigem Dateischutz unter Application Support und nimmt den Ordner aus Backups aus. Android verwendet AtomicFile im privaten noBackupFilesDir; das ist keine eigene anwendungsseitige Verschlüsselung. Maximal 64 KiB je Journal. Auf iOS werden Zugriffe über MainActor, auf Android über einen prozessweiten Lock serialisiert; Android-Dateiarbeit muss der spätere Coordinator abseits des UI-Threads ausführen. Keine Mehrprozessgarantie.

Andere Konto-Kontexte erhalten Fehler statt fremder Formulardaten; es gibt bewusst nur einen Slot, keinen stillen Gast-zu-Konto-Transfer. Defekte/zu große/unbekannt versionierte Journale werden nicht automatisch überschrieben. Gastdaten sind nicht zwischen mehreren Menschen am selben entsperrten Gerät unterscheidbar; Schutz bei Logout/Kontolöschung und explizite Konfliktauflösung sind noch zu integrieren. Kein automatischer Backgroundversand. Die neuen Stores wurden nicht instanziiert, keine realen Nutzerdaten geschrieben oder gelöscht.

Vor Nutzung prüfen: App-Neustart vor/nach Vorbereitung, Schreibfehler, beschädigte Datei, andere UID/Gastwechsel, Wiederholung unveränderter Snapshot, lokale Speicherung des Belegs nach Servererfolg, gesperrtes Gerät und Backupverhalten. Journal und Adapter müssen zusammen in einem Coordinator verdrahtet werden; ihre bloße Existenz schützt noch keinen aktiven UI-Ablauf. Auf Nutzerwunsch keine Tests oder Builds.

Neue Einreichungen reservieren innerhalb derselben Firestore-Transaktion wie das Anfragedokument ein Limit: fünf je normalisierter E-Mail und UTC-Kalendertag sowie zehn je angemeldeter UID und UTC-Stunde; bei Gästen tritt die vom Server-Request gelieferte IP an die Stelle der UID. Fehlt bei Gästen die Netzwerkkennung, wird abgelehnt. Bereits gespeicherte identische Einreichungen verbrauchen kein weiteres Kontingent; Konflikte ebenfalls nicht. Fehlerhafte Zähler werden nicht still auf null zurückgesetzt. Limits sind feste erste Betriebswerte, noch keine anhand realer Nutzung validierte Politik.

`projectInquiryLimits` enthält gehashte Bucket-IDs, Anzahl und `expiresAt`, keine rohe E-Mail/IP. Hashes sind Pseudonymisierung, keine garantierte Anonymität. Clientzugriff ist durch die vorhandene Default-Deny-Regel nicht erlaubt. `expiresAt` liegt sieben Tage nach Bucketende; tatsächliche Löschung benötigt eine später bestätigte TTL-Konfiguration oder Bereinigung. Sie wird durch dieses Feld allein nicht automatisch eingerichtet. Keine solche Cloudkonfiguration geändert.

Vor Freigabe: vertrauenswürdige IP-Ermittlung hinter dem tatsächlichen Proxy prüfen, geteilte Netze berücksichtigen, Umgehung durch mehrere Identitäten und Infrastrukturkosten bewerten. Die Begrenzung wirkt auf neue gespeicherte Einreichungen, nicht als vollständiger Schutz vor eingehender Request-Flut oder verteiltem Missbrauch.

Speicherung verwendet einen Hash aus normalisierter E-Mail und Anfragekennung als Dokument-ID. Eine Transaktion prüft den Fingerprint aus normalisiertem Kontakt, Projekt und Auth-UID. Gleiche Kennung und gleiche Daten liefern den vorhandenen Eingang ohne erneute Mail; andere Daten mit gleicher Kennung werden abgelehnt. Ein Wechsel der Anmeldung bei derselben Einreichung gilt daher als Konflikt. Diese Idempotenz gilt nicht für neue Kennungen und verhindert nicht vorsätzlich mehrfach angelegte Anfragen.

Antwort bleibt `requestId`, `status: received`, `notificationStatus`. Empfang ist Speicherung, keine Auftragsannahme. SMTP-Status ist keine Garantie menschlicher Bearbeitung oder tatsächlicher Zustellung ins Postfach. Benachrichtigung nutzt bestehenden Versand mit eigenem Projektthema und ohne verbindliche Preise. Wiederholte Einreichung startet bewusst keinen weiteren Versand. Ein Prozessabbruch zwischen Speicherung und Mail kann `pending` hinterlassen; eine kontrollierte Benachrichtigungs-Wiederaufnahme fehlt noch. Genau-einmal-Mailzustellung wird nicht behauptet.

Vor Aktivierung prüfen: ungültige Felder/Leistungsarten, unveränderte Altverträge, Feature-Sperre, fehlendes App Check, gleichzeitige identische Einreichungen, Konflikt gleicher Kennung, Timeout nach Speicherung, Authwechsel und Mailfehler. Zusätzlich: parallele letzte Kontingente, Grenzwerte fünf/zehn, Stunden-/Tageswechsel, ungültige gespeicherte Zähler, fehlende Gast-IP und Identitätswechsel. Danach Clients mit persistiertem Einreichungsentwurf/ID und korrekter Trennung von gespeichert/benachrichtigt anbinden. Keine automatische Freischaltung oder Retry-Schleife. Auch diese Erweiterung wurde auf Nutzerwunsch nicht getestet oder gebaut.
