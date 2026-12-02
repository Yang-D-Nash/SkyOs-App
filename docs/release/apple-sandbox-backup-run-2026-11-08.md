# Nash-Sicherung — verschlüsselt auf Yotta abgeschlossen

Stand 08.11.2026, Europe/Berlin. Nachfolger der
[verschlüsselten Ablagevorbereitung](apple-sandbox-backup-resolution-2026-11-07.md).

## Aktueller Fortsetzungsstand

**Abschluss am 08.11.2026, ca. 00:33 Europe/Berlin:** Die verschlüsselte Sicherung ist
abgeschlossen. Finder zeigt genau Nashs Sicherung, „Heute, 00:33“ und ein Schlosssymbol.
Der nur auf Nash begrenzte Metadateninspector bestätigt `SnapshotState: finished`,
`Manifest.IsEncrypted: true`, vorhandenen BackupKeyBag und passende Geräteidentität.
`Info.plist` nennt als letzte Sicherung `2026-11-07 23:33:29` UTC.
Belegung des Backupordners: 24.841.672 KiB, rund **23,7 GiB**.
Die Manifestdatenbank ist 62.902.288 Byte groß; ihr Header ist kein unverschlüsselter
SQLite-Header. Keine privaten Sicherungsinhalte oder Datenbanken entschlüsselt/gelesen.

Der finale Status meldet `IsFullBackup: false` (anfangs während der Übertragung `true`).
Das wird unverändert dokumentiert: Abschluss und Verschlüsselung sind belegt, eine
bitgenaue Gesamtkopie, konkrete App-/Keychainabdeckung oder erfolgreiche Wiederherstellung
**nicht**. Keine Wiederherstellung oder Appersetzung ausgeführt/freigegeben.
Eine zusätzliche Finder-Archivierung wurde versucht, aber nicht bestätigt. Kein manuelles
Umbenennen, kein Löschvorgang und kein erneuter Backupstart. Das ist kein gegen spätere
Backups unveränderlich archivierter Stand.

Der ursprüngliche leere Ordner bleibt erhalten. Der globale Symlink bleibt absichtlich auf
`/Volumes/Nash-Backups/MobileSync/Backup` gerichtet; künftige lokale iPhone-/iPadbackups
dieses Macs benötigen daher Yotta **und das entsperrte, eingehängte Backupabbild**.
Kein automatischer Rückfall auf den internen Macspeicher. Zur Rücknahme erst prüfen,
dass kein Backup läuft; nur den exakt passenden Symlink entfernen und den erhaltenen
Originalordner zurückbenennen. Niemals das Ziel oder die Sicherungsdateien löschen.

Zwei getrennte Kennwörter liegen im lokalen Mac-Schlüsselbund:

- Abbild: `Skydown Nash Backupablage 2026-11-07`.
- iPhonebackup: `Skydown Nash iPhone-Backup 2026-11-08`.

Kennwortwerte bleiben außerhalb von Chat/Git/Dateien/Clipboard/Prozessargumenten.
Eine unabhängige Wiederherstellung der Kennwörter ohne diesen Mac ist noch nicht belegt.
Nicht aus dem erfolgreichen Backup eine Installations- oder Kaufabnahme ableiten.

**Sicherer Abschluss:** Metadaten vor dem Aushängen erneut identisch bestätigt;
Finder ohne Fortschrittsanzeige, Backupverwaltung geschlossen. Eigenen temporären
Wachhalteprozess beendet. Ausschließlich das exakt zugeordnete Backupabbild ohne
Force sauber ausgehängt; Backupmount danach abwesend. Yotta und das Arbeitsabbild
bleiben eingehängt. Die Ausgabe des wiederverwendeten Aushängewerkzeugs
`backupStarted: false` bedeutet nur, dass dieser Aushängeaufruf keinen Backupstart
auslöst; sie beschreibt nicht die zuvor abgeschlossene Sicherung.

Geschützte Originalartefakte erneut SHA-256-identisch:

- 10060 IPA: `73c5fee84da7a8c4006f97a64f90d23bbf2e4f226a53d72b200ec1890636afb9`.
- 10060 AAB: `9b238f34e5ecfffde438d26b90fa1274afc93a8f4a70025c491e21fec8a0cca5`.

`git diff --check` ohne Befund. Keine funktionalen Tests, Installation, Appausführung,
Wiederherstellung, Käufe, Aktivierung, Deployment, Commit, Push oder GitHub Actions.
Bestehenden umfangreichen Worktree unverändert erhalten; nur diese Backupdokumentation
und die Ablaufnotiz ergänzt. Backupdaten/Schlüsselwerte wurden nicht in Git aufgenommen.

Die folgenden Absätze sind der **historische Ablauf**, nicht der aktuelle Laufstatus.

Der Owner hat den Festplattenvollzugriff selbst erteilt; der Ordnerzugriff funktioniert.
Nash über USB erneut bestätigt. Das vorbereitete Abbild wurde mit dem eigenen Schlüsselbund-
kennwort geöffnet; tatsächliche Metadaten: AES-CBC / **256 Bit**, APFS, ca. 256 GiB frei.
Originalordner frisch geprüft: leer und echter Ordner. Nicht gelöscht, sondern erhalten unter
`~/Library/Application Support/MobileSync/Backup.before-Yotta-2026-11-08`.
Der neue `MobileSync/Backup`-Symlink wurde auf das tatsächlich gemountete
`/Volumes/Nash-Backups/MobileSync/Backup` gesetzt und vor dem Start erneut auf Ziel/Dateisystem geprüft.

Eigenständiges Finder-iPhonebackupkennwort im lokalen Mac-Schlüsselbund neu gespeichert und
bytegleich rückgelesen: Label `Skydown Nash iPhone-Backup 2026-11-08`, Service
`com.skydown.nash-finder-backup.20261108`. Nicht mit dem Abbild- oder Sandboxkennwort verwechseln.
Keine Werte im Chat/Git/Clipboard/Datei oder in Prozessargumenten. Finder stellt Secure-Textfelder
über Accessibility nur maskiert dar; ein anfänglicher Klartextvergleich schlug korrekt fehl.
Unbestätigten Dialog geschlossen, denselben gespeicherten Wert in frischen leeren Feldern verwendet,
normale Validierung über fokussierte Editierereignisse ausgelöst, keine Passwortzurücksetzung und
kein Überschreiben eines alten Kennworts. Erst nach nativ aktivierter Bestätigung einmal bestätigt.

**Livebeobachtung:** Finder meldet „Backup von iPhone von Yang D. Nash …“, Verschlüsselung ist an.
Genau Nashs neuer Sicherungsordner entsteht auf dem Ziel; erhaltener alter Ordner weiterhin leer.
Sicherung damit tatsächlich gestartet, **noch nicht als abgeschlossen oder wiederherstellbar bestätigt**.
Mac wird vorübergehend durch einen eigenen `caffeinate`-Prozess wach gehalten (maximal vier Stunden).
Nach Abschluss beenden; erst dann gegebenenfalls Abbild sicher aushängen. Keine automatische
Installation, keine Wiederherstellung. Owner soll USB/Yotta verbunden und den Mac-Deckel offen lassen.

Lokale, nicht eingecheckte Werkzeuge/Artefakte:
`/Volumes/SkyOS-Workspace/IDE/NashEncryptedBackupRun.3asEYq/`.
Metadateninspector liest nur Nashs Info-/Status-/Manifest-Metadaten, keine Backupinhalte oder
privaten Datenbanken; keine vollständige Wiederherstellung daraus behaupten.

Die folgenden Absätze dokumentieren den **früheren Vorzustand vor wirksamer macOS-Freigabe**.

Der Owner hat jetzt ausdrücklich bestätigt: **Pfad auf die verschlüsselte Yotta-Ablage umstellen
und danach ein verschlüsseltes Backup von Nash starten.** Der bisherige Ordner muss erhalten
bleiben. Die Auswirkung auf künftige lokale iPhone-/iPadbackups dieses Macs und die erforderliche
verbundene/entsperrte Yotta-Ablage wurden vorher erklärt. Die frühere reine Vorbereitungsfreigabe
ist damit gezielt erweitert; keine Appinstallation, Wiederherstellung, Käufe, Runtimeaktivierung,
Deployment oder Gitpush daraus ableiten. Build 10060 bleibt geschützt.

Frisch geprüft:

- Exaktes Nash über den bekannten Geräte-ID-Hash aufgelöst: verfügbar, **USB**, iPhone 16 Pro,
  iOS 27.0.1. Keine andere Geräteidentität als Ersatz gewählt.
- Yotta und das vorbereitete `Nash-Backups.sparsebundle` vorhanden; Backupabbild noch nicht
  eingehängt. Unverschlüsseltes Arbeitsabbild `SkyOS-Workspace` für die vorhandenen lokalen
  Werkzeuge wieder eingebunden, ohne Installation oder Quelldateiänderung.
- `MobileSync` und `MobileSync/Backup` sind vorhandene echte Verzeichnisse, keine Symlinks.
  Die Auflistung wird weiterhin mit **EPERM** verweigert. Inhalte unbekannt, nicht als leer behauptet.
- Verantwortliche Hostanwendung über Prozessabstammung als **ChatGPT.app** identifiziert.
  Noch keine Datei-/Ordnerumbenennung, Verknüpfung, Backupverschlüsselung oder Sicherung gestartet.

Der Owner wurde vor einer breiten macOS-Berechtigung über **Festplattenvollzugriff für ChatGPT**
aufgeklärt. Er kann diese selbst unter Systemeinstellungen → Datenschutz & Sicherheit erteilen
oder den Weg mit manueller Finder-Einrichtung wählen. Keine solche Berechtigung durch den Agenten
gesetzt, kein Zugriffsschutz umgangen. Bei erforderlichem Appneustart danach hier „weiter“ senden.

Fortsetzen erst nach wirksamem Zugriff bzw. abgestimmter manueller Einrichtung: Originalbestand
und Sicherungsziel frisch prüfen, Abbild sicher entsperren, ausreichend Platz prüfen, bisherigen
Ordner eindeutig/recoverbar erhalten und Zielbindung validieren. Neues **Finder-iPhonebackupkennwort**
getrennt vom Abbild-/Sandboxkennwort sicher aufbewahren. Vor dem Einschalten der Verschlüsselung
alle Voraussetzungen erfüllen, da diese Handlung bereits den Backupstart auslösen kann. Während
der Sicherung USB/Yotta nicht trennen; Abschluss, verschlüsselten Snapshot und Wiederauffindbarkeit
prüfen. Kein bestehendes Kennwort zurücksetzen, keine App-/Gerätelöschung als Ausweichweg.

Damals beobachteter Status: **Backupdurchführung blockiert durch noch nicht geklärten macOS-Zugriff**, nicht
abgeschlossen. Bisheriger 10060-/Quellenstand nicht verändert; keine neue funktionale Testsuite,
Appausführung, Store-/Serveränderung, Installation, Wiederherstellung oder Veröffentlichung.
