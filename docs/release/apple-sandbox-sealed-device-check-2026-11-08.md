# Nash — gesperrter Sandboxclient installiert und gestartet

Stand 08.11.2026, Europe/Berlin. Nachfolger der
[Vorbereitung](apple-sandbox-next-device-step-2026-11-08.md).

**Lokaler Nachfolger:** [Sperrdarstellung nach dem UX-Fund überarbeitet und unsigniert kompiliert](apple-sandbox-disabled-actions-2026-11-08.md).
Nicht auf Nash installiert; die folgenden Gerätebefunde gehören weiterhin zum alten signierten Artefakt.

## Fortsetzung: untere Aktionen und Kaltstart geprüft

Nach separatem Auftrag den unveränderten gesperrten Client und seine Gerätezuordnung erneut
bestätigt. Signatur/Bundlefingerprint und konstant geschlossenes Kaufgate weiterhin gültig.
Nur den exakt zugeordneten Clientprozess **56760** regulär beendet, danach durch die
gefilterte Prozessliste dessen Abwesenheit bestätigt. Anschließend dieselbe installierte App
erfolgreich mit neuer Prozess-ID **56768** geöffnet, `2026-11-07T23:50:20.122Z`
(08.11.2026, 00:50:20 Berlin). Keine Neuinstallation oder Löschung.

Ein erster Wiederöffnungsaufruf wurde lokal vom CLI-Parser abgewiesen, weil die Optionen
hinter dem positionsabhängigen Bundleargument standen. Mit Optionen vor dem Bundleargument
korrigiert; kein Appcrash, keine Freigabe- oder Geräteeinstellungsänderung.
Die erste Bildschirmaufnahme traf noch den animierten Appwechsel und gilt **nicht** als
Sperrnachweis. Eine spätere stabile Aufnahme zeigt die unteren Bereiche:
`/Volumes/SkyOS-Workspace/IDE/AppleSandboxDeviceCheck.oGfmLT/sealed-client-after-reopen-settled.png`.

Sichtbar: unveränderter gesperrter Initialstatus, ausgeschalteter Käufer-Schalter, alle drei
vollständig lesbaren Aktionen sowie Schutzgrenzen. Der Owner hat nach gezieltem Antippen
bestätigt: **„Alle drei bleiben ohne Wirkung“**. Das ist ein manueller Bediennachweis,
keine durch den Agenten ausgeführte Touchautomation. Kein Kaufdialog oder geänderter Status
gemeldet. Kein Kauf bestätigt, keine Produkt-/Recoveryaktion vom Agenten aufgerufen.

**UX-Fund:** Die gesperrten Buttons wirken mit weißen Texten und blauen Icons noch wie aktive
Aktionen. Technische Sperre und verständliche Darstellung sind getrennt zu beurteilen.
Explizite gesperrte Darstellung/Hinweis als offener UI-Punkt festgehalten; keine Quelländerung,
neuer Build oder Installation unter diesem Prüfauftrag. Keine pauschale Barrierefreiheitsabnahme.

Ein nativer Accessibility-Inspector wurde lokal geöffnet, lieferte aber keine verwertbare
Remote-Elementprüfung und wurde wieder geschlossen. Kein UI-Test-Runner oder zusätzlicher
Geräteclient installiert. Den reinen Hintergrund-/Vordergrundwechsel getrennt vom
Kaltstart durch den Owner geprüft: Home-Bildschirm ohne Wegwischen des Clients, danach
wieder geöffnet. Owner bestätigt **„Ja, alles bleibt gesperrt“** für ausgeschalteten
Käufer-Schalter, wirkungslose drei Buttons und erhaltenen Sperrstatus.
Auch dies ist ein manueller Ownernachweis, keine Agent-Touchautomation oder AX-Messung.
Damit sind die konkret angefragten Sperr-/Schließen-/Wiederöffnungsprüfungen für diesen
gesperrten Client abgeschlossen; keine allgemeine Lifecycle-/Netzwerk-/Kaufabnahme.
Die älteren Aussagen „untere Buttons nicht geprüft“ weiter unten sind damit historische Stände.

10060-IPA/AAB erneut SHA-256-identisch. Backupabbild bleibt geschlossen. Kein Kauf,
Kontologin, Löschen, Restore, Aktivieren, Deployment, Commit, Push oder Actions.

## Auftrag und tatsächlicher Stand

Der Owner hat Installation und Start des unveränderten **gesperrten** Sandboxclients auf
Nash ausdrücklich erlaubt und das verbleibende Datenrisiko akzeptiert. Keine Freigabe für
Kauf, Löschen, Wiederherstellung, Deployment oder Push. Kaufgate nicht verändert.

**Ergebnis:** Genau eine Installation erfolgreich, Ziel-App anschließend über die Bundle-ID
zurückgelesen: `Skydown Sandbox Lab`, `com.skydown.ios`, Version **0.0.1 (1)**,
`builtByDeveloper: true`. Danach erfolgreicher Vordergrundstart, Prozess-ID 56760.
Die normale App 1.0.6 (10058) war unmittelbar vorher installiert; unter derselben Appkennung
ist jetzt der Testclient vorhanden. Keine separate Deinstallation, kein Offloading und
keine Geräte-/Containerlöschung ausgeführt. Datenerhalt nicht durch diese Installation bewiesen.

Vorher rein lesend bestätigt: exaktes Nash/iPhone 16 Pro/iOS 27.0.1, normale Appbaseline,
signierter Bundlefingerprint `dd417766e70218fe4fc3bb0b1af7d1c1c737e1a4454f899ea36ca05e0f87f1b3`,
strenge Signaturgültigkeit, Kaufgate im Binary konstant false. Developer Mode war bereits
aktiv, DDI verfügbar und Pairing vorhanden; nichts davon eingeschaltet oder geändert.

## Sichtprüfung auf dem echten Gerät

Screenshot nach Start: `2026-11-07T23:47:28.861Z`, also **08.11.2026, 00:47:28 Berlin**.
Geschützt lokal außerhalb von Git:
`/Volumes/SkyOS-Workspace/IDE/AppleSandboxDeviceCheck.oGfmLT/sealed-client-foreground.png`.

Direkt im Screenshot bestätigt:

- Titel „Sandbox-Belegtest“, Abschnitt „SKYDOWN · SANDBOX LAB“.
- Hinweis „Lokaler Belegtest. Kein Firebase, keine KI-Freischaltung, kein Upload.“
- Schlosszeile „Kauf im Build gesperrt“.
- Festes Produkt „Creator · monatlich“, Umgebungstext „Nur Apple-Sandbox · Deutschland“.
  Diese statischen Texte sind **kein** echter Produkt-/Umgebungsnachweis.
- Käufer-Schalter aus und optisch deaktiviert; nicht betätigt.
- Initialstatus „Prüfbuild: Käufe und StoreKit-Zugriffe sind standardmäßig gesperrt.“
- Kein Preis, Kaufdialog oder Anmeldung in der sichtbaren Ansicht.

Die drei Aktionsbuttons liegen unterhalb des aufgenommenen Ausschnitts. Deren gerenderter
Zustand, Antippverhalten, Scrollen, VoiceOver und Vorder-/Hintergrundwiederkehr wurden
**nicht** als erledigt ausgegeben. Ihre Sperrverdrahtung ist in der unveränderten Quelle/
dem gepinnten Artefakt geprüft, aber damit nicht unabhängig auf dem Gerät bedient.
Keine UI-/Kauf-/Recoveryaktion ausgelöst. Der sichtbare Sperrstatus ersetzt keine
Netzwerkmessung und beweist keine vollständige Geräte- oder Zahlungsabnahme.

## Lokaler Startfehler nachvollziehbar korrigiert

Die Installation war erfolgreich. Zwei nachfolgende lokale CLI-Aufrufe mit expliziter leerer
Umgebungsangabe `{}` wurden vom Werkzeugparser mit „Unable to decode environment variables“
abgewiesen. Das war kein belegter Appcrash und kein Anlass für Neuinstallation oder Löschung.
Danach dieselbe bereits installierte App ohne dieses Flag gestartet; etwaige
`DEVICECTL_CHILD_*`-Variablen nur aus der Umgebung des aufrufenden Werkzeugprozesses entfernt.
Keine Appkonfiguration, Käufer-/Runfreigabe oder iPhoneeinstellung gesetzt.
Der korrigierte Start meldet `outcome: success`; Screenshot zeigt den Client im Vordergrund.

## Datensicherung, Rückweg und Grenzen

Die zuvor abgeschlossene verschlüsselte Yotta-Sicherung bleibt sauber ausgehängt und wurde
nicht erneut gelesen/verändert. Kennwortwerte, JWS oder fremde Apps/Container nicht abgefragt.
Rückweg zur normalen Store-App bleibt eine **separate** Entscheidung: keine automatische
Deinstallation oder Ganzgerätewiederherstellung. Bei Installationskonflikt stoppen.
Aktuelle lokale Zustände/Keychain-/Backupabdeckung und verlustfreie Rückkehr sind nicht
nachgewiesen. Die vorab akzeptierten Risiken werden durch den gelungenen Start nicht aufgehoben.

Keine Sandboxanmeldung, Produktabfrage, Transaktion, Kaufbeleg oder KI-/Abofreischaltung.
Keine Providerstatusanfrage, Cloud-/IAM-/Secret-/Preis-/Budgetänderung. Für einen späteren
echten Sandboxkauf braucht es eine neue gesonderte Freigabe und einen neu geprüften,
befristet freigegebenen Client; dieser installierte Build bleibt kaufgesperrt.
37 vollständige Anbieterfälle weiter nicht ausgeführt.

## Geschützter Stand

10060-Originalartefakte nach Installation erneut identisch:

- IPA SHA-256 `73c5fee84da7a8c4006f97a64f90d23bbf2e4f226a53d72b200ec1890636afb9`.
- AAB SHA-256 `9b238f34e5ecfffde438d26b90fa1274afc93a8f4a70025c491e21fec8a0cca5`.

Keine Haupt-App-/Testclientquellen oder Binaries verändert/neu gebaut. Keine funktionale
Testsuite, weitere Appinstallation, Löschung, Wiederherstellung, Aktivierung, Deployment,
Commit, Push, GitHub Actions oder Storeveröffentlichung. Bestehendes WIP erhalten.
Nur gezielte Geräteinstallation/Start/Screenshot und lokale Dokumentation.

**Teilgate erreicht:** Gesperrter Client installiert, gestartet und oberer Sperrbildschirm
auf Nash visuell bestätigt; untere Aktionen sowie Kaltstart und Hintergrundrückkehr im
oben dokumentierten Umfang nachgeprüft. UX-Verbesserung der Sperrdarstellung offen.
**Nicht erreicht:** vollständige Geräte-/Kauf-/Serverabnahme.
