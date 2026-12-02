# KI-Abos: tatsächliche Preise, wirtschaftliche Grenzen und Freigabeplan

Aktueller Folgecheck 06.11.2026: [Preis-/Kontingent-/Finanzierungsprüfung](design/ai-subscription-economics-review-2026-11-06.md).
Die Preis-/Proceedswerte unten bleiben Beobachtungen vom 25.10., nicht heute erneut bestätigte Storepreise.
Der neue Check bestätigt fehlende Paid-Policy und Android-/Jahreskennungen in Firebase sowie den Konflikt
zwischen Kundenkontingenten und gemeinsamem 2-€-Textpool. Kein Live-Rollout.

Stand 25.10.2026. Nur lesende Konsolen-/Konfigurationsprüfung und lokale Kalkulationsvorbereitung. Keine Preisänderung, kein neuer Storeartikel, Händlervertrag oder Billingexport, keine Cloudbereitstellung und kein Modellaufruf.

## Bestätigte Store-/Livekonfiguration

| Technischer Plan | Apple-Produkt | DE Kundenpreis/Monat | angezeigter Year-1-Erlös | angezeigter Year-2-Erlös |
| --- | --- | ---: | ---: | ---: |
| creator | com.skydown.ai.creator | 4,99 EUR | 2,94 EUR | 3,56 EUR |
| studio | com.skydown.ai.studio | 9,99 EUR | 5,88 EUR | 7,14 EUR |

Quelle: angemeldete App Store Connect Preisübersichten beider Produkte, Länderzeile Germany (EUR); Spalten ausdrücklich PRICE / YEAR 1 PROCEEDS / YEAR 2 PROCEEDS. Beide Produkte auf der Gruppenübersicht Approved, Laufzeit ein Monat. Preisübersichten sind kein Beleg konkreter Auszahlungen oder einer bestätigten Small-Business-Einschreibung. Gebühren/Steuern nicht noch einmal von den bereits ausgewiesenen Proceeds abziehen. Keine EUR/USD-Beträge ungeprüft verrechnen.

Apple-Gruppe `22kydwn AI Memberships`: Creator auf Level 1, Studio auf Level 2. Apple sortiert höchsten Leistungsumfang zuerst; falls Studio tatsächlich die größere Leistung verkauft, ist die Rangfolge fachlich verkehrt. Nicht ohne Prüfung bestehender Upgrade-/Downgradebeziehungen ändern.

Google Play: Abo-Seite gesperrt mit Hinweis, zuerst ein Google-Payments-Händlerkonto einzurichten. Keine Google-Preise/Aboartikel bestätigt. Händler-/Steuer-/Auszahlungsdaten muss der Betreiber verifizieren; nicht aus anderen Konten kopieren.

`appConfig/paymentMethods.aiSubscriptions`: enabled=true; beide iOS-Produkt-IDs passend eingetragen; Apple-App-ID 6761268946. Android-Produkt-IDs, Stripe-Price-IDs und alle Jahresprodukt-IDs leer. Der Schalter bedeutet nicht, dass sämtliche Plattformen verkaufsbereit sind. Kein neues Produkt und keine Jahresrabatte erfinden.

Native iOS-Preisanzeige nutzt StoreKit displayPrice; Preise deshalb nicht zusätzlich in Firebase/Apptext hartkodieren. Native Billing-Implementierungen existieren inzwischen auf beiden Plattformen; die Mai-Dokumentation mit „noch nicht implementiert“ ist historisch. Namen sind teilweise Marketing-Aliase (Android creator → Pro); technische Plan-IDs und öffentliche Leistungsnamen vor neuen Copyänderungen bewusst abgleichen.

## Kritische Mengen-/Kostenbefunde

- Rollenstandard Creator: 120 Text, 20 Visual, 70 Agent **pro Tag**, nicht pro Monat; Studio 240/40/140.
- Live `adminConfig/aiRuntime`: costGuardEnabled=true, hardDailyCaps Text 120 / Visual 20 / Agent 40. Damit sind beide bezahlten Pläne bei aktivem Guard in diesen Mengen teilweise gleich begrenzt; ein teurerer Tarif darf keine tatsächlich weggekappten Mehrmengen versprechen.
- Nur als Größenordnung: 20 Bilder täglich entsprechen in 31 Tagen 620 Bildanfragen. Ein günstiger Monatsverkaufspreis begrenzt diese Providerkosten nicht. Kosten je Bild hängen vom tatsächlich eingesetzten Provider/Modell/Auflösung ab; keine alte Developer-API-Preiszahl als aktuellen Vertex-Tarif ausgeben.
- Agentprovider und Fallbackprovider laut privater Livekonfiguration beide Manus. Die Standard-Creator-Routingliste enthält hingegen google_vertex/grok, nicht Manus. Vollständige effektive Pfadauflösung ist vor Leistungszusage zu prüfen. Manus-/Workflowkosten sind nicht belastbar eingepreist.
- Das vorhandene 15-EUR-Ownerbudget reserviert nur geschätzte Owner-KI-Kosten; es ist kein Monatsbudget für zahlende Kunden und kein globaler Rechnungsdeckel.
- Eine vollständige verbrauchsabhängige Monatsbudgetreservierung je Kundenabo ist damit nicht nachgewiesen. Globale Tagesgrenzen sind kein wirtschaftlicher Abovertrag und können Nutzer gegenseitig blockieren.

## Modellverfügbarkeit als Freigabeblocker

Quelltext-Voreinstellung: Text `gemini-2.5-flash-lite`; Bildfallback `imagen-3.0-generate-002`. Die am 25.10. gelesene aktuelle Google-Cloud-Lebenszyklustabelle nennt für erstgenanntes Modell Retirement 20.10.2026 und für den Imagen-Fallback 30.06.2026. Die ältere Release-Notiz nannte noch 16.10.; die aktuelle Tabelle ist maßgeblich. Das ist ein **Befund zur Voreinstellung**, kein durch einen echten Modellaufruf bestätigter Ausfall des gesamten Livepfads. Prompt-/Laufzeitoverrides und regionale Verfügbarkeit zusätzlich prüfen.

Vertex `gemini-2.5-flash-image` steht in derselben Tabelle mit Retirement 15.03.2027. Nicht mit dem davon abweichenden Developer-API-Abschaltdatum verwechseln. Keine automatische Modellmigration nur anhand neuer Namen; Preis, Kontext-/Outputgrenzen, Region, SDK, Safety und Kostenreservierung müssen mit migrieren. Kein kostenpflichtiger Probelauf ausgeführt.

## Vorläufiger Produktvorschlag — nicht live umgesetzt

Vorhandene 4,99/9,99-EUR-Preise zunächst nicht erhöhen oder zusätzliche Abos erzeugen. Zuerst ein passendes **Kontingent je bezahltem Abrechnungszeitraum** kalkulieren und serverseitig reservieren. Tagesgrenzen bleiben ergänzender Missbrauchsschutz. Keine „unlimited“-Behauptung, keine Agent-/externen Workflowleistungen mit unbekannten Kosten verkaufen.

Reines Budget-Rechenbeispiel in EUR, keine tatsächlichen Kostennachweise:

| Plan | Year-1-Erlös aus Storetabelle | vorgeschlagenes Providerbudget | angenommene sonstige variable Kosten | angenommene Erstattungsreserve | Rest vor Fixkosten/Einkommensteuern |
| --- | ---: | ---: | ---: | ---: | ---: |
| Creator | 2,94 | 1,00 | 0,50 | 0,25 | 1,19 |
| Studio | 5,88 | 2,50 | 0,50 | 0,25 | 2,63 |

Diese drei Kostenannahmen sind **Vorschläge**, keine Marktpreise/Istwerte und keine bereits erzwungenen Limits. Angemessene Kundenkontingente erst aus bestätigten Providerpreisen, EUR-Umrechnung samt Reserve, maximalem Kontext/Output, Bildauflösung/-anzahl und Tool-/Retrygrenzen ableiten. Verbraucht ein Vorgang mehr als reserviert, ist ein pauschaler Requestzähler kein Kostenschutz. Fixkosten, Supportzeit und Steuern auf Einkommen/Gewinn sind im Rest noch nicht abgezogen; nicht als Gewinn ausgeben.

Reproduzierbare lokale Rechnung:

`node scripts/plan_ai_subscription_economics.mjs --creator-provider-budget-cents=100 --studio-provider-budget-cents=250 --other-variable-cents=50 --refund-reserve-cents=25`

Ohne vollständige Kostenannahmen zeigt das Skript keinen berechneten Rest statt fehlende Kosten als null anzunehmen. Kein Nutzer-/Providerkontakt, keine Modell-/Storeanfrage und keine Quotaänderung durch dieses Skript.

## Reihenfolge vor Verkaufsfreigabe / neuer Preisentscheidung

1. Tatsächlich aktive Text-/Visual-/Agentpfade samt Region und aktueller Modelle inventarisieren; veraltete Defaults und nicht kalkulierte Fallbacks ersetzen bzw. gezielt sperren, ohne unbemerkt bestehende Abonnenten umzustellen.
2. Preis-/Währungsbasis und höchstens zulässige variable Kosten pro Abo bestätigen. Vor jeder bezahlten Ausführung atomare Reservierung je Konto/Abrechnungsperiode, Idempotenz, Obergrenzen und anschließender Abgleich; externe Calls erst nach Genehmigung. Monatsende/Planwechsel/Restore/mehrere Geräte/Erstattung behandeln.
3. Konkrete enthaltene Mengen und Funktionen formulieren. Gratis-FAQ/Nutzerchat/klassisches CRUD von kostenpflichtiger KI trennen; keine pauschale Datenlöschung nach Aboende.
4. Apple-Rangfolge, Marketingnamen und native Leistungsanzeige angleichen. Bestandsschutz und Vertragsfolgen separat abnehmen. Keine Storepreise ohne Ownerentscheidung ändern.
5. Google-Händlerkonto durch Betreiber verifizieren; anschließend Produkt-/Basisplan-IDs und Preise passend vorbereiten. Nicht als Voraussetzung zum kostenlosen App-Test darstellen.
6. Vollständige Kauf-/Restore-/Verlängerungs-/Widerruf-/Ablaufabnahme vor Freigabe. Bisher keine funktionalen Testsuites oder Käufe ausgeführt (Betreiberworkflow). Anschließend gezielte Backend-/App-/Storeauslieferung als eigene Schritte.

## Quellen

- [Apple: Aboerlöse, Steuern und Rangfolge](https://developer.apple.com/app-store/subscriptions/)
- [Google Play: Service Fees](https://support.google.com/googleplay/android-developer/answer/112622) — Markt/Programm prüfen; nicht pauschal jede Zahlung mit derselben Gebührenquote berechnen.
- [Google Cloud: aktuelle Modelllebenszyklen](https://docs.cloud.google.com/vertex-ai/generative-ai/docs/learn/model-versions)
- [Google Cloud: aktuelle Providerpreise](https://cloud.google.com/gemini-enterprise-agent-platform/generative-ai/pricing)
