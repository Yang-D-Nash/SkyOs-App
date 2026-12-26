# SKYDOWN Filmproduktion · Nachtrag zu den Handbüchern

> Historischer Nachtrag vom 02.12.2026. Für den aktuellen Angebots-, Produktions- und
> Plattformvertrag siehe [SKYDOWN-Angebotsbetrieb](../skydown-angebotsbetrieb.md).

Stand: lokal vorbereiteter Quellcode. Keine Store-Veröffentlichung oder
Serverfreigabe. Das abgenommene Portfolio-PDF bleibt unverändert.

## Für Nutzer

Im Videobereich **Filmproduktion entdecken** öffnen. **Dreh vor Ort** wählen,
wenn SKYDOWN filmen soll, oder **Schnitt & Grading auf Distanz**, wenn das Material
schon vorhanden ist. Die Paketkarten zeigen Preisorientierung, fertige Fassungen,
Umfang, Korrekturen und Einschränkungen. Hochzeit steht unter Events & Foto.

Paket auswählen und Projekt, gewünschte Fassungen und Termin angeben. Vor Ort
kommen Ort und Beteiligte hinzu, auf Distanz Rohminuten und Kamerazahl. Es gibt
keinen Datei-Upload. Zum Senden ist ein Konto mit bestätigter E-Mail nötig; diese
ist die Rückantwortadresse. Angaben prüfen und **Unverbindlich anfragen** wählen.
Erst die angezeigte Referenz bestätigt, dass die Anfrage gespeichert wurde.
Das ist keine Buchung oder Zahlung.

## Für den Owner

Die Benachrichtigung enthält Paket, Orientierungspreis aus dem serverseitigen
Schnappschuss und die Projektangaben. Umfang, Termin und Endpreis separat
bestätigen. Der Preisstand in einer Anfrage ändert sich durch spätere
Katalogrevisionen nicht. Unklare Benachrichtigungszustände anhand der
Anfragereferenz prüfen, nicht als Zustellbestätigung ausgeben.

## Für Entwickler und Freigabe

- Die freigegebene Redaktion liegt in
  `docs/design/skydown-pakete-2026-12.json`. iOS, Android und Functions haben
  je eine verpackte Kopie. Bei Änderungen Daten und Katalogversion gemeinsam
  aktualisieren und die Kopien strukturell vergleichen.
- `submitAppRequest` akzeptiert zusätzlich `production_package_inquiry`.
  Der Client sendet Paket-ID, Katalogversion, Anfragekennung und die fünf
  Pfadfelder. Preis, Währung und Konditionen kommen aus der Serverkopie.
  Keine Migration; `production_consultation` bleibt für alte Clients bestehen.
- Der neue Pfad nutzt dieselbe Schutzschiene wie allgemeine Projektanfragen:
  Schalter `PROJECT_INQUIRIES_ENABLED`, App-Verifizierung, Kontingent,
  atomare Speicherung und Benachrichtigungs-Outbox. Keine Aktivierung erfolgt.
- Lokal geprüft: iOS-Simulatorbuild, Android-Debug-Kotlin und Katalogressourcen.
  Fünf gezielte Firestore-Emulatorfälle und sechs App-Check-Policyfälle prüfen
  Callable, Wiederholungen, Eingabeablehnung, Preisstand, Sperrschalter und
  Scheduler. Auth-Claims und App-Check-App-ID sind Testwerte; geprüft wird
  die produktive App-Check-Policy, nicht die Geräteattestierung. Der simulierte
  Scheduler adressiert standardmäßig skydownent@gmail.com; Produktionswerte
  können über APP_REQUEST_NOTIFICATION_TO bzw. den Support-Fallback abweichen.
  SMTP ist ein Mock, keine Aussage über echte Mailzustellung.
- Offene Abnahme: native Darstellung und Barrierefreiheit auf beiden Geräten,
  integrierter App-/Callable-Lauf und Anbieterabnahme für Mail. Die Schriftproben sind nicht als
  native Bodoni/Barlow/Inter-Familien eingebettet; der lokale Stand nutzt
  Systemserif und vorhandenes Logo. PDF-Handbücher erst beim freigegebenen
  Dokumentationsstand neu exportieren.
