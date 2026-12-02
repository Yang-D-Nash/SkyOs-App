# Nash-Geräteabnahme — vorbereitet, Datenerhalt noch nicht nachgewiesen

Stand 07.11.2026, Europe/Berlin. [Maschinenlesbarer Befund](apple-sandbox-device-preparation-2026-11-07.json).
Nachfolger des [signierten, weiterhin gesperrten Clients](apple-sandbox-client-signed-sealed-2026-11-07.md).
[Leere separate Freigabevorlage](apple-sandbox-device-acceptance.request.template.json).

**Späterer Nachfolger:** [Backupstand über regulären Finder geklärt, normale App verfügbar,
verschlüsselte Yotta-Ablage vorbereitet](apple-sandbox-backup-resolution-2026-11-07.md).
Die unten unbekannten UI-Backup-/Storebefunde sind historisch: Finder zeigte später 0 lokale
Backups und Verschlüsselung aus, 10058 ist veröffentlicht. Weiterhin kein iPhonebackup/Installation.

**Kurz für den Owner:** Auf Nash bleibt die normale App unverändert. Der Testclient hat dieselbe
Appkennung und wäre dort kein unabhängiges zweites Programm. Vor seinem späteren Einsatz müssen
eine geeignete Sicherung und ein glaubwürdiger Rückweg feststehen. Beides ist aktuell nicht bewiesen.
Es wurde weder ein Backup erstellt noch etwas installiert, gestartet, gelöscht oder wiederhergestellt.

## 1. Frischer, nur lesender Gerätebefund

| Gegenstand | Befund |
| --- | --- |
| Ziel | Exakt Nash, über Geräte-ID-Hash gepinnt; iPhone 16 Pro, verfügbar, iOS 27.0.1 (24A446) |
| Installierte App | `22kydwn`, Bundle `com.skydown.ios`, **Version 1.0.6 / Build 10058** |
| Herkunft | CLI meldet `builtByDeveloper: false`; genaue Store-/TestFlight-Herkunft nicht daraus erfunden |
| Datencontainer | `containerAccessible: false`; kein direkter Developer-Containerexport belegt |
| Vorbereiteter Client | Gleiche Bundle-ID, `0.0.1 (1)`, gültig development-signiert, Kaufgate geschlossen |
| Lokales Backupverzeichnis | Bekannter Finderpfad vorhanden; Verzeichnisauflistung durch macOS mit **EPERM** verweigert |
| Backupbestand | Existenz eines passenden Backups, Datum, Verschlüsselung, Vollständigkeit und Passwortwiederauffindbarkeit **unbekannt**, nicht als „kein Backup“ ausgegeben |
| Geschützter Build 10060 | IPA und AAB unverändert, aber nicht der aktuell auf Nash installierte Build und kein Datenbackup |

Die Appabfrage war auf `com.skydown.ios` beschränkt. Keine fremden Apps, Chats, Datenbanken,
Bestellungen, Fotos oder Schlüsselbunddaten des iPhones ausgelesen. Kein Containerkopierversuch,
kein Installieren einer Debugversion, um anschließend an Daten zu gelangen. Keine Umgehung des
macOS-Datenschutzes, keine Rechteänderung, kein `sudo` und keine Vollzugriffsanforderung ausgeführt.
Die Rückfrage brachte noch keinen verwertbaren Backupnachweis; daraus folgt weder eine verneinte
Sicherung noch die Freigabe, eine neue Vollsicherung zu starten.

## 2. Drei Dinge auseinanderhalten

1. **Quellen auf GitHub/Yotta:** sichern Entwicklung und Dokumentation, nicht die lokalen iPhone-Daten.
2. **IPA/AAB/Archive von 10060:** bewahren diese Programmversion, nicht Nashs Daten oder automatisch
   das dortige Programm 10058. AAB ist kein iPhone-Rückweg; eine App-Store-IPA ist nicht automatisch
   direkt auf dem Gerät wiederinstallierbar.
3. **iPhonebackup:** soll Gerätedaten sichern. Computerbackups enthalten nicht die App-Store-
   Programminhalte; Schlüsselbund-/andere sensible Daten benötigen verschlüsselte Backups.
   Cloud-synchronisierte und ausgeschlossene Daten haben eigene Grenzen.
   [Apple: Backupumfang und Verschlüsselung](https://support.apple.com/de-de/108771).

Ein Backup allein beweist deshalb weder die exakte Rückkehr zu Build 10058 noch den Erhalt jedes
lokalen Tokens/Entwurfs. Eine Wiederherstellung des gesamten iPhones wäre eine separate weitreichende
Aktion, nicht unser automatischer Rückweg nach einem App-Test. Gegenwärtiger lokaler WIP ist kein
Beweis für die Datenhaltung oder Migration der älteren installierten App.

## 3. Sicherung vorbereiten — verständlich und ohne Automatismen

Noch keine neue Sicherung, Kontoänderung oder Passwortanlage ausgeführt. Vor einer späteren
Entscheidung gemeinsam im Finder die folgenden Angaben prüfen:

1. Nash verbinden, im Finder unter „Orte“ das eigene iPhone auswählen, „Allgemein“ öffnen.
2. Unter „Backups verwalten“ nur nachsehen: passendes Gerät, Datum und Schlosssymbol.
   Nichts löschen und keine Wiederherstellung beginnen. Keine Passwörter in Chat oder Screenshots.
3. Bei geeigneter vorhandener Sicherung Vollständigkeit und Passwortwiederauffindbarkeit bestätigen.
   Archivierung kann später verhindern, dass Folgesicherungen den Stand ersetzen; das wurde hier
   nicht durchgeführt. [Apple: Sicherungen verwalten und archivieren](https://support.apple.com/en-au/108809).
4. Falls eine neue verschlüsselte Sicherung nötig ist: Umfang, Zielkapazität und sichere Passwortablage
   zuerst festlegen und den Sicherungsvorgang gesondert genehmigen. Backupverschlüsselung nicht
   versuchsweise zurücksetzen, kein neues iCloud-Abo oder Speicherupgrade buchen.
   [Apple: Verschlüsselte Sicherungen](https://support.apple.com/en-ca/108353).

Beobachteter freier Speicher: interner Mac ca. **42 GiB**, Workspace-Abbild ca. **92 GiB** bei
128-GiB-Gesamtgröße, physisches Yotta-Volume ca. **772 GiB**. Das sind Momentwerte, kein Nachweis,
dass eine unbekannt große iPhonesicherung hineinpasst. Insbesondere das Workspace-Abbild nicht
mit dem freien Platz des gesamten SSD-Volumes verwechseln. Keine globale MobileSync-Verlagerung,
Symlinkänderung, Abbildvergrößerung oder unverschlüsselte Sicherung privater Daten auf Yotta gestartet.
Ein künftiges vollständiges Backup benötigt eine separat bestätigte, unterstützte Speicherlösung;
keinen Umzug vorhandener Finderbackups unter einer allgemeinen Bereinigungsfreigabe ausführen.

## 4. Rückweg vor einer Installation belegen

Begrenzte lokale Bestandsprüfung: bekannte `IDE/Release-*`-Verzeichnisse enthalten 10059/10060;
im geprüften Xcode-Archivpfad keine passende 10058-Skydown-Archivmetadaten gefunden. Keine Suche
über die gesamte SSD oder Behauptung, dass nirgends ein altes Binary existiert. Aktuelle App-Store-/
TestFlight-Verfügbarkeit von 10058 wurde nicht online bestätigt. **Exakter alter App-Rückweg offen.**

Vor einem späteren Ersetzen erforderlich:

- geeignete, aktuelle, abgeschlossene, verschlüsselte Sicherung und wiederauffindbares Passwort;
- geprüfte App-/Keychainabdeckung und dokumentierte Grenzen, keine pauschale Verlustfreiheitszusage;
- verfügbare vertrauenswürdige normale Appversion und geklärter Daten-/Versionsrückweg;
- ausdrückliche Ownerentscheidung zu verbleibenden Risiken und eigenständige Installationsfreigabe.

Wenn dieser Nachweis nicht möglich ist: Nash nicht ersetzen. Ein anderes eigenes freies Testgerät
oder ein separater rein visueller Testansatz kann später gesondert entschieden werden. Niemandes
anderes iPhone auswählen. Eine zweite Bundle-ID ist nicht automatisch ein Ersatz für die echten
Skydown-Sandboxprodukte. Vorhandene App nicht löschen/offloaden, um einen Versions-/Signierfehler
zu beheben; keine Neuinstallation als Datensicherung ausgeben.

## 5. Spätere gesperrte Gerätephase — noch nicht genehmigt/ausgeführt

Alle Punkte bleiben offen; aus dieser Checkliste entsteht keine Ausführungsfreigabe:

| Schritt | Voraussetzung / erwarteter Nachweis |
| --- | --- |
| Vorher | Exaktes Nash, unveränderter Ausgangs-Appstand, Backup-/Rückwegbelege und neue Installationsentscheidung |
| Artefakt | Gleicher signierter Fingerprint; strenge Signatur/Profilprüfung, Run/Ablauf leer, Käufer NO, Kaufgate konstant false |
| Installation | Nur nach gesonderter Freigabe; keine automatische Deinstallation, Datenlöschung oder Einstellungsänderung bei Fehlern |
| Appstart | Ebenfalls gesondert freigegeben, zunächst nur gesperrte UI: Sperrhinweis sichtbar, Kauf-/Prüf-/Recoveryaktionen deaktiviert |
| Vorder-/Hintergrund | Nach Freigabe Zustandsanzeige und weiterhin geschlossene Aktionen prüfen; keine Sandboxanmeldung oder Produktabfrage |
| Beobachtung | App-eigene Provider-/Backendaktionen von möglichem OS-/iCloud-Systemverkehr unterscheiden; keine Null-Netzwerkgarantie aus einem UIcheck ableiten |
| Abschluss | Ergebnis dokumentieren; Entfernung, normale App-Rückkehr oder vollständige Wiederherstellung jeweils eigene Entscheidung |

Erst ein späterer anderer Auftrag kann Sandboxkäuferwahl, kurze Runfreigabe und einen echten
Kaufversuch erlauben. Der signierte gesperrte Client kann dies nicht. Keine Vertragszustimmung,
Developer-Mode-/Medienkontoänderung oder Passcodeeingabe durch dieses Vorbereitungswerkzeug.

## 6. Wiederholbarer rein lesender Vorabcheck

```sh
node scripts/prepare_apple_sandbox_device_acceptance.mjs
```

Der neue Inspector akzeptiert keine Aktionsflags. Er prüft den bestehenden signierten Client,
pinnt ausschließlich Nash, liest nur die Ziel-Appmetadaten und bestätigt die geschützten 10060-
Artefakte. Ausgabe ohne rohe Gerätekennungen/Containerpfade. Backupbelege bleiben ausdrücklich
unbekannt; keine lokale Backupdatenbank-/Passwortprüfung oder Containerkopie im Code. Der Check
hat keinen Installations-/Backup-/Start-/Wiederherstellungsmodus und meldet weiter `NO_GO`.
Erneuter Metadatencheck ist keine funktionale Geräteabnahme; frühere 86 Zustandstests nicht erneut gestartet.

## 7. Abschluss und unveränderter Stand

Vorbereitung fertig; **sicherer Datenerhalt und Geräteinstallation noch nicht freigegeben**.
Nur Diagnosewerkzeug, leere Freigabevorlage und Dokumentation ergänzt. Signierter Client,
Testclientquellen, Haupt-App, Backend und Rules unverändert; bestehendes WIP erhalten.
`main`, HEAD `78b2a29275e2a63de4ac06e35c7755ed6d644fd6`.

Keine Käufe, Installation, Appstarts, neuen Backups, Containerexports, Löschungen, Wiederherstellungen,
Konten-/Passwort-/Geräteeinstellungs-/Budgetänderungen, Aktivierung, Deployment, Commit, Gitpush
oder Actions. Geschützter Build 10060 bytegleich bestätigt, Nash bleibt nach erneutem Metadatenread
auf 1.0.6 / 10058. 37 volle Anbieterfälle weiter nicht ausgeführt. **NO-GO für Ersetzen von Nashs App**,
kein vermeintlich fertiger Datensicherungsnachweis aus der lokalen Vorbereitung.
