# Eigener Apple-Transaktionsanker — geprüft, Lesecheck blockiert

Danach [kontrollierten Sandbox-Testkauf vorbereitet](apple-sandbox-purchase-preparation-2026-11-07.md),
jedoch keinen Käufer angelegt, Testclient implementiert oder Kauf gestartet. Dieser Ankerbefund
bleibt unverändert; kein neuer Beleg oder Statusaufruf aus der Vorbereitung abgeleitet.

Stand 07.11.2026, Europe/Berlin. [Redigierter Nachweis](apple-owner-anchor-check-2026-11-07.json).
Nachfolger der [eigenen Apple-Serveridentität](apple-dedicated-runtime-2026-11-07.md).
Auftrag ausdrücklich: eigenen verifizierten Transaktionsanker suchen und **damit** einmalig
Apple lesen, ohne Aktivierung, Deployment, Installation oder Gitpush. Die eigene Suche ist erfolgt;
die Bedingung für den echten Appleaufruf ist **nicht erfüllt**.

## Tatsächlich geprüft

1. Livekonfiguration des iOS-Synccallables nur im Prozess gelesen und ausschließlich mögliche
   Owner-Overrides ausgewertet. Kein Override vorhanden; kanonischen Ownerfallback aus
   `functions/src/security/constants.js` verwendet, keine beliebige CLI-Anmeldung als Appkonto
   angenommen und keine Umgebungsvariablen ausgegeben.
2. Exakte Auth-Abfrage nach dieser einen Owneradresse, Antwortmaske nur Identität, E-Mail-
   Verifikations-/Sperrstatus. Genau ein passendes, verifiziertes, nicht gesperrtes Konto.
3. Feste Dokumente `users/{ownUid}` und `users/{ownUid}/entitlements/ai` mit Feldmasken gelesen.
   Profil bestätigt dieselbe Adresse und Rolle `owner`. Beide Dokumente HTTP 200.
4. Drei Produkt-/Identitätskonfigurationen und die zwei Jahreskennungsfelder unter
   `appConfig/paymentMethods` maskiert gelesen: App-ID passend, beide Monatsprodukte vorhanden.
   Das beweist nicht die tatsächliche Apple-Produktverfügbarkeit.
5. Anschließend dieselbe Owneridentität erneut exakt aufgelöst und nur die eigene Subcollection
   `users/{ownUid}/entitlementEvents` abgefragt: `provider == app_store`, höchstens zehn Einträge,
   Feldprojektion nur Kauf-/Quell-/Produkt-/Umgebungsreferenzen. HTTP 200, **0 Einträge**, Grenze
   nicht erreicht. Kein Collection-Group-Scan, keine fremden User-/Kaufdokumente oder Authliste.

Es wurden zwei exakte Auth-Lookups, zwei eigene feste Firestoredokumente, ein festes öffentliches
Konfigurationsdokument und eine eigene begrenzte historische Query ausgeführt. Read-only-POSTs
für Authlookup und Query sind keine Konto-/Datenänderung. Die Suchantworten blieben im Prozess;
keine Adresse, UID, Transaktionsreferenz oder Belegpayload im Bericht.

## Befund

| Quelle | Befund |
| --- | --- |
| Ownerprofil | Kein `app_store`-Provider, keine Originaltransaktions- oder Transaktions-ID, keine bekannte Appleumgebung |
| Canonical-Abo | Kein `app_store`-Provider, keine Originaltransaktions-ID, keine Kaufreferenz, keine bekannte Appleumgebung, kein Apple-Proofmarker |
| Canonical-Ereignisreferenz | Eine Referenz vorhanden, aber ohne passenden Appleanker; nicht allein als Applekauf gewertet |
| Eigene historische Appleereignisse | 0 passende Dokumente |
| Eigener verifizierter Appleanker | **In den geprüften Quellen nicht vorhanden** |
| Einmaliger echter Status-Lesecheck | **BLOCKED_NO_OWN_VERIFIED_APPLE_ANCHOR**, 0 Apple-Statusrequests |

Keine globale Behauptung, der Owner habe nie einen App-Store-Kauf vorgenommen. Nicht eingebundene
Gerätebelege, andere eigene Appkonten oder nicht gespeicherte Sandboxkäufe wurden nicht gelesen.
Ownerrolle, freies/Team-Abo, eine fremde oder alte ungebundene Referenz und eine Produktkennung
sind kein verifizierter Transaktionsanker. Der lokale Sync überspringt Ownerkonten ausdrücklich;
eine Ownerfreigabe ist daher nicht automatisch ein Storekaufnachweis.

## Konsequenz und nächster sicherer Schritt

- Kein Secretpayload gelesen, kein JWT erzeugt, keine private P8-Datei gelesen, kein Apple-GET
  mit geratenem oder fremdem Anker. Die Ein-Anfrage-Freigabe nicht durch einen Ersatz-/401-/404-
  Versuch ohne gültiges Ziel verbraucht. Kein Umgebungsfallback oder automatischer Retry.
- Falls ein weiteres **eigenes**, bereits für Appletests verwendetes Appkonto existiert: dessen
  genaue Kontoidentität vom Owner bestätigen lassen und nur dieses Konto gezielt prüfen.
  Keine anderen Konten aus Team-/Kundenlisten auswählen. E-Mail ist als Identifikationshilfe
  ausreichend; keine Passwörter, JWTs, Belege oder Transaktions-IDs in Chat/Git anfordern.
- Falls kein solcher bestehender Beleg vorhanden ist: separaten kontrollierten Sandbox-Testkauf
  vorbereiten und eigens freigeben. Kein Productionkauf, keine neue Kontoanlage, Sandboxfreigabe,
  Installation, TestFlightänderung oder Umgehung der Ownerregel aus diesem Auftrag ableiten.
- Erst nach sicherem Nachweis von Anker, App-/Produkt-/Kontobindung und Umgebung den einmaligen
  Operator-Lesecheck gemäß [Vorbereitung](apple-runtime-access-2026-11-07.md#4-echte-apple-vorprüfung-ohne-deployment-vorbereiten)
  ausführen. Falls Sandbox nötig ist, den konkreten isolierten Umgebungsscope vorab bestätigen;
  das gespeicherte Production-Secret nicht still umschreiben.

Die [Freigabevorlage](apple-provider-readcheck.request.template.json) bleibt absichtlich leer.
Dieser Bericht hält die erteilte **bedingte** Freigabe und das blockierte Ergebnis fest, ohne
eine Vorlage als durchgeführten Run oder eine neue dauerhafte Ausführungsfreigabe umzudeuten.
Ein späterer Apple-Lesecheck ist weiterhin kein Runtime-IAM- oder vollständiger Kauf-/Restoretest.
37 vollständige Anbieterfälle bleiben **0 ausgeführt**.

## Unveränderte Grenzen und lokaler Abschluss

Keine IAM-/Secret-/Daten-/Budget-/Runtimeänderung; keine Servicekonto-Impersonation, Aktivierung,
Deployment, Installation, Gitcommit/-push, GitHub Actions oder Storeaktion. Keine funktionale
Suite, Emulatoren oder Builds ausgeführt. Nur lokale Dokumentation ergänzt.
`main`, Basis `78b2a29275e2a63de4ac06e35c7755ed6d644fd6`; umfangreiches bestehendes WIP erhalten.
Statische Rollout-/Shop-/JSON-/Link-/Whitespaceprüfungen erfolgreich; Vorbereitung weiterhin NO-GO.
Runtime-/Rules-/Projektfingerprint der 151 erfassten Dateien und Original-Build-10060-IPA/AAB
unverändert per SHA256 geprüft, Werte im JSON-Nachweis. Keine neue Liveinventur der Funktion,
Policy oder Secretversion aus der Ankersuche als solche ausgeben.
