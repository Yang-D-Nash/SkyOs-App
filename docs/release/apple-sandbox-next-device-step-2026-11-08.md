# Nash — nächster Apple-Sandbox-Schritt vorbereitet

Stand 08.11.2026, Europe/Berlin. **Vorbereitung abgeschlossen, keine Geräteausführung freigegeben.**
[Strukturierter Prüfstand](apple-sandbox-next-device-step-2026-11-08.json).
Dieser Stand folgt der [abgeschlossenen verschlüsselten Sicherung](apple-sandbox-backup-run-2026-11-08.md)
und ersetzt nicht deren dokumentierte Grenzen.

## Kurz für den Owner

Als Nächstes kommt **nur die Sichtprüfung des gesperrten Testclients**, noch kein Kauf.
Erst nach gesonderter Zustimmung zu Installation und Start würde dieser auf Nash laufen.
Er hat dieselbe Appkennung wie die normale App und ist deshalb keine unabhängige zweite App.
Keine Deinstallation, kein Zurücksetzen oder Wiederherstellen des iPhones als Ausweichweg.
Die verbleibenden Datenrisiken müssen vor einer Ersetzung bewusst akzeptiert werden;
eine komplette iPhone-Wiederherstellung ist weder Voraussetzung noch automatisch vorgesehen.

## Frische Nachweise

| Bereich | Tatsächlich festgestellt |
| --- | --- |
| Nash | Nur das über den bekannten Gerätehash gepinnte iPhone 16 Pro, iOS 27.0.1, lesend geprüft |
| Normale App | Weiterhin `com.skydown.ios`, 1.0.6 (10058); nicht als Developerbuild gemeldet, Container nicht zugänglich |
| Signierter Testclient | Fingerprint unverändert, Signatur streng gültig, Version 0.0.1 (1), Kaufgate im Binary weiterhin konstant geschlossen |
| Clientquellen | 19-Dateien-Fingerprint unverändert, elf Swiftmodule, keine Pakete, keine private Freigabedatei |
| Sicherung | Fertiger verschlüsselter Nash-Snapshot aus dem vorigen Lauf, rund 23,7 GiB; Abbild vorhanden und sauber ausgehängt. In diesem Schritt nicht erneut geöffnet oder inhaltlich gelesen |
| Kennwortablage | Nur Metadatensuche bestätigt vorhandene Einträge für Abbild, Finderbackup und eigenen Sandboxkäufer; keine Passwortpayloads angefordert |
| Käuferzuordnung | Vorbereitete eigene Zuordnungsdatei außerhalb Git vorhanden, Modus 0600; kein erneutes Anlegen/Anmelden/Lesen des Passworts |
| Normaler Rückweg | Öffentliche Apple-Lookup-API für Deutschland liefert passend zur App 1.0.6, 0 EUR, Mindest-iOS 18.5. Der Lookup nennt keine Buildnummer und beweist weder Installierbarkeit auf Nash noch Datenerhalt |
| Geschützter Build | Original-10060-IPA/AAB im Gerätevorabcheck erneut SHA-256-identisch |

Gerätevorabcheck: `2026-11-07T23:41:27.116Z` = **08.11.2026, 00:41:27 Berlin**.
Kennwortmetadaten-/Abbildcheck und Apple-Lookup unmittelbar danach, ca. 00:41:52–53 Berlin.
Keine frische Connect-/Vertrags-/Produkt-/Developer-Mode-Abnahme behauptet.

Wiederholbare, ausschließlich lesende Prüfungen:

```sh
node scripts/prepare_apple_sandbox_device_acceptance.mjs
node scripts/check_apple_sandbox_client.mjs
```

Der Geräteinspector liest selbst **keine** Backups. Seine `backupEvidence: null`-Felder
bedeuten „von diesem Werkzeug nicht untersucht“, nicht „Sicherung fehlt“.
Den separaten Backupbericht verwenden; keinen Gesamt-GO aus dem Inspector ableiten.

## Geplanter nächster Ablauf — noch nicht ausführen

| Schritt | Erwarteter Befund / Abbruchregel |
| --- | --- |
| 1. Entscheidung | Owner akzeptiert die mögliche Ersetzung der normalen App und die verbleibenden lokalen Datenrisiken; erlaubt gezielt Installation **und** Start ausschließlich des gesperrten Artefakts. Keine Kauf-/Account-/Geräteeinstellungsfreigabe darin enthalten |
| 2. Frischer Vorabcheck | Exaktes Nash und aktuelle normale Appbaseline erneut prüfen. Bei anderer Version/Binary/Signatur oder unerwarteter Geräteidentität stoppen, nicht auf ein anderes Gerät wechseln |
| 3. Installieren | Nur das unveränderte gepinnte gesperrte Bundle. Bei Signatur-, Versions- oder Gerätesperre anhalten; keine Deinstallation, kein Offloading, kein Downgrade-Trick, kein automatischer Developer-Mode-Wechsel |
| 4. Gesperrt starten | Titel „Sandbox-Belegtest“, Hinweis „Kauf im Build gesperrt“, keine Preis-/Produktdaten erwartet. Käufer-Toggle sowie Prüf-, Kauf- und Wiederaufnahmebuttons deaktiviert |
| 5. Sichtzustände | Nach gesondert erlaubtem Start Vorder-/Hintergrund und erneutes Öffnen prüfen. Kein StoreKit-Prüfbutton, keine Sandboxanmeldung, keine Provider-/Firebaseanfrage auslösen |
| 6. Ergebnis sichern | Nur redigierte UI-/Statusbefunde ohne E-Mail, Passwort, JWS oder rohe Gerätekennung. Kein Beleg-/Cloud-/Kontenwrite als Teil dieser Sichtprüfung |
| 7. Rückweg entscheiden | Normale App-Rückkehr separat bestätigen. Öffentliche Storeverfügbarkeit ist kein geprüfter Restore; bei Installationskonflikt nicht die App löschen. Keine automatische Ganzgerätewiederherstellung |

Diese Sichtprüfung prüft UI/Sperren auf dem Gerät. Sie erzeugt **keinen Apple-Transaktionsanker**
und schließt weder die echte Kaufabnahme noch die 37 vollständigen Anbieterfälle.
Allgemeinen Betriebssystem-/iCloudverkehr nicht als App-eigenen StoreKitverkehr ausgeben;
keine Null-Netzwerkgarantie aus einer UIbeobachtung ableiten.

## Erst danach: gesonderter Sandbox-Kauf

Der unveränderte gesperrte Client kann keinen Kauf tätigen. Ein späterer Kaufauftrag benötigt
eine separat geprüfte, kurz befristete lokale Runfreigabe und einen gesonderten Prüfbuild.
Jetzt keine Run-ID, Ablaufzeit, Käuferfreigabe oder Compiler-Kaufbedingung setzen.

Für diesen späteren Auftrag gelten weiterhin:

- Eigener Sandboxkäufer in der **Sandbox-Anmeldung**, nicht als persönlicher iCloud-Account.
  Developer Mode ist eine zusätzliche Geräteanforderung; hier weder geändert noch bestätigt.
  [Apple: Sandboxkonto und Geräteanmeldung](https://developer.apple.com/help/app-store-connect/test-in-app-purchases/create-a-sandbox-apple-account/).
- Vor dem Kauf verifizierte echte Sandbox-Apptransaktion, deutsche Storefront und genau das
  Creator-Monatsprodukt prüfen; bei fehlendem Nachweis nicht durch Production oder lokale
  StoreKit-Simulation ersetzen. Käufer-E-Mail ist keine aus StoreKit auslesbare Identitätsgarantie.
- Höchstens ein ausdrücklich freigegebener Versuch, dauerhafte Reservierung davor,
  geschützter Belegreadback vor Transaktionsabschluss. Pending/Abbruch/Timeout: nicht erneut kaufen.
- Kein produktives Firebasekonto, keine KI-/Abo-/Budgetfreischaltung, kein Cloudsecret-/IAMwrite.
  Ein späterer echter Apple-Status-Lesecheck benötigt zusätzlich den eigenen verifizierten Anker
  und seine separate Freigabe; Sandboxkauf ist noch keine vollständige Serverabnahme.

## Offene Grenzen und Abschluss

Backup abgeschlossen, aber keine Wiederherstellung erprobt, keine konkrete App-/Keychainabdeckung
bewiesen, zusätzliche Archivierung unbestätigt. Kennwortobjekte auf dem Mac vorhanden;
eine unabhängige Wiederbeschaffung ohne diesen Mac ist nicht geprüft. Das Backupabbild bleibt zu.
Computerbackups enthalten nicht die App-Store-Programminhalte; deshalb ist ein Backup kein
Beweis für eine exakte alte Programmrückkehr.
[Apple: Backupumfang](https://support.apple.com/en-gb/108771).

Keine neuen funktionalen Tests, Appstarts, Installation, Käufe, Backups, Wiederherstellungen,
Developer-Mode-/Account-/Portal-/Preis-/Budgetänderungen, Deployment, Commit, Push oder Actions.
Vorhandenes WIP erhalten. `main`, HEAD `78b2a29275e2a63de4ac06e35c7755ed6d644fd6`.
**Vorbereitung fertig; Installieren/Starten/Kaufen weiterhin nicht freigegeben.**
