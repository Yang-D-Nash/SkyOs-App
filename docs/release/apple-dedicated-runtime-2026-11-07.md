# Eigene Apple-Serveridentität — eingerichtet, noch nicht verwendet

Nachfolgende [eigene Ankersuche](apple-owner-anchor-check-2026-11-07.md): genaues verifiziertes
Ownerkonto bestätigt, aber kein Appleanker in Profil/Canonical/eigener Applehistorie. Der später
bedingt freigegebene Einmal-Lesecheck blieb deshalb ohne Secretread/Appleaufruf blockiert.

Stand 07.11.2026, Europe/Berlin. [Redigierter Einrichtungsnachweis](apple-dedicated-runtime-2026-11-07.json).
Nachfolger der [Runtimezugriffsprüfung](apple-runtime-access-2026-11-07.md).
Ownerfreigabe: eigene Identität mit minimalen Rechten einrichten; **keine Aktivierung, kein
Deployment, keine Installation, kein Commit/Push oder Storeeingriff**.

## 1. Tatsächlich eingerichtete Cloudressourcen

| Ressource | Ergebnis |
| --- | --- |
| Projekt | `skydown-a6add` |
| Servicekonto-ID | `skyos-apple-status` |
| Anzeigename | `SkyOS Apple status runtime` |
| Projektrolle | `projects/skydown-a6add/roles/skyosAppleStatusRuntimeV1`, Stage `GA`, genau vier Berechtigungen |
| Bedingte Projektbindung | Neue Rolle ausschließlich für dieses Konto; `resource.name == "projects/skydown-a6add/databases/(default)"` |
| Secretbindung | `roles/secretmanager.secretAccessor` für dieses Konto nur an `APPLE_STATUS_CREDENTIALS` |
| Benutzerverwaltete Servicekontoschlüssel | **0**, keine erzeugt oder heruntergeladen |
| Aktive Funktionen mit neuer Identität | **0** in vollständiger regionaler Inventur |

Servicekonto und Rolle waren vor Anlage jeweils HTTP 404, die bestehende `(default)`-Datenbank
HTTP 200 / `FIRESTORE_NATIVE`. Benötigte Operatorrechte vorab bestätigt. Vier ausdrückliche
Cloudänderungen: Kontoanlage, Rollenanlage, eine bedingte Projektbindung, eine Secretbindung.
Kein weiterer IAM-Grant, keine erneute Secretversion und keine APIaktivierung.

Beide Policies frisch mit Versionsanforderung 3 und Etag gelesen, gezielt ergänzt und danach
zurückgelesen. Alle anderen Bindings und Projekt-Auditkonfiguration byteunabhängig kanonisch
verglichen und unverändert bestätigt; keine blinden Write-Retries. Das alte gemeinsame Runtimekonto
hat weder neue Rechte erhalten noch alte verloren.

## 2. Warum genau diese vier Datenrechte?

| Berechtigung | Quellbezug |
| --- | --- |
| `datastore.entities.get` | Runtimekonfiguration, Lifecyclebarriere, Nutzerprofil, Paymentkonfiguration, Canonical-/Admissiondaten und transaktionale Reads |
| `datastore.databases.get` | Firestore-Transaktion beginnen/zurückrollen; kein Datenbank-Adminrecht |
| `datastore.entities.create` | Neue Canonical-/Beobachtungs-/Lifecycle-/Entitlementereignisdokumente und Membershipspiegel, Merge ohne Existenzvorbedingung |
| `datastore.entities.update` | Bestehende Profile/Entitlements/Admission-/Lifecyclefelder und Status-/Metriktransforms aktualisieren |

Geprüfte Kette: `syncIosAiSubscriptionStatus` → `assertCallableSecurity` / `getRuntimeConfig`,
`assertAccountWritesAllowed`, `loadUserData`, `loadPaymentMethodSettings`, `loadCanonicalAiEntitlement`,
`appleCurrentStatusSync.resolve`, `appleNativeStore.apply` und nachgelagerter Membershipspiegel mit
`attributeHintConversionToMembershipEvent`. Letzterer liest feste Dokumente und führt Transaktionen
aus, aber keine Collectionquery. **Keine** Query-/Listen-, Dokumentlösch-, Index-/Datenbankverwaltung,
Auth-Claims-/Nutzerverwaltung, KI-/Vertex-, Storage-, Secretwrite-, Billing-, Deploy- oder
Servicekonto-Impersonationsrechte hinzugefügt. `FieldValue.delete()` entfernt Felder innerhalb
eines Updates, nicht Dokumente; dafür kein `datastore.entities.delete` erforderlich.

Die Rechte sind aus dieser Quellkette abgeleitet, **nicht durch echte Firestoretransaktionen
ausgeführt**. SDK-/Coldstart-/Genkit-Telemetrie aus dem gemeinsamen Composition Root ist noch
kein erfolgreicher Abnahmetest unter der neuen Identität. Keine pauschalen Trace-/Model-/Logging-
Rollen als vorsorgliche Fehlerumgehung vergeben; vor Rollout benötigte Initialisierung separat prüfen.
[Firebase: Firestore-Methoden und IAMrechte](https://firebase.google.com/docs/firestore/security/iam).

**Sicherheitsgrenze:** Die IAM-Bedingung begrenzt auf die Standarddatenbank, nicht auf Collections,
Dokumente, Konten oder Felder. Ein kompromittierter Prozess mit dieser Identität könnte dort
Dokumente lesen/anlegen/ändern. Admin-/Server-SDKs unterliegen IAM, nicht den mobilen Security Rules;
deshalb bleiben Kontobindung, Lifecycle-/Race-Schutz und serverseitige Validierung zwingend.
Die neue Rolle ist kleiner als `roles/datastore.user`, aber keine dokumentgenaue Zugriffssperre.
[Google: datenbankspezifische Bedingungen](https://docs.cloud.google.com/firestore/native/docs/manage-databases#configure_per-database_access_permissions).

Auch der Secretgrant erlaubt dem Konto das Lesen dieses Secrets; er ist kein ausschließlich an
einen Funktionsnamen gebundener Schlüssel. Identität nicht für weitere Workloads wiederverwenden.
Kein lokaler Servicekonto-JSON-Schlüssel und kein Token-Creator-Grant eingerichtet.

## 3. Nachgewiesener Zustand versus noch offene Runtimeabnahme

Metadatenabschluss UTC `2026-11-07T00:03:49.612Z`:

- Aktiver iOS-Sync bleibt beim bisherigen Konto, `ACTIVE`, `nodejs22`, letzte Änderung
  `2026-10-13T20:34:24.660509937Z`, maximal 20 Instanzen und keine neue Secretbindung.
- Neue Identität in keiner der regionalen Functions zugewiesen; kein serviceAccount-Quellparameter
  oder Deploymanifest geändert. Lokales Maximalinstanzenziel bleibt 3, noch nicht live übernommen.
- Secret weiterhin genau Version 1 (`ENABLED` als Secret-Manager-Zustand). Der seit dem vorherigen
  sicheren Payloadreadback bekannte Anwendungsvertrag bleibt `enabled: false`; heute kein
  Payloadread, kein JWT erzeugt oder Appleaufruf ausgeführt.
- Eigenpolicy des neuen Servicekontos ohne Bindings. Operator besitzt laut Read-only-Probe bereits
  `iam.serviceAccounts.actAs`, nicht `iam.serviceAccounts.getAccessToken`. Keine Rechte nachgerüstet
  und kein Konto impersoniert. ActAs ist kein Beleg für funktionierende Laufzeit oder Secretzugriff.

Ein anfänglicher zusätzlicher Metadatencheck wurde nicht als Erfolg gewertet; die Accountpolicy
anschließend mit dem vorgesehenen Read-only-POST abgefragt. Alle abschließenden Metadatenabrufe
HTTP 200. Kein Policywrite wegen dieser Diagnose wiederholt.

**Damit abgeschlossen:** Identitätsanlage und zwei konfigurierte, durch Policyreadback bestätigte
Minimalgrants. **Nicht abgeschlossen:** effektiver Secret-/Firestorezugriff als neue Runtime,
Conditionsdurchsetzung, Node-22-/Coldstart-/App-Check-/Produktabnahme und Deployment.
Der zuvor deaktivierte IAM Troubleshooter wurde nicht aktiviert. Keine Ausweitung zur Erlangung
eines künstlich grünen Tests.

## 4. Echte Apple-Prüfung: konkret vorbereiteter nächster Auftrag

[Freigabevorlage für den isolierten Lesecheck](apple-provider-readcheck.request.template.json).
Alle Freigabefelder bleiben `false`, alle privaten Eingabereferenzen `null`. Nicht mit echten
Transaktions-IDs, UIDs, JWTs oder Roh-JWS im Repository ausfüllen.

1. Eigenen, kontrolliert bekannten und verifizierten Transaktionsanker sowie Kontobindung sicher
   außerhalb von Chat/Git referenzieren. Keine fremden Bestände scannen, keine ID raten, kein
   neuer Kauf als Authentifizierungsprobe. Ohne freigegebenen Anker bleibt der Check blockiert.
2. Umgebung ausdrücklich festlegen. Vorhandener Cloudvertrag ist Production; Sandbox benötigt
   eigene ausdrückliche Testfreigabe und vorhandenen echten Sandboxbeleg. Keine stille Änderung
   des Cloudsecrets oder des produktiven `allowSandbox: false`.
3. Gesondert genau einen Secretread und einen echten GET gemäß den [begrenzten Vorbedingungen](apple-runtime-access-2026-11-07.md#4-echte-apple-vorprüfung-ohne-deployment-vorbereiten)
   genehmigen: 12 Sekunden insgesamt, feste Hosts, keine Redirects/Retry-/Umgebungsfallbacks,
   bestehende Body-/Zeilen-/JWS-Grenzen. Nur ausdrücklich genehmigte Prozesskonfiguration,
   keine persistierte Cloudaktivierung für den Test.
4. Produktionsparser und echte JWS-Verifikation einschließlich App-/Produkt-/Anker-/Kontobindung
   verwenden, keinen nur dekodierten Beleg. Reine HTTP-200-Antwort ist kein Bestehen. Der aktuelle
   Verifier nutzt keine Online-Zertifikatsprüfung; diese Abnahmegrenze bleibt sichtbar.
5. Nur bereinigtes Ergebnis speichern, keine Businesswrites, Callables, Modellaufrufe, Mails,
   Pushs oder POD. Ein Operator-Lesecheck beweist Applezugang, **nicht** Runtime-IAM. Anschließend
   effektiven Runtimecheck separat planen; fehlendes GetAccessToken nicht durch neue Rechte umgehen.

Die 37 vollständigen Anbieterfälle bleiben **0 ausgeführt**. Diese Vorlage ersetzt weder
Kauf/Restore/Widerruf noch App-Review-/Sandbox-/Closed-App-Verhalten.

## 5. Späterer Rollout und Rücknahme — weiter gesperrt

Vor einer gesondert freigegebenen Bereitstellung: exakten Runtime-Serviceaccount im einzelnen
Syncziel lokal verdrahten, passende Vier-Gruppen-Rolloutreferenz prüfen, neue Quellenidentität und
Tests genehmigen. Kein globales `setGlobalOptions` für die gemeinsame Funktionslandschaft.
Die aktive Secretversion erst nach separater Aktivierungsfreigabe erzeugen und exakte Versions- /
Revisionsübernahme prüfen. Vorherige Daten-/Revisionskompatibilität und offene Käufe erhalten.

Rücknahme einer heute eingerichteten Berechtigung später gezielt mit frischem Etag/Policymerge:
nur diese zwei Bindings entfernen, andere Grants unverändert lassen. Konto/Rolle nicht blind
löschen oder deaktivieren, solange neue Verbraucher/Deploymentzuweisungen nicht geprüft sind.
Ein IAM-Entzug ersetzt keinen Widerruf bereits ausgegebener Apple-JWTs.

## 6. Lokaler Abschluss

Nur Dokumentation neu/geändert; Runtime-/Rules-/Projektfingerprint der 151 erfassten Dateien bleibt
`d872fa886f174cb0082bf7b5d89443aa78021d31717964f2695c05409487f7ed`.
`main`, Basis `78b2a29275e2a63de4ac06e35c7755ed6d644fd6`; bestehendes WIP erhalten.
Offline-Rolloutprüfer, Shopgrenze, JSON-/Link-/Whitespaceprüfung erfolgreich. Keine Funktionstests,
Emulatoren oder Builds ausgeführt; neue IAMrechte nicht als funktionale Abnahme gewertet.
Originale 10060-IPA/AAB erneut per SHA256 unverändert, siehe JSON-Nachweis.
Keine Budget-/Preis-/Daten-/Secretinhaltsänderung. Kein Deployment, Installation, Push oder Actions.
Aktueller Gesamtstand weiterhin **NO-GO**, nicht allein durch diese Vorbereitung releasebereit.
