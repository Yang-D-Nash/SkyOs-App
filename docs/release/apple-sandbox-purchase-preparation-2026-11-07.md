# Kontrollierter Apple-Sandbox-Testkauf — Vorbereitung, nicht gestartet

**Späterer Nachfolger:** Der [isolierte Client ist inzwischen lokal implementiert/kompiliert](apple-sandbox-client-2026-11-07.md),
aber weiter gesperrt, nicht ausgeführt oder installiert. Die folgenden Angaben „noch nicht umgesetzt“
beschreiben diesen früheren Vorbereitungsstand; kein Kauf oder echter Beleg daraus abgeleitet.

Stand 07.11.2026, Europe/Berlin. [Redigierter Befund](apple-sandbox-purchase-preparation-2026-11-07.json),
[leere Ausführungsfreigabe](apple-sandbox-purchase.request.template.json).
Nachfolger der [eigenen Ankersuche](apple-owner-anchor-check-2026-11-07.md).

**Auftragsgrenze:** Testweg vorbereiten, keine echte Zahlung, Aktivierung, Bereitstellung,
Installation, Kontoanlage, Gitaktion oder Änderung von Build 10060. Kein Testkauf ausgeführt.
Der Plan ist vorbereitet, der isolierte Testclient noch nicht implementiert oder abgenommen.

## 1. Ziel und kleinster geeigneter Umfang

Zunächst **ein echter Apple-signierter Sandboxbeleg**, damit ein passender eigener Anker für
den späteren einmaligen Status-Lesecheck vorhanden ist. Kein finanziertes KI-Guthaben, keine
Freischaltung in Produktion und keine End-to-End-Kaufabnahme aus dieser Beleggewinnung ableiten.

Vorgeschlagener erster Test: `com.skydown.ai.creator`, Monatsabo, Storefront Deutschland,
höchstens ein ausdrücklich bestätigter Kaufversuch. Produkt/Region sind Planung, keine
Konfigurationsänderung. Jahres-, Upgrade-, Refund- und Wiederholungstests bleiben außerhalb.

Apple-Sandbox verarbeitet keine realen Zahlungen. Firebase, Funktionen, Datenänderungen und
KI werden dadurch aber **nicht automatisch isoliert**. Kostenloser Sandboxkauf ist kein
garantierter kostenloser Gesamtbetrieb.
[Apple Sandboxübersicht](https://developer.apple.com/help/app-store-connect/test-in-app-purchases/overview-of-testing-in-sandbox/).

## 2. Frisch geprüft — ohne Speichern oder Kontoänderung

| Gegenstand | Tatsächlicher Befund |
| --- | --- |
| App Store Connect | Angemeldete Zielapp Skydown x 22 / `6761268946` lesend geöffnet |
| TestFlight | Version 1.0.8, Build 10060, `Ready to Submit`, `Expires in 88 days`, interne Gruppe Main sichtbar |
| Monatsprodukte | `com.skydown.ai.creator` und `com.skydown.ai.studio`, je `1 month`, beide `Approved` |
| Abo-Gruppe | `22kydwn AI Memberships`, ID `22098231`; Gruppenansicht außerdem `Prepare for Submission` |
| Reihenfolge | Creator Level 1, Studio Level 2; beabsichtigte Leistungs-/Upgradehierarchie separat klären, nichts umsortiert |
| Sandboxkontenansicht | Navigation versucht, aber keine belastbare Testeransicht gerendert; **Bestand unbekannt**, nicht als „0 Testkonten“ ausgegeben |
| Kauf-Freigabe-Endpunkt | Frischer GET `aiSubscriptionPurchaseGate`: HTTP **404**, keine Function aufgerufen |
| iOS-Sync | HTTP 200 / `ACTIVE`, Node 22, letzte Änderung weiterhin `2026-10-13T20:34:24.660509937Z`, keine neue Secretbindung |

Die Distributionnavigation zeigte außerdem 1.0.8 `Pending Developer Release`; das ist nur ein
sichtbarer momentaner Storezustand. Keine Freigabe-/Review-/Publish-/Gruppenschaltfläche betätigt.
Buildverfügbarkeit und Produktanzeige sind **kein** erfolgreicher StoreKit-Produktabruf auf einem
Testgerät; vor dem späteren Versuch erneut prüfen. Vorhandene 10060-Binaries enthalten nicht
nachweislich den aktuellen lokalen WIP. Kein TestFlightbuild ersetzt Isolation oder Serverabnahme.

## 3. Drei Identitäten auseinanderhalten

| Identität | Zweck / noch erforderliche Vorbereitung |
| --- | --- |
| Apple-Sandboxkonto | Eigener kontrollierter Apple-Testkäufer aus demselben Developerteam. Noch keine Adresse festgelegt und kein Konto angelegt. Neue, bisher nicht als Apple Account verwendete Adresse bestätigen; Passwort nur im Passwortmanager, nicht Chat/Git. |
| Eigenes App-Testkonto | Für einen späteren vollständigen Appflow normales Testkonto in einer isolierten Firebase-Testumgebung, nicht Owner/Admin und kein fremder Kunde. Noch keine Auth-/Profilanlage. Testadresse, Einwilligungen und gewünschte isolierte Umgebung separat festlegen. |
| Apple-Serveridentität | Bereits eingerichtetes `skyos-apple-status`; noch keiner Funktion zugewiesen. Kein Applekäufer und kein Appnutzer. Keine Impersonation oder neue Token-Creator-Rechte für diesen Versuch. |

Apple beschreibt Sandboxkonten als reine Testkonten; bestehende persönliche Apple-Accounts sind
dafür nicht umzubenennen oder zu verwenden. Testeranlage ist später ein eigener autorisierter
Schritt. Eine Test-E-Mail nicht automatisch aus Teamadressen oder bestehenden Nutzern auswählen.
[Apple: Sandboxkonto anlegen](https://developer.apple.com/help/app-store-connect/test-in-app-purchases/create-a-sandbox-apple-account).

Für den ersten **isolierten Belegtest** muss kein produktives Firebasekonto angelegt werden:
Der Testclient kann mit einer festgehaltenen eigenen lokalen Testidentität und ihrem erwarteten
`appAccountToken` arbeiten, ohne sie als echtes Firebase-Login auszugeben. Die eigentliche App-
Authentifizierung/Kontobindung bleibt dann ausdrücklich **nicht** End-to-End geprüft. Einen so
gewonnenen Anker nicht still einem Produktionsnutzer zuordnen.

## 4. Warum der normale App-Kaufbutton jetzt kein sicherer Testweg ist

Aktueller Quellpfad `NativeAISubscriptionStore.purchase`:

1. Nur `user`/`subadmin` kaufberechtigt; Owner/Admin nicht zu Testzwecken umstufen.
2. Bestehende Belege/Kontokontext und Produktzuordnung prüfen.
3. `admission.reserve` ruft **vor** `Product.purchase` den Firebase-Endpunkt auf.
4. Nach verifiziertem StoreKit-Erfolg `syncSignedTransactions` und Recovery; erst nach passendem
   Serverstatus wird die Transaktion abgeschlossen.

Der Standardadapter `FirebaseMembershipPurchaseAdmission` verwendet Functions `us-central1`,
keine hier belegte Testumgebung. Der neue Gate-Endpunkt fehlt live, der neue Statusreader ist
ungebunden und sein Produktionsvertrag deaktiviert. Produktivroot verweigert Sandbox standardmäßig.
**Kein unsicherer Legacy-Fallback**, kein globales Sandboxflag und keine manuelle Abo-Freischaltung
als Abkürzung. Für den alten Build 10060 wird dieser aktuelle Quellvertrag nicht ungeprüft behauptet.

## 5. Empfohlener Testweg in getrennten Phasen

### Phase A — Beleg gewinnen, ohne Firebase

Vor einer Durchführung einen getrennten StoreKit-Testclient erstellen und lokal abnehmen:

- Developmentsigniert, passendes Developerteam und Bundle `com.skydown.ios`; lokales Teamziel
  `F3BNLG6L7P`, tatsächliche Signierung und Provisioning vor Installation prüfen. Nicht den
  produktiven App-Target oder die bestehenden 10060-Artefakte umbauen.
- Keine Firebase-/Genkit-/Functions-/Analyticsintegration und kein Laden des produktiven Roots.
  Nur feste StoreKit-Produktkennung, eigene lokale Testidentität und passender deterministischer
  Kontotoken aus dem bestehenden Vertrag. Kein UID-/Rollen-/Preis-/Environmentoverride aus URLs.
- Kauf zunächst gesperrt. Nach separater Freigabe vor Kauf die tatsächliche Sandboxumgebung
  und Testkontozuordnung verifizieren; Production oder lokales Xcode-StoreKit nicht als echte
  Apple-Sandbox durchlassen. Fehlt ein belastbarer Vorabnachweis, abbrechen.
- Genau ein bewusster Bedienerkauf. Echtes StoreKit-`verified` plus Sandboxumgebung, Bundle,
  Produkt und erwarteten `appAccountToken` prüfen. Erfolg/Abbruch/Pending/Unverified klar trennen.
- Verifizierten JWS nur geschützt lokal, backupausgeschlossen und ohne Logs/Clipboard/Share-Link
  sichern; keine Rohbelege in Chat/Git. Dann kontrolliert abschließen und keine weitere Bestellung
  wegen Timeout oder unklarem Ausgang. Bei Pending nicht erneut kaufen.
- Nach Sicherung des Ankers Testverlängerung kontrolliert beenden. Kaufhistorie nicht löschen,
  solange der Lesecheck diesen Beleg benötigt. Automatische Sandboxerneuerungen als eigene
  Storeereignisse dokumentieren, nicht mit Benutzerkaufversuchen verwechseln.

Dieser Client existiert **noch nicht**. Appinstallation und mögliche Ersetzung einer gleichnamigen
App auf einem Testgerät sind jetzt ausgeschlossen; später vorzugsweise eigenes Testgerät und
vorheriger Datenerhalt. Keine Developer-Mode-/Geräte-/Medienkontoänderung vorgenommen.

Eine TestFlight-App nutzt laut Apple ebenfalls Sandbox für In-App-Käufe. Das allein verhindert
aber nicht Firebasewrites aus unserer App. TestFlight ist daher nur eine spätere Alternative bei
belegter Backendisolation, nicht der jetzt freigegebene Kaufweg. Sandboxsteuerung kann einen
separaten Medienkonto-Login erfordern und Zugriff auf gekaufte Medien beeinflussen; nicht pauschal
aus dem persönlichen iCloudkonto abmelden oder ein gemeinsames Alltagsgerät umkonfigurieren.
[Apple: Development-/TestFlight-Sandbox und Gerätehinweise](https://developer.apple.com/documentation/storekit/testing-in-app-purchases-with-sandbox).

Lokale `.storekit`-Simulation eignet sich für Zustands-/UItests, erzeugt aber nicht den hier
benötigten echten Apple-Serverbeleg. Eine Sandboxkontoanlage oder ein Server-API-Key kann allein
keinen StoreKit-Kauf im Namen des Benutzers ausführen.

### Phase B — Einmaliger isolierter Apple-Status-Lesecheck

Erst bei vorhandenem, sicher verifiziertem eigenen Sandboxanker: [separate Prüfvorlage](apple-provider-readcheck.request.template.json)
außerhalb des Repositorys mit genehmigten privaten Eingabereferenzen verwenden. Genau ein Secretread
und ein GET mit 12 Sekunden Gesamtgrenze, keine Redirects/Retry-/Environmentfallbacks. Sandboxscope
und nur flüchtige Prüfkonfiguration ausdrücklich genehmigen; Production-Cloudsecret nicht ändern.
Produktionsparser, echte JWS-Verifikation und Testkontotoken prüfen, keine Businesswrites.
Das beweist weder den neuen Cloud-Serviceaccount noch einen vollständigen Appkauf.

### Phase C — Vollständiger App-/Serverkauf separat

Isoliertes Firebaseziel und eigenes App-Testkonto, passende Kauf-/Recoveryendpunkte, App Check,
Sink-/KI-/POD-Sperren, Umgebungspolitik, Runtime-/Kosten-/Datenabnahme und separaten Rollout
genehmigen. Erst dann [APPLE-01 bis APPLE-07](payment-provider-acceptance-2026-11-06.md) durchführen.
Aktuell weiterhin 37 vollständige Anbieterfälle vorbereitet, **0 ausgeführt**.

## 6. Gefundener unsicherer Altweg — nicht verwenden

`functions/scripts/bootstrap-apple-reviewer.mjs` enthält ein festes Passwort-Fallback im Klartext,
auch in `HEAD`, und kann globale Runtimefreigaben öffnen sowie ein Profil ohne Feldmaske ersetzen.
Nicht ausführen, nicht als eigenes Sandboxkonto wiederverwenden und keine Werte in neue Berichte
kopieren. Das betreffende Passwort als potenziell offengelegt behandeln und vor Wiederverwendung
des Kontos gezielt rotieren; Quell-/Historybereinigung allein wäre kein Passwortwechsel.
Konto-/Passwort-/Runtimeänderungen sind hier nicht freigegeben und wurden nicht vorgenommen.
Skript unverändert belassen, Fingerprint im redigierten Nachweis. Dieser Fund bleibt ein separater
Sicherheits-/Hygienepunkt, kein angeblich bereits behobenes Problem.

## 7. Nächste Freigaben und Abschluss

Jetzt fertig: nachvollziehbarer Test-/Konten-/Belegschutzplan und frische lesende Produkt-/Build-/
Endpointbefunde. Noch festzulegen: eigene unbenutzte Testadresse, sicherer Passwortmanager,
Testgerät/-identität und Erlaubnis zur isolierten Clientumsetzung/Abnahme; Kontoanlage und späterer
Kauf jeweils ausdrücklich freigeben. **Kein ausführbarer Kaufstart unter dem aktuellen Auftrag.**

Nur Dokumentation ergänzt. Keine Cloud-/IAM-/Secret-/Konten-/Preisänderung, kein Kauf, Belegread,
Modellaufruf oder Serverrollout. Keine Installation, Builds, funktionalen/Emulatortests, Gitcommit,
Push, Actions oder Storefreigabe. Statische Rollout-/Shop-/JSON-/Link-/Whitespaceprüfung erfolgreich;
`main`, Basis `78b2a29275e2a63de4ac06e35c7755ed6d644fd6`, Runtimefingerprint der 151 Dateien und
Original-10060-IPA/AAB unverändert (SHA256 im JSON). Bestehendes WIP erhalten, Gesamtstand NO-GO.
