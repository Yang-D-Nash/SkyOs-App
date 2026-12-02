# Google Play RTDN — spätere Aktivierung, hier nicht ausgeführt

Diese Checkliste ist **Vorbereitung**, kein Auftrag zur Einrichtung. Keine der beschriebenen Cloud-/Play-/Deploymentaktionen wurde in diesem lokalen Durchgang ausgeführt. [Implementierung, Kosten und lokale Grenzen](../design/google-play-rtdn-preparation-2026-11-06.md).

## Vor einer Freigabe entscheiden

- Tatsächliches Firebase-/Cloudprojekt, Topicname, dediziertes Runtime-Dienstkonto und explizites API-Tageskontingent bestätigen. Keinen vorhandenen Billingbudget-Topic für Play mitbenutzen.
- Aktive/Legacy-Käufe inventarisieren und sichere UID-/Token-Zuordnung nachweisen. Nicht alle Nutzer scannen, keine E-Mail-/Namenszuordnung und keine selbst ausgedachten Belege.
- Den [lokal implementierten KI-Monats-/Jahresvertrag](../design/paid-ai-monthly-annual-contract-2026-11-06.md) mit echten genehmigten Produkt-/Netto-/Routenwerten und verständlicher Kundeninformation abnehmen. Ein `active`-Billingdatensatz allein öffnet den separaten Paid-AI-Kostenvertrag nicht.
- Verantwortlichen Owner und Review-/Wiederholungsweg festlegen. Budgetgrenze oder drei fehlgeschlagene Versuche können einen Kauf zur manuellen Prüfung stellen; das muss innerhalb der jeweiligen Google-Fristen bearbeitet werden können. Keine Zusage „läuft garantiert ohne Betreuung“.
- Log-/Prüfdatenspeicherung und Überwachung planen. Kostenalarme sind Warnungen, kein garantierter Abschaltbetrag. Neue Ressourcen und damit mögliche verbrauchsabhängige Kosten benötigen getrennte Zustimmung.

## Später zunächst nur lesend kontrollieren

1. App-Paket `com.nash.skyos` im gewählten Play-Projekt und Google-Publisher-API-Berechtigungen prüfen.
2. Vorhandene Topics, Publisher-IAM, Eventarc-/Pub/Sub-Verknüpfungen und tatsächliche Runtime-Identität kontrollieren. Diese Daten wurden hier nicht aus einem Liveprojekt gelesen.
3. Vorhandene Kosten-/Budget-/Aufbewahrungsregeln und eventuelle schon eingerichtete RTDN-Konfiguration vergleichen, bevor etwas neu angelegt wird.
4. Sicherstellen, dass keine fremden oder öffentlichen Publisher (`allUsers`/`allAuthenticatedUsers`) auf den Topic schreiben dürfen. Eine CloudEvent-Quellenzeichenfolge ersetzt keine IAM-Absicherung.

## Nur nach gesonderter Zustimmung vorbereitete Änderungen durchführen

1. Dediziertes Dienstkonto mit den tatsächlich benötigten Firestore- und Play-API-Rechten einrichten. Kein heruntergeladener JSON-Schlüssel erforderlich; vorgesehen ist die Runtime-Identität/ADC. Datenbank-Adminzugriffe sind kein durch Client-Rules beschränkter Endnutzerzugriff.
2. Eigenen Topic und die benötigten Trigger-/Eventarc-Rechte konfigurieren. Laut Google benötigt `google-play-developer-notifications@system.gserviceaccount.com` Publisherrechte auf dem zugehörigen Topic. Andere Publisher nur nach ausdrücklicher Begründung.
3. Google Play Console auf diesen Topic konfigurieren, Subscription-Notifications auswählen und die echten Lese-/Bestätigungsrechte für `subscriptionsv2.get` und `subscriptions.acknowledge` sowie für den optionalen KI-Finanzierungsnachweis `orders.get` prüfen. Firebase-Zugang beweist diese Play-Rechte nicht.
4. Den vorbereiteten Export bewusst aktivieren. Folgende Schlüsselnamen sind **nicht gesetzt**, sondern erst später mit geprüften Werten zu versorgen:

```text
SKYOS_ENABLE_PLAY_RTDN=true
SKYOS_PLAY_RTDN_PROJECT=<geprüftes Projekt>
SKYOS_PLAY_RTDN_TOPIC=<eigener Play-Topic>
SKYOS_PLAY_RTDN_SERVICE_ACCOUNT=<eigenes Runtime-Dienstkonto>
SKYOS_PLAY_RTDN_DAILY_API_LIMIT=<bestätigtes Kontingent zwischen 4 und 300>
```

5. Nur die abgestimmten Backend-/Rules-Ziele ausrollen: vorbereiteter RTDN-Worker, gemeinsame Konto-/Admission-/native Sync-Verträge und benötigte private Regeln. Kein pauschales Komplettdeployment unter dieser Checkliste und keine Storeveröffentlichung. Legacy-Verträglichkeit und Rollback vorher prüfen.
6. Bisherige 10060-Storepakete nicht ersetzen. Sie enthalten die neuen Client-/Kontobindungsverträge nicht vollständig; ein Serverrollout ist keine automatische Appmigration.

## Abnahme vor tatsächlichem Zahlungsbetrieb

- Play-Testnachricht erreicht den richtigen Trigger; es gibt dabei keinen Kundenwrite. Das allein beweist keine Kaufverifikation.
- Echte Sandbox-/Lizenztestkäufe mit geschlossener App: Zahlung, APIverifizierte Kontobindung, ACK, Profil/Canonical/Admission, danach erneutes Appöffnen.
- Pending ohne Freigabe; späterer Abschluss ohne Doppelwirkung. Gekündigte Restlaufzeit, Hold/Grace/Expiry und fremde/gelöschte Konten prüfen.
- Doppelte/verspätete Meldung und gleichzeitiger nativer Restore: keine zweite kaufbezogene Freigabe und kein Zurückschreiben älterer Daten.
- Fehlerrechte, ausgefallene API/Datenbank und ausgeschöpftes Kontingent: Prüfliste sichtbar, festgelegter sicherer Wiederholungsweg funktionsfähig, keine Tickets mit rohen Tokens in Logs/Chats teilen.
- ACK-Fristen, erwartete Ereignismenge, Plattformretry-/Backlog-Verhalten und tatsächliche Kosten kontrollieren. Eine API-Aufrufreservierung ist weder eine Rechnung noch ein globaler Firebase-Eurodeckel.
- KI-Perioden-/Kostenvertrag separat erfolgreich prüfen, bevor ein bezahltes KI-Angebot als nutzbar freigegeben wird.

## Betrieb / Rücknahme

Die Exportflag ist kein Live-Owner-Schalter. Bereits existierende Trigger/Topics/Abos verschwinden oder stoppen nicht allein durch Ändern einer Textdatei. Eine spätere Pause/Rücknahme muss Backlog, offene Käufe, Google-Bestätigungen und Supportfälle erhalten und braucht eine gezielte Betriebsänderung. Keine privaten Journale oder Finanzreferenzen pauschal löschen. Ein Rückbau kündigt kein Kundenabo.

## Aktuelle Primärquellen

- [Google: RTDN-Referenz und erforderliche anschließende API-Abfrage](https://developer.android.com/google/play/billing/rtdn-reference)
- [Google: Einrichtung von Play-Billing und Pub/Sub-Publisherrechten](https://developer.android.com/google/play/billing/getting-ready)
- [Google: Subscription Lifecycle, Kontozuordnung und Bestätigung](https://developer.android.com/google/play/billing/lifecycle/subscriptions)
- [Google Publisher API: SubscriptionPurchaseV2-Zustände und Account-Identifier](https://developers.google.com/android-publisher/api-ref/rest/v3/purchases.subscriptionsv2)
- [Firebase: Pub/Sub-Triggers](https://firebase.google.com/docs/functions/pubsub-events)
- [Google Cloud: Authentisierung von Pub/Sub-Zustellungen](https://docs.cloud.google.com/pubsub/docs/authenticate-push-subscriptions)
