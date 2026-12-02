# Updatekandidat 1.0.8 (10060) — Vorbereitung 05.11.2026

## Umfang und Status

Basis: GitHub/main `78b2a292`, gesichert mit `[skip ci]`. Versions-/Releasedateien dieses
Passes sind anschließend lokales WIP, nicht automatisch committed oder gepusht.
VERSION, Android versionName/versionCode und sämtliche Xcodekonfigurationen wurden
auf 1.0.8/10060 angeglichen. Bundle-/Paketidentität unverändert.

Erster Vorbereitungspass: keine Installation, kein Upload, keine Revieweinreichung,
kein Zurückziehen einer bestehenden Review, keine Veröffentlichung oder Backendänderung.
Keine GitHub Actions gestartet. Store-Konsolenstatus und Verfügbarkeit von Version/Build
sind in diesem Pass nicht live geprüft. 1.0.7/10059 ist der dokumentierte vorige Appleupload.

## Kandidat: Nutzersicht

Die App enthält überarbeitete Oberflächen, Mediennavigation, Chat-/KIoberflächen,
optionale interaktive Hilfen und verbesserte Warenkorb-/Bestellwiederaufnahme.
Einzelne Funktionen sind server-/konten-/konfigurationsabhängig. Lokaler Clientcode ist
kein Beleg für aktive Cloudfunktionen. Kein neues Abo-/Preis-/Shopöffnungsversprechen.

### Entwurf für „Was ist neu?“ — Deutsch

Mehr Übersicht und eine stimmigere Skydown-Welt: Wir haben die Navigation zwischen Musik,
Künstlern und Videos, die Chat- und KI-Ansichten sowie zahlreiche Bedienelemente überarbeitet.
Interaktive Hilfen erleichtern den Einstieg. Warenkorb und Bestellabläufe wurden verbessert,
damit Auswahl und gesicherte Anfragen bei Unterbrechungen besser erhalten bleiben.
Zusätzlich enthält dieses Update Stabilitäts- und Darstellungsverbesserungen.

### Draft release notes — English

A clearer, more cohesive Skydown experience. This update refines navigation between music,
artists and videos, improves chat and AI screens, and adds interactive guidance.
Cart and order recovery improvements help preserve selections and saved requests when
an operation is interrupted. Includes additional stability and interface refinements.

Vor Übernahme in einen Store bestätigen, dass Texte dem tatsächlich gewählten Releaseumfang
und den aktiven Serverfunktionen entsprechen. Keine globale 1:1-/Fehlerfreiheitsbehauptung.

## Technik und Artefakte

Lokales Ausgabeverzeichnis: `/Volumes/SkyOS-Workspace/IDE/Release-1.0.8-10060/`.

- iOS: Releasearchivierung und lokaler App-Store-Connect-Export erfolgreich. Archiv:
  `Skydown-1.0.8-10060.xcarchive`; IPA: `export/22kydwn.ipa` im genannten SSDverzeichnis.
  Archiv zunächst automatisch development-signiert, exportierte IPA ausdrücklich mit
  `Apple Distribution: Ngoc Anh Nguyen (F3BNLG6L7P)` verifiziert. Deep/strict Codesignprüfung
  erfolgreich; echte IPA enthält com.skydown.ios, Version 1.0.8, Build 10060.
  Exportentitlements: production APNs, Apple Sign-In Default, passende Team-/App-/Keychaingruppe,
  get-task-allow=false. Keine Behauptung einer Apple-Uploadvalidierung oder nativen Abnahme.
  SHA-256: `73c5fee84da7a8c4006f97a64f90d23bbf2e4f226a53d72b200ec1890636afb9`.
- Android: `bundleRelease assembleRelease`, offline, ohne Test-/Deploymenttasks ausgeführt.
  Erster Build stoppte an der Signierungsprüfung: `Android release signing is not configured`.
  Weder `keystore.properties` noch vollständige SKYOS_UPLOAD_*/SKYDOWN_UPLOAD_*-Konfiguration
  vorhanden. In diesem ersten Pass kein neues AAB/APK erzeugt; inzwischen durch Fund des
  vorhandenen Keys und erfolgreichen signierten Build aufgelöst (Nachfolgeschritt unten).
  Kein Debugsignatur-Bypass, kein Ersatzkey.
- Android Release-Kotlin separat erfolgreich kompiliert; vollständiger statischer Quell-/
  Ressourcenlauf und Versions-/Firebaseidentitätsprüfung grün. Keine Funktionstests neu ausgeführt.
- Der erste Identitätsprüflauf hing bei Standard-Paketauflösung und wurde gezielt beendet.
  Das vorhandene Skript unterstützt jetzt optionale SSDpfade über SKYOS_RELEASE_DERIVED_DATA_DIR
  und SKYOS_RELEASE_PACKAGE_DIR; automatische Paketauflösung/-updates sind für diese Prüfung
  deaktiviert. Erneuter Lauf mit bestehenden SSDcaches erfolgreich, keine Dependencyänderung.
- Logs: ios-archive.log, ios-export.log, android-release.log, android-compile.log,
  identity-local.log, static.log; Signatur-/Entitlementbelege im selben SSDverzeichnis.
  Eine AppIntents-Metadatenwarnung ohne AppIntents-Abhängigkeit im Archivlog; keine Archivfehler.
- Lokale Exportoptionen haben `destination=export`, nicht `upload`. Keine Uploadautomatik.
- Vorherige lokale Test-/Buildbelege: [Bestellflow](../design/order-flow-final-local-2026-11-05.md),
  [Hygiene](../preupdate-hygiene-2026-11-05.md). Nicht mit Store-/Geräteabnahme verwechseln.

## Freigabepunkte

1. **Serverkompatibilität:** Neue Direktbestellungen benötigen Vorgangs-ID und passende
   deterministische Quittung. Tatsächlichen Deploymentstand/Altclientmigration vor Upload
   überprüfen. Kein Serverrollout in diesem Auftrag. Neue Funktionen dürfen nicht bloß
   aus lokalem Quellcode als live vorausgesetzt werden.
2. **Androidsignierung:** Vorhandener Key inzwischen wiedergefunden und signierter Build
   erfolgreich. Zertifikatsabgleich mit Play bleibt vor Upload offen; Passwörter nicht in Chat/Git.
3. **Storezustand:** Beide Konsolen prüfen, ob 1.0.8/10060 frei und welcher bisherige
   Review-/Teststatus aktiv ist. Bestehende Reviews nicht ungefragt zurückziehen.
4. **Abnahme/Angaben:** Native Abnahme, Datenschutz-/Data-Safety-Angaben für Nutzerchat,
   Benachrichtigungen und KI, Accountlöschung, Kontakt-/Moderationswege, Screenshots,
   Assetlizenzen und weitere Lokalisierungen bestätigen. Keine neuen Preise aktivieren.
5. **Google-Testzugang:** Voraussetzungen und bestehende Tester/Gruppe vor Änderungen
   prüfen; Produktionsfreigabe ist nicht durch einen lokalen Build nachgewiesen.
6. **Erst separat:** Upload/Buildzuordnung, Revieweinreichung und spätere Veröffentlichung
   sind getrennte Aktionen. Kostenpflichtige Actions weiterhin nicht autorisiert.

## Nachfolgeschritt: Appleupload und vorhandener Androidkey

Separat autorisiert: Applebinary hochladen, ohne Review/Veröffentlichung; vorhandenen
Android-Uploadkey suchen. Der Appleupload verwendet ausschließlich `destination=upload`
mit `manageAppVersionAndBuildNumber=false` für das vorhandene 1.0.8/10060-Archiv.
Ergebnis: `ios-upload.log` bestätigt `Uploaded Skydown App` / `EXPORT SUCCEEDED`, Paket
in Verarbeitung am 05.11.2026 um 00:47 UTC. Keine separate Console-Processing-/Buildauswahl-
bestätigung. Keine Google-Play-Veröffentlichung oder Apple-Reviewentscheidung autorisiert.

Android: Im früheren lokalen Buildcache wurden vorhandenes `skydown-upload.jks` und
`keystore.properties` gefunden. Vorhandener Key und ältere signierte AAB aus demselben
Cache haben denselben SHA-256-Zertifikatsfingerabdruck:
`30:97:60:91:6B:65:9D:AC:44:0F:D4:33:56:04:88:57:1E:F4:21:BE:33:E9:D5:F1:AD:0B:78:2C:14:63:99:46`.
Das belegt Kontinuität mit diesem alten lokalen Artefakt, nicht die aktuelle Play-Konsole.
Vor Playupload Fingerabdruck mit App-Integrität/Uploadzertifikat der Konsole abgleichen.

Beide vorhandenen Dateien wurden unter `/Volumes/SkyOS-Workspace/Signing/Android/`
außerhalb des Gitprojekts kopiert, Verzeichnisrechte 700 und Dateirechte 600. Originale
behalten; keine Ersatzschlüssel, kein Passwortreset, keine privaten Werte in Git/Chat.
Lokaler Build bekommt vorhandene Passwörter/Alias nur über Prozessumgebung; absoluter
Keypfad wird als SKYOS_UPLOAD_STORE_FILE gesetzt. Kein Einchecken einer Signierkonfiguration.
Signierter Build gestartet; Ergebnis erst nach tatsächlicher Artefaktprüfung festhalten.

Erster signierter Android-Releasebuild stoppt bei R8, nicht an der Signierung:
`ExternalVideoWebPlayerKt.class`, `$NON_LOCAL_RETURN$`/`<anonymous>` nicht dexkonform.
Der markierte `return@key` im Compose-inline-Block wurde durch gleichwertiges if/else ersetzt.
Unsichtbarer Player bleibt ungemountet, bis er sichtbar war; kein Umschalten der Medienpolicy,
keine Abschaltung von R8. Signierter Build mit Minifizierung erneut gestartet.
Statischer Gesamtlauf nach der Änderung grün, keine neuen Funktionstests ausgeführt.

Abschluss: `android-signed-release-retry.log` bestätigt `BUILD SUCCESSFUL in 2m 27s`.
Release-Minifizierung/R8 und lintVitalRelease erfolgreich. Version-/Paketprüfung über
`verify_android_release_artifacts.sh`: VERIFY OK, com.nash.skyos, 1.0.8/10060.
APK apksigner: Verifies, v2/v3, ein Signierer. AAB jarsigner: JAR verifiziert; Zertifikat
entspricht dem oben dokumentierten bisherigen lokalen Artefakt. Diese Prüfungen ersetzen
keine Google-Play-/bundletoolvalidierung und keinen Konsolen-Zertifikatsabgleich.

Artefakte und R8mapping sind dauerhaft im SSD-Releaseordner unter `android/` kopiert:

- `androidApp-release.aab` (29.668.669 Bytes), SHA-256
  `9b238f34e5ecfffde438d26b90fa1274afc93a8f4a70025c491e21fec8a0cca5`.
- `androidApp-release.apk` (20.064.769 Bytes), SHA-256
  `841dbc4e15ce20e9e639d2ad27f3ec8562b96e67f74ddd4730c84a48779d6a58`.
- `mapping.txt` für spätere Crashsymbolikation; kein Upload ausgeführt.

Prüfgrenzen/Warnungen: SDK-XML-Toolingwarnung im Gradlelog; apksigner meldet native-access-
Warnungen des verwendeten JDKs. AAB-jarsigner meldet selbstsignierte/nicht öffentlich
vertrauenswürdige Kette und fehlenden Zeitstempel sowie ZIP/JarInputStream-Inkonsistenzen
zur Manifestposition und Eintragsabdeckung. Nicht als fehlerfreie Storevalidierung ausgeben;
vor Googlefreigabe im vorgesehenen Play-Testentwurf validieren. Logs: android-verify.log,
apk-signature.log, aab-signature.log. Keine Installation, Playupload oder Veröffentlichung.

Applecode blieb nach dem Upload unverändert; die R8korrektur betrifft nur Android. Release-
Versionsdateien, Korrektur und Dokumentation sind noch lokales main-WIP auf Basis 78b2a292,
nicht neu gepusht. Kein GitHub-Actions-Lauf in diesem Auftrag.

## App Store Connect: direkte Nachprüfung

Nach Anmeldung des Owners am 05.11.2026 direkt in der Konsole gelesen:

- TestFlight → iOS: Version 1.0.8, Build 10060, **Ready to Submit**, interne Gruppe Main.
  Damit ist die Verarbeitung abgeschlossen; keine Revieweinreichung oder Veröffentlichung.
- Appübersicht: iOS 1.0.7 **Pending Developer Release**. Das ist die ältere freigegebene
  Version, nicht die neue 1.0.8. Keine Freigabe-/Rücknahmeentscheidung getroffen.
- Appübersicht zeigt erneut **Apple Developer Program License Agreement Updated**.
  Der Account Holder muss die aktuelle Vereinbarung selbst prüfen und ggf. akzeptieren.
  Keine Zustimmung im Namen des Owners und keine Kontovertragsänderung vorgenommen.

Nur Status gelesen und zur TestFlightseite navigiert. Keine Buildzuordnung zu einem
Distributionsentwurf, Testeränderung, Revieweinreichung, Rücknahme oder Veröffentlichung.

## Anschließend autorisiert: alte Freigabe ersetzen und Review vorbereiten

Owner bestätigt persönliche Zustimmung zur Vereinbarung und autorisiert Ersatz von 1.0.7.
Die alte wartende Freigabe wurde über „Cancel Release“ zurückgenommen; Apple zeigte danach
„Developer Rejected“. Das ist eine Operatorrücknahme, keine neue Ablehnung durch Apple.
Build 10059 aus dem Entwurf entfernt (nicht aus TestFlight gelöscht), Versionsfeld auf 1.0.8
geändert und Build 10060/Version 1.0.8 über Add Build ausgewählt. Gespeichert.

DE-Update-Text aus diesem Kandidaten übernommen. Veraltete Reviewhinweise auf 1.0.4/10052,
1.0.5/10053 und automatische Veröffentlichung ersetzt: aktueller Build, unveränderte App-ID,
Navigations-/Chat-/KI-/Recoveryumfang und manuelle Freigabe. Keine ungeprüften Aussagen zur
vollständigen Künstlerliste, garantiert gültigen Zugangsdaten oder Live-KIarchitektur kopiert.
Vorhandene Reviewzugänge/Kontaktfelder beibehalten, Inhalte weder protokolliert noch getestet.
Keine zusätzlichen Sprachen/Preise/Screenshots/Datenschutzangaben geändert.

Nach echtem Seitenreload bestätigt:

- iOS 1.0.8 **Prepare for Submission**, zugeordneter Build **10060**, Version **1.0.8**.
- **Manually release this version** ausgewählt; Save deaktiviert, keine offenen Änderungen.
- „Add for Review“ aktiv, nicht angeklickt. Keine Revieweinreichung oder Veröffentlichung.
- Reviewhinweis enthält 1.0.8/build 10060; vorhandene Zugangsdaten-/Kontaktfelder gefüllt,
  keine sichtbaren Alertfehler. Das ist keine vollständige Einreichungsvalidierung.
- Öffentliche 1.0.6 unverändert **Ready for Distribution**, macOS-Entwurf nicht geändert.

Backend-/Altclientkompatibilität und die übrigen Abnahmepunkte bleiben vor tatsächlicher
Einreichung zu bestätigen. Keine neuen Funktionstests, Installation, Deployment oder Actions.

## Anschließend ausdrücklich autorisiert: Revieweinreichung

Am 05.11.2026 hat der Owner die Einreichung von 1.0.8/build 10060 angeordnet. Unmittelbar
vorher tatsächliche Version, Buildzuordnung und MANUAL geprüft, Add for Review gewählt,
den einzelnen Entwurf 1.0.8 (10060) geprüft und Submit for Review bestätigt.

Konsole bestätigt **1.0.8 Waiting for Review**, Build **10060**, **1 Item Submitted**,
**Draft Submissions (0)**. MANUAL bleibt ausgewählt. Öffentliche 1.0.6 unverändert,
keine öffentliche Freigabe, Googleaktion, Installation, Serveränderung oder Actions.
Die zuvor genannten Prüfgrenzen werden durch die Einreichung nicht nachträglich zu
technischen Abnahmen; keine neue Geräte-/Provider-/Deploymentprüfung ausgeführt.

## Google Play: Zertifikatsabgleich, Upload und Entwurfsprüfung

Owner autorisiert Upload und Prüfung im Testentwurf, ohne Veröffentlichung/Actions.
App eindeutig `22kydwn`, `com.nash.skyos`, App-ID 4973909874920988220.

### Tatsächlicher Zertifikatsabgleich

App-Integrität verweist nun auf „Mit Google Play geschützt“ → Google Play Store-Schutz →
Play App-Signatur verwalten. Dort das öffentliche **Uploadzertifikat**, nicht den
abweichenden von Google verwalteten App-Signaturschlüssel, heruntergeladen.
Beleg: `google-play-upload-cert.der` im SSD-Releaseverzeichnis. keytool-Abgleich mit
signierter AAB stimmt exakt überein, SHA-256 wie oben (30:97:60:91:…:14:63:99:46).
Keine Schlüsseländerung/-zurücksetzung, keine neuen Verträge akzeptiert.

### Entwurf und Playvorschau

Im vorhandenen Alpha-Track war nur 10058 aktiv; weder dort noch im internen Test lag
ein offener Entwurf. Deshalb neuen Entwurf im bestehenden Alpha-Track angelegt,
Track-ID 4698845272042113285, Release-ID5. Kein neuer Track, keine Testeränderung.
Exakte SSD-AAB mit SHA-256 `9b238f34e5ecfffde438d26b90fa1274afc93a8f4a70025c491e21fec8a0cca5`
hochgeladen und Verarbeitung abgewartet. Google zeigt 10060 (1.0.8), minAPI26, targetSDK37,
vier ABIs. Release-Name 10060 (1.0.8). „Als Entwurf speichern“ bestätigt Speicherung.

„Weiter“ öffnete nur die Prüf-/Bestätigungsseite. Dort **eine Warnung**, keine angezeigte
blockierende Fehlermeldung: nativer Code ohne hochgeladene Debug-Symbole. Diese Warnung
betrifft Crash-/ANRdiagnostik und wurde nicht verschwiegen oder durch Codeänderungen umgangen.
In den lokalen Outputs liegt kein native-debug-symbols-Paket vor. Play zeigt keine verlorene
Geräteunterstützung; Downloadgröße für Neuinstallationen ca.18MB. Keine zusätzliche Meldung
zum Zertifikat, Versionscode oder den zuvor dokumentierten jarsigner-Streamwarnungen sichtbar.
Das ist die konkrete Playvorschau, keine umfassende Funktions-/Sicherheitsabnahme.

DE/EN-Notizen zunächst eingegeben; nach echter Speicherung und Reload blieb **nur de-DE**
erhalten, die bestehende Standardsprache. Keine neue Storelokalisierung hinzugefügt und
keine gespeicherten englischen Notizen behauptet. Deutscher Text enthält Navigations-, Chat-/
KI-, interaktive Hilfe-, Warenkorb-/Recovery- und Stabilitätsverbesserungen, keine Garantien.

Finales „Speichern“ der Vorschauseite ausdrücklich nicht betätigt: es würde Änderungen zur
Veröffentlichungsübersicht überführen. Stattdessen zurück zur gespeicherten Entwurfseite,
reload und danach Trackübersicht geprüft. Bestätigt **Versionsentwurf 10060 (1.0.8)**,
**Entwurf**, während **10058 (1.0.6)** weiterhin für ausgewählte Tester verfügbar ist.
Keine Überprüfung eingesendet, kein Testrollout, keine Produktion, Installation, Actions,
Backend- oder Tester-/Gruppen-/Länderänderung. Produktionsdashboard: aktuell3/12 Tester,
Produktionszugriff noch nicht freigeschaltet. Händlerstatusbanner sichtbar, unverändert.

## Nachprüfung der nativen Symbolwarnung

Alle acht ausgelieferten AndroidX-SOs sind bereits in den lokalen Herstellerinputs gestript,
keine `.symtab`/`.debug_*`, bytegleich mit der hochgeladenen AAB. Kein korrektes Symbolpaket
verfügbar. Lokale FULL-Konfiguration für künftige Releases ergänzt und Gradle-DSL geprüft;
vorhandene Warnung bleibt nach direkter Playnachprüfung bestehen, keine blockierenden Fehler
angezeigt. Kein falsches Symbolpaket/Neubuild10060, keine Veröffentlichung oder Actions.
[Details und offizielle Quelle](native-symbol-warning-10060.md).
Spätere Playvorschau listet zwei Notizsprachen; die frühere Aussage, Englisch sei nach Reload
nicht gespeichert geblieben, ist damit nicht belastbar. Keine Sprachdaten neu geschrieben.

## Google Play: separat autorisierte Revieweinreichung

Owner hat die Einreichung von Alpha1.0.8/build10060 ausdrücklich autorisiert, ohne öffentliche
Veröffentlichung/Actions. Vorher exakten Track/Build und bekannte Symbolwarnung geprüft.
Vorhandene100%-Einstellung betrifft ausschließlich den geschlossenen Alpha-Track; nicht
Produktion. Vorschau über Speichern in Veröffentlichungsübersicht übernommen.

Dort genau **eine noch nicht eingereichte Änderung**: Geschlossener Test - Alpha,
10060 (1.0.8). Bereits aktivierte **verwaltete Veröffentlichung** unverändert belassen.
Andere bereits veröffentlichbare Änderungen nicht geöffnet/veröffentlicht. Einreichung
über „1 Änderung zur Überprüfung einreichen“ und Bestätigungsdialog „Änderungen zur
Überprüfung senden“ abgeschlossen.

Direktes Readback: **Änderungen, die überprüft werden**, Alpha10060 (1.0.8), nicht mehr
„noch nicht eingereicht“. Automatische Vorabprüfungen laufen; Google sagt ausdrücklich,
dass die Änderung nach deren Abschluss in die Prüfung weitergeht, Anzeige maximal14Minuten.
Keine Behauptung, diese seien bereits bestanden, eine menschliche Prüfung gestartet oder
Freigabe erfolgt. Keine Veröffentlichung, kein separater manueller Testrollout, keine
Produktion/Tester-/Key-/Backendänderung oder GitHub Actions. Bekannte Symbolwarnung bleibt.

## Später autorisierte Veröffentlichung: Google Alpha

Nach „veröffentliche“ und erneutem „jetzt“ frische Prüfung: Google zeigt genau eine genehmigte
Änderung Alpha10060 (1.0.8), keine laufende Review. Einzelveröffentlichung bestätigt.
Readback Veröffentlichungsübersicht: zuletzt veröffentlicht am5.November2026, keine
ausstehenden veröffentlichbaren Änderungen. Alpha-Track: aktiv, neuester Release10060
(1.0.8), **Für ausgewählte Tester verfügbar**, Veröffentlichungsdatum5.November.

Nur geschlossener Alpha-Track freigegeben. Keine Androidproduktion/Trackhochstufung,
keine Tester-/Gruppen-/Länder-/Backend-/Keyänderungen oder Actions. Verwaltete Veröffentlichung
bleibt eingeschaltet. Sichtbarkeit auf Geräten kann verzögert eintreten, nicht getestet.

Apple nach Reload abgemeldet; keine aktuelle Freigabe oder Veröffentlichung festgestellt.
Keine Appleaktion außer Statusaufruf. Owneranmeldung für weiteren Applecheck erforderlich.
