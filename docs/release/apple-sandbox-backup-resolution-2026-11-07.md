# Nash: Backupstand geklärt, verschlüsselte Yotta-Ablage vorbereitet

Stand 07.11.2026, Europe/Berlin. [Maschinenlesbarer Nachweis](apple-sandbox-backup-resolution-2026-11-07.json).
Nachfolger der [Gerätevorbereitung](apple-sandbox-device-preparation-2026-11-07.md).

**Ergebnis:** Die normale App 1.0.6 / 10058 ist weiterhin veröffentlicht und verfügbar. Auf diesem
Mac zeigt Finder keine lokalen Gerätebackups; Backupverschlüsselung ist ausgeschaltet. Nach
gesonderter Freigabe wurde deshalb ausschließlich eine verschlüsselte Yotta-Ablage vorbereitet,
geprüft und wieder geschlossen. **Noch kein iPhonebackup und keine Test-/Installationsfreigabe.**
Der Owner hat Nash anschließend abgezogen; danach keine weiteren Geräteabfragen durchgeführt.

## 1. Nur lesend geklärter Rückweg zur normalen App

- Apples öffentlicher Lookup lieferte in Deutschland und USA HTTP 200, exakt `6761268946` /
  `com.skydown.ios`, **Version 1.0.6**, Versionsdatum 25.10.2026. Deutschland: Preis 0,00 EUR,
  Mindest-iOS 18.5. [Deutsche App-Store-Seite](https://apps.apple.com/de/app/skydown-x-22/id6761268946),
  [Apple-Lookup DE](https://itunes.apple.com/lookup?id=6761268946&country=de).
- Angemeldetes App Store Connect: 1.0.6 **Ready for Distribution** geöffnet. Deren Buildbereich
  zeigt **10058 / 1.0.6**. Dadurch ist die öffentliche Versionsnummer tatsächlich einem Build
  zugeordnet, nicht nur aus dem Datum oder einer alten lokalen Datei erraten.
- 1.0.8 blieb **Pending Developer Release**. Keine Release-, Review-, Speichern- oder Uploadaktion.
  Original-10060-Artefakte und signierter gesperrter Testclient unverändert.

Damit ist ein regulärer App-Bezug vorhanden, aber kein verlustfreier Datenrückweg bewiesen:
kein Download auf Nash, keine Prüfung des persönlichen App-Store-Accounts, keine Wiederinstallation
oder Datenwiederherstellung. Die Verfügbarkeit vor späterem Handeln erneut prüfen. Computerbackups
enthalten keine App-Store-Programminhalte; Programmrückkehr und Datensicherung sind getrennte Gates.
[Apple: Backupumfang](https://support.apple.com/de-de/108771).

## 2. Tatsächliche Finderprüfung nach Verbindung durch den Owner

Nash war zunächst nur über Xcode/WLAN erreichbar. Nach Aufforderung verband/entsperrte der Owner
das iPhone; danach erschien der exakte Nash-Eintrag im Finder. Nur dessen Geräteansicht und
„Backups verwalten“ geöffnet. Keine Trust-/Passcodeeingabe durch den Agenten.

Beobachtete Finder-Metadaten:

| Gegenstand | Sichtbarer Befund |
| --- | --- |
| Gerät | iPhone 16 Pro, 115,83 GB Kapazitätsanzeige / 15,11 GB verfügbar |
| Belegte Kapazität | Differenz ca. 100,72 GB, nicht automatisch gleich Backupgröße |
| Sicherungszielwahl | „Backup aller Daten … auf diesem Mac“ ausgewählt |
| „Lokales Backup verschlüsseln“ | **Nicht ausgewählt**, Wert 0 |
| „Geräte-Backups“ im Finder | Tabelle mit **0 Zeilen** |

Das ersetzt den früheren unbekannten Finder-UI-Bestand: auf diesem Mac wird keine lokale
Gerätesicherung angezeigt. Keine Behauptung über iCloud, andere Macs/Datenträger oder versteckte
unvollständige Dateien. Der direkte MobileSync-Dateizugriff blieb unbenutzt; keine Datenschutz-
rechte geändert, keine Backupinhalte entschlüsselt oder ausgelesen. Sichtbare Metadaten stammen
aus der regulären Finderansicht, nicht aus einem Umgehen des früheren EPERM-Dateizugriffs.

Auf dem Mac nur ca. 42 GiB frei; tatsächlicher Backupumfang weiterhin unbekannt. Deshalb keine
Vollsicherung auf Verdacht gestartet. Apples Einschalten der Finder-Verschlüsselung kann direkt
eine Sicherung auslösen; diese Checkbox wurde bewusst nicht betätigt.
[Apple: Verschlüsselte Backups](https://support.apple.com/en-ie/108353).

## 3. Gesonderte Freigabe: ausschließlich Yotta-Ablage vorbereiten

Der Owner bestätigte: **„Ja, Yotta-Ablage nur vorbereiten“**, zunächst keine Änderung des
Mac-Backup-Speicherpfads und keine Sicherung. Darüber wurde aufgeklärt, dass eine spätere
globale Finder-Pfadumstellung auch andere iPhone-/iPadbackups dieses Macs betreffen würde.
Eine solche Umstellung ist kein hier ausgeführter oder freigegebener Teil.

Neu erstellt, ohne vorhandene Dateien zu überschreiben:

```text
/Volumes/Yotta/Skydown-DeviceBackups/Nash-Backups.sparsebundle
```

Eigenschaften und tatsächliche Prüfung:

- Neues Sparsebundle mit **256 GiB logischer Maximalgröße**, APFS im Abbild; wächst mit Nutzung.
  Momentan auf dem Datenträger ca. **157 MiB** belegt, nicht 256 GiB. Yotta hatte vor Anlage ca.
  772 GiB frei. Kein Beweis für beliebig viele spätere Geräte-/Vollsicherungen oder weitere Stände.
- Anlage mit aktuellem `diskutil image create blank --encrypt` / UDSB. Laut lokaler Apple-
  Werkzeughilfe bedeutet `--encrypt` AES-256. Headerprüfung: tatsächlich verschlüsselt; geöffnetes
  Infoformat meldete AES-CBC. Der separate Metadatenwert „Key Size“ wurde nicht zusätzlich erfasst,
  daher kein davon unabhängiger Bitlängennachweis behauptet.
- Eigenes zufälliges Abbildkennwort ausschließlich im Speicher erzeugt, lokal im Mac-Schlüsselbund
  neu gespeichert und bytegleich zurückgelesen. Label **Skydown Nash Backupablage 2026-11-07**,
  Service `com.skydown.nash-backup-image.20261107`. Keine Synchronisierung angefragt; angefragte
  Accessibility ist kein eigenständiger Nachweis der macOS-Backend-Schutzsemantik.
- Der Owner bestätigte einmalig den macOS-Schlüsselbundzugriff zur Prüfung. Kein Passwort im Chat,
  Repository, Clipboard, Skript, Shellargument oder einer Klartextdatei. Nur private Prozesspipes.
  Keine Passwortänderung, keine bestehenden Einträge oder dauerhaften Zugriffsregeln geändert.
- Abbild erfolgreich mit dem gespeicherten Kennwort geöffnet; APFS und Schreibbarkeit bestätigt.
  Darin `MobileSync/Backup` angelegt, **leer**, POSIX-Rechte 0700. Nicht mit dem Mac-Systempfad
  verbunden. Marker `PREPARED-ONLY.txt` mit ausdrücklichem Hinweis „kein iPhonebackup“ geschrieben
  und gelesen. Keine persönlichen Daten darin abgelegt.
- Danach ausschließlich dieses neue Abbild über seine exakt aufgelöste DiskImages-Zuordnung
  sauber ausgehängt, ohne Force. Andere Abbilder/Volumes unverändert; `/Volumes/Nash-Backups`
  danach nicht mehr eingehängt, Header weiterhin verschlüsselt. Kein erneuter Öffnungstest nach
  dem Aushängen; kein Prüfsummenversprechen eines noch gar nicht vorhandenen Backups.

Yotta ist ExFAT. Die Vertraulichkeit beruht hier auf dem verschlüsselten Abbild und dessen
kontrolliertem Mounten, nicht auf angeblich durchgesetzten POSIX-Rechten des äußeren ExFAT-Ordners.
Das APFS im Abbild ist nicht als FileVaultverschlüsselung des gesamten Yotta-Datenträgers ausgegeben.

**Kennwörter trennen:** Dieses Kennwort öffnet nur die Ablage. Es ist weder Apple-Sandboxkennwort
noch das künftig benötigte Kennwort einer verschlüsselten Finder-iPhonesicherung. Eine unabhängige
Wiederauffindbarkeit außerhalb dieses Mac-Schlüsselbunds wurde noch nicht bestätigt. Ohne Kennwort
keine sichere Wiederherstellungszusage.

## 4. Was für ein tatsächliches iPhonebackup noch fehlt

1. Ownerentscheidung zu einer unterstützten Sicherungsmethode/Zielanbindung. Finder bietet im
   Gerätefenster keine freie Zielauswahl; eine globale Pfadumstellung wurde **nicht** vorgenommen.
   Vor einer späteren Änderung exakten Bestand, weitere Geräte, Mountpflicht und Rücknahme klären.
2. Separate Zustimmung zur Backupverschlüsselung/Passwortablage und zum Start der Vollsicherung;
   Kapazität und Kennwortwiederauffindbarkeit vorher bestätigen. Keine neuen Abos oder Softwarekäufe.
3. Nash erneut verbinden/entsperren, dann tatsächlichen abgeschlossenen verschlüsselten Snapshot,
   Datum, Gerätezuordnung, Abdeckung und Schutz vor Überschreiben bestätigen. Keine iPhonebackups
   löschen, kein „Alle Einstellungen zurücksetzen“ und keine Passwortzurücksetzung als Abkürzung.
4. Erst danach neue Installationsentscheidung für den weiterhin gesperrten Testclient. App-Verfügbarkeit
   ist geklärt, Daten-/Keychainrückweg nicht. Vollständige iPhonewiederherstellung bleibt separat.

Bis dahin: **NO-GO für Ersetzen der App auf Nash.** Das iPhone darf abgezogen bleiben. Es läuft
keine Sicherung und keine Übertragung mit ihm. Keine automatische Fortsetzung bei Wiederanschluss.

## 5. Dokumentation, Kosten- und Produktivgrenzen

Lokale Helferquellen/Binaries liegen ausschließlich unter
`/Volumes/SkyOS-Workspace/IDE/NashBackupStoragePreparation.UylmPs/`, ohne Passwortwerte.
Zwei native Swift-6-Werkzeuge kompiliert, keine Softwareinstallation oder funktionale App-/Kaufsuite.
Ein zusätzlicher Abbild-Metadatenabruf ohne Kennwort konnte die Bitlänge nicht liefern; daraus
keinen Erfolg abgeleitet. Keine weiteren Geräteabfragen nach dem Abziehen.

Neue externe Änderung nur vorbereitete verschlüsselte Ablage plus neues lokales Abbildkennwort.
Keine Pfadverknüpfung, Finder-Verschlüsselungseinstellung, iPhone-Sicherung, Appinstallation,
Appstart, Löschung, Wiederherstellung, Kauf, App-/Cloudaktivierung, Deployment, Commit, Push,
Actions, kostenpflichtige Software oder Abonnements. Keine Apple-/Firebase-/Budget-/Storeänderung.
Original-10060 und signierter Testclient erneut statisch/hashbasiert geprüft. Bestehendes WIP erhalten;
`main`, HEAD `78b2a29275e2a63de4ac06e35c7755ed6d644fd6`. Gesamtstand weiterhin NO-GO.
