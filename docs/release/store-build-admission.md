# Store-Freigabe für Onlinezugriff

## Live-Befund (nur GET)

- Remote Config: kein plattformspezifischer Mindestbuild-/Store-Verfügbarkeitsparameter gesetzt.
- Firestore `system/runtimeConfig`: keine expliziten Werte für `appCheckMode` und `appCheckAiSoftFailEnabled`. Das ist kein Nachweis dafür, welche Defaults der tatsächlich bereitgestellte Functions-Build verwendet.
- Firebase App Check: Firestore und Authentication sind nicht im Enforcement-Modus; Storage ist im Enforcement-Modus. Einzelne callable Functions können zusätzliche eigene Prüfungen haben.
- Android Play Integrity: nicht erkannte und nicht lizenzierte Installationen sind laut Konfiguration nicht zugelassen. Das ist keine Liste einzeln freigegebener Builds.

## Lokaler Serverbaustein

`store-build-admission.js` nimmt nur serverseitigen Anfragekontext und eine serverseitige Freigabeliste an. Google prüft Paket, Lizenz, Erkennung, Build, Frische und Bindung an die erwartete Anfrage. Apple prüft eine signierte Produktions-App-Transaktion für die korrekte App und die App-Store-Versions-ID. Zusätzlich ist eine separat verifizierte Bindung an die App-Instanz und Anfrage erforderlich. Eine signierte Transaktion allein reicht nicht. Eine Challenge muss nach erfolgreicher Prüfung atomar verbraucht werden.

`store-build-providers.js` bereitet die vorhandene Apple-Verifikationsbibliothek und den Google-Provider vor. Beide werden erst bei expliziter Instanziierung benutzt. Der erlaubte Apple-Wert ist Apples externe Versions-ID, nicht die lokal angezeigte Buildnummer.

## Vor Aktivierung offen

1. Lokal implementiert: Challenge-Speicher, Apple-Key-Registrierung und Assertion-Prüfung mit atomarem Counter, native Aufrufe der optionalen Handler. Offen: App-Attest-Capability/Produktionssignierung und Geräteabnahme mit echten Skydown-Store-Belegen. Die Challenge gilt nur für die konkrete Produktionsanfrage.
2. Service-Identität und Google-Providerzugriff prüfen. Freigabeliste ausschließlich aus verifizierten Store-Releases pflegen; keine Kundenangaben übernehmen.
3. Geschützte Endpunkte an den Freigabecheck anschließen. Die beiden neuen Challenge-Collections sind explizit nur für das Backend zugänglich. Die bestehenden direkten Fachzugriffe sind noch nicht hinter der Store-Freigabe: sie benötigen eine installationsgebundene, kurzlebige Sitzung oder eine Migration hinter autorisierte Endpunkte. Keine kontoweiten Firebase-Custom-Claims als Ersatz; eine Freigabe darf nicht auf andere Geräte desselben Kontos übergehen. Öffentliche Katalog- und Medienpfade separat klassifizieren. App Check pro Dienst ist nicht gleichbedeutend mit einer Build-Allowlist.
4. Zuerst gültige Store-Clients je Plattform abnehmen. Danach stufenweise aktivieren und einen Rückweg vorhalten. Sandbox, Review- und Testkanäle separat entscheiden, nicht als Produktion behandeln.

Standardmäßig keine zusätzlichen exportierten Endpunkte. Keine echten Provider-Aufrufe oder IAM-Änderungen. Die lokalen Rules verwehren direkten Clientzugriff auf Challenge- und Apple-Key-Dokumente; kein Deploy und keine Live-Sperre.

## Lokaler Referenzablauf: Produktionsanfrage

`functions/src/requests/store-verified-production-inquiry.js` normalisiert die Anfrage gegen den servereigenen Paketkatalog. Die Challenge wird an Konto, Firebase-App-ID, Anfrage-ID, Paket-ID, Katalogversion und normalisierte Felder gebunden. Die geprüfte Aktion wird direkt an die injizierte Persistenz übergeben; es wird kein übertragbares Zugriffstoken ausgestellt. Scheitert die Persistenz nach dem Challenge-Verbrauch, erfolgt ein neuer Nachweis mit derselben Anfrage-ID; die vorhandene Bestell- bzw. Anfrage-Idempotenz darf nicht umgangen werden.

Lokal mit Speicheradapter und simulierten Plattformantworten geprüft: geändertes Paket, geänderte Felder oder Anfrage-ID, anderes Konto bzw. andere Firebase-App, fehlende Apple-Bindung, erneuter Gebrauch und parallele Einlösung. Bei Parallelzugriff wurde genau eine Aktion an die Persistenz übergeben. Der angeschlossene optionale Callable nutzt die vorhandene idempotente Speicherung.

## Konfiguration und Grenzen

- Server: `PRODUCTION_STORE_PROOF_REQUIRED=true` exportiert die beiden Nachweis-Callables und sperrt den bisherigen Paketeingang ohne Nachweis. Ohne Freigabe bleibt das Verhalten unverändert. `STORE_PROOF_IOS_FIREBASE_APP_ID` und `STORE_PROOF_ANDROID_FIREBASE_APP_ID` müssen verschieden sein. `PRODUCTION_STORE_APPROVED_RELEASES` ist serverseitiges JSON mit `ios` und `android`, jeweils Einträge `{id, storeAvailableAtMs}`.
- Native Clients verwenden den Nachweispfad nur bei aktivem Remote-Config-Parameter `production_store_proof_required`. Sobald der Pfad aktiv ist, gibt es keinen stillen Fallback nach einem Fehler. Die Einführung benötigt kompatible Store-Clients vor dem Wechsel; die globale Server-Flag noch nicht aktivieren.
- Die verwendete Apple-Bibliothek wurde gegen ihre signierte Produktionsfixture sowie Negativfälle geprüft; die atomare Bindung wurde mit simuliertem Counter getestet. Der Apple-Nachweis kombiniert Store-Transaktion und Bestätigung einer App-Instanz über dieselbe Challenge. Das ersetzt keine geprüfte Store-Herkunft für andere Features und keinen echten Produktiv-Gerätenachweis.
- Vor Freischaltung: Apple-Entitlement und signierten Build separat prüfen, Runtime Node 22 und beide vollständigen Builds verifizieren, reale Anbieterprüfung und Wiederherstellung bei ungültigem Installationsschlüssel abnehmen. Firebase-Fachzugriffe außerhalb der Produktionsanfrage bleiben unverändert.

## Lokaler Build- und Signierungsbefund

- Vollständiger iOS-Debug-Build für den Simulator ohne Signierung und Android-Debug-APK offline erfolgreich. Beide enthalten den mit dem Backend abgeglichenen Videokatalog. Keine Installation oder Store-Provider-Aufrufe.
- Die lokale Projektdatei `SkydownApp.entitlements` und das damals signierte 1.1.0-Archiv besitzen kein App-Attest-Entitlement. Zwei passende lokale Provisioning Profiles (Development und Distribution) erlauben App Attest einschließlich Produktion. Das belegt die Profilberechtigung, nicht das Entitlement einer neuen signierten Binärdatei.
- Neuer lokaler Kandidat **1.1.1 (10063)** auf Yotta: `BuildCache/AppAttest-1.1.1-10063.vFGQvV/Skydown-1.1.1-10063-AppAttest.ipa`. Entwicklungs- und Release-Konfiguration setzen App Attest getrennt. Der erste Xcode-Export aus dem unsignierten Archiv übernahm App Attest und Push nicht in die Signatur und ist nicht der Kandidat. Eine separate lokale Kopie wurde mit den vorgesehenen Produktionsberechtigungen re-signiert.
- Am finalen IPA geprüft: strikte Signaturprüfung einschließlich eingebetteter Komponenten, Signaturzertifikat im Distributionsprofil, korrekte App-ID, App Attest und APNs auf `production`, Debugger-Entitlement aus, Versionswerte und Preiskatalog. Keine Transporter-/Apple-Validierung, keine Installation und kein Nachweis auf einer echten Store-Installation. Die veröffentlichte 1.1.0 wurde nicht geändert.

## Apple-Validierung und Upload 1.1.1 (10063)

- Xcode Organizer: „Validation completed with warnings“, keine Validierungsfehler. Fünf fehlende dSYMs von FirebaseFirestoreInternal, absl, grpc, grpcpp und openssl_grpc betreffen die Symbolisierung von Abstürzen.
- App Store Connect: Upload bestätigt, Build zunächst serverseitig in Verarbeitung. Der Versionsentwurf ist auf manuelle Veröffentlichung gestellt. Kein Firebase-Deployment und keine Aktivierung der Store-Freigabe.
