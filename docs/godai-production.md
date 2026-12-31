# Godai · FreeLLMAPI für Free, Pro nur aus bestätigten Nettoerlösen

> **Historischer Serverpfad, nicht die Zielarchitektur.** Der [neue Godai-Einstieg](godai-local.md) arbeitet ausschließlich auf dem Gerät. Diese Anleitung dokumentiert den vorhandenen Cloud-Code, nicht einen Fallback oder eine Freigabe zur Aktivierung. Änderungen im Quellcode stellen ältere Installationen nicht um.

**Lokaler Stand, nicht aktiviert.** Die Einstellungen der laufenden Dienste bleiben unverändert.
Kein privates ChatGPT-Abo, keine neuen Schlüssel, keine neuen Storepreise. Das Ziel ist
eine getrennte Finanzierung der Textgenerierung, keine Garantie über die Gesamtrechnung.

| Auswahl | Tatsächlicher Weg | Grenze je 60 s / UTC-Tag / UTC-Monat | Geldreservierung |
|---|---|---|---|
| `free-model` | eigener FreeLLMAPI-Endpunkt, Modell `auto` | 2 / 10 (+5 optional) / 15 | 0 EUR |
| `pro-model` | [abgesicherter LiteLLM-Proxy](../ops/ai-gateway/production/README.md), ein interner Pro-Ersatz | 12 / 30 / 60 | mindestens 0,10 EUR je einfacher Einheit, höchstens 1,80 EUR pro Konto/UTC-Monat und nie mehr als der belegte verfügbare Anteil |

## Was passiert bei einer Nachricht?

1. Nur Firebase Functions lesen Anbieterschlüssel. Auth, App Check, Einwilligung, Zustand und
   Berechtigung des Kontos sowie eine stabile `requestId` sind Voraussetzung. Im Agent hat ein
   gültiger stabiler `idempotencyKey` Vorrang. Alte Clients ohne geeignete ID vor Umstellung prüfen.
2. [Modellwahl](../functions/src/ai/godai-policy.js): Ohne alle Pro-Schalter ist Free der Standard.
   Sind alle Schalter aktiv, wählen reguläre Konten weiterhin Free, aktive verifizierte Creator-
   und Studio-Abos standardmäßig Pro. Der Client kann den öffentlichen Alias über `model` wählen,
   aber weder die Freigabe erteilen noch interne Ersatzziele ansprechen. Auch Abonnenten dürfen
   explizit Free wählen. Dann gelten die Free-Limits. Die Zähler werden beim Wechsel nicht zurückgesetzt.
3. [Transaktion](../functions/src/ai/godai-admission.js): Tarif erneut aus dem servereigenen
   Dokument lesen. Tages-, Monats- und Minutenkontingent, bestehende Credits, Lebenszyklus und
   Wiederholungsschutz gelten für beide Wege. Free schreibt 0 EUR und greift weder auf Abo-
   noch auf Betreiberreserven zu. Fehlende oder unplausible Daten führen zur Ablehnung.
4. Pro benötigt zusätzlich eine bestätigte Abo-Periode, freigegebene Konditionen und genügend
   tatsächlich zugeordneten Nettoerlös in EUR. Monats-, Laufzeit- und Erlösreservierung zusammen
   mit den Nutzungszählern buchen. Bei fehlender Freigabe, fehlenden Belegen, zu kleinem oder
   eingefrorenem Guthaben kein kostenpflichtiger Versuch. Kein Wechsel auf Betreiberbudget.
   Kein stiller Wechsel des Anbieters auf Free nach einer Ablehnung. Free separat auswählen.
5. [Transport](../functions/src/ai/godai-gateway.js): Erst nach erfolgreicher Transaktion kann
   eine im Prozess gehaltene einmalige Freigabe das Modell für dieses Konto und diese Anfrage
   starten. Free sendet keine UID an FreeLLMAPI. Pro überträgt den UID-Hash für die Kostenzuordnung.
   Keine Wiederholung nach Timeout durch Functions. Nur der Pro-Proxy kann vor einer Teilantwort
   einmal innerhalb der Stufe ausweichen. Schließt der Stream ohne Endsignal, folgt eine
   Fehlermeldung. Keine automatische Rückbuchung nach potenziell abgerechneten Aufrufen.

Die Limits sind Obergrenzen. Die strengste Grenze gilt. 1,80 EUR reichen rechnerisch höchstens
für 18 einfache Pro-Reservierungen zu 0,10 EUR. Höhere Gewichtungen, Richtlinien und weniger
verfügbarer Nettoerlös begrenzen früher. Eine Reservierung ist keine gemessene Anbieterrechnung.
Das Backend hebt keine bestehenden Funktions- oder Rollenbeschränkungen auf.
Der [freiwillige Werbebonus](godai-reward.md) erhöht nur das Tageslimit und ist unabhängig
von einem Pro-Budget. Keine Anzeigenintegration im Client durch diese Änderung.

## Erlösnachweise und Betrieb

- Apple und Google: Die verifizierte Storetransaktion liefert die Laufzeit und den Bruttobeleg,
  allein aber kein Guthaben. Der private [Erlösabgleich](../functions/src/security/paid-ai-funding-recorder.js)
  bzw. eine überprüfte Apple-Sammelzuordnung muss ein verfügbares Guthaben mit passender bestätigter
  Belegbindung bereitstellen. Rückerstattungen oder geänderte Nachweise sperren weitere Pro-Nutzung
  nach dem Abgleich. Automatisierter Live-Import und Aktualität der Belege sind nicht abgenommen.
- Stripe: Ein gültiges Abo im Webhook ist kein kompatibler Nettoerlösnachweis. Pro bleibt bis
  zu einem geprüften Importweg gesperrt. Keine Erlöse über Clientfelder oder Bruttowerte simulieren.
- Vor der Umstellung nur geprüfte Schema-2-Tarife unter `adminConfig/aiPaidPolicy` verwenden.
  Pro braucht je erlaubter Funktion eine Preisroute mit `provider: litellm`, `model: pro-model`,
  passendem `kind` (text oder agent), positiven Kontingenten und geprüfter Mindestreserve.
  Ursprüngliche Vertragsstände nicht überschreiben. Bestehende Kundenverträge separat abgleichen.
- Nur Gratisanbieter in der eigenen FreeLLMAPI-Instanz konfigurieren; das Backend kann fremde
  Abrechnungseinstellungen nicht garantieren. Firebase, Hosting, Steuern, Providerpreise und
  Währungsrisiken separat überwachen. Der Anwendungsschutz ist kein harter Rechnungsdeckel.

## Konfiguration · keine Live-Änderung

| Ort | Variablen | Bedeutung |
|---|---|---|
| Functions | `GODAI_TEXT_MODE` | Fehlend oder `legacy`: Bestandsweg. `off`: Generierung sperren. `production`: getrennter Free-/Pro-Weg. Das alte Flag `ALLOW_PAID_AI_FALLBACK` öffnet keinen Textweg. |
| Functions, Free | `FREELLMAPI_BASE_URL`, `FREELLMAPI_API_KEY` | Eigene HTTPS-Basis mit optionalem /v1 und privater Schlüssel. Kein Pro-Proxy als Free-Ziel. |
| Functions, Pro | `GODAI_PROVIDER_SPEND_APPROVED`, `AI_PAID_POLICY_V1_ENABLED`, `AI_REVENUE_FUNDING_ENABLED` | Alle drei müssen ausdrücklich true sein. Betreiberbudget ist keine Voraussetzung und kein Ersatz. |
| Functions, Proxy | `AI_GATEWAY_BASE_URL`, `AI_GATEWAY_API_KEY` | Separater HTTPS-Endpunkt und eingeschränkter virtueller Schlüssel in Secret Manager, kein Master-Key. Vorhandene Secret-Bindungen vorerst erhalten. |
| Proxy | `LITELLM_MASTER_KEY`, `LITELLM_SALT_KEY`, `POSTGRES_PASSWORD` | Neue private Werte getrennt verwalten. Compose bildet `DATABASE_URL`. |
| Proxy, Pro | `SKYDOWN_TEXT_ENABLED`, `SKYDOWN_KEY_BUDGET_USD_30D`, `MISTRAL_API_KEY`, `GROQ_API_KEY` | Standard aus. Der virtuelle Schlüssel hat ein zusätzliches positives USD-Limit, kein zusätzliches Guthaben. |
| Optional, Functions | `GODAI_REWARDED_ENABLED`, `GODAI_REWARDED_AD_UNITS`, `GODAI_LOCAL_EDIT_ENABLED` | Standard aus. Siehe Werbebonus und Proxy-Anleitung. |
| Optional, beide | `GODAI_CLOUDFLARE_IMAGES_ENABLED`, `GODAI_CLOUDFLARE_FREE_CONFIRMED` | Bilder separat deaktiviert. Keinen bezahlten Bild-Fallback einrichten. |
| Optional, Proxy | `GODAI_LOCAL_TOKEN`, `CLOUDFLARE_API_KEY`, `CLOUDFLARE_ACCOUNT_ID` | Nur für ausdrücklich ausgewählte Bildwege. |

Notstopp Pro: Freigabe zurücknehmen, isolierten Pro-Proxy sperren, laufende Aufträge prüfen.
Für den Bestandsweg alte URL und Schlüssel zusammen wiederherstellen. Keine Belege oder Zähler löschen.

## Prüfgrenzen

Lokale Node-Tests unter `functions/test/godai-*.test.js` nutzen Speicheradapter, Testschlüssel
und simulierte Modellantworten. [Proxy-Prüfung](../ops/ai-gateway/production/check_routes.py)
mit synthetischem SDK. Noch offen: konkurrierende Firestore-Transaktionen, tatsächliche
LiteLLM-Laufzeit, Store-/Erlösimport, Client-Kompatibilität, Datenverarbeitung und Betreiberabnahme.
Keine Provider-, Deployment- oder Abrechnungsfreigabe durch lokale Tests.
