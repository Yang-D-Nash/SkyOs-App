# KI-Abos: Preis-, Kontingent- und Finanzierungsprüfung

Folgeimplementierung am selben Tag: [getrennte Finanzierung und atomare Annahme](ai-funded-pools-atomic-admission-2026-11-06.md).
Die unten dokumentierten Live-Reads bleiben historische Momentaufnahme dieses Audits. Die zwei
getrennten Reservierungsschritte sind im lokalen Quellstand inzwischen zusammengeführt; eine
neue Default-off-Flag bereitet getrennte Betreiber-/Nettoerlöspools vor. Kein Live-Rollout oder
angeschlossener echter Nettoimport dadurch bewiesen.

Stand 06.11.2026. **Keine Verkaufs-/Preisfreigabe und keine Liveänderung.** Der Schema-2-Budgetvertrag ist lokal implementiert, nicht aktiviert. Dieser Folgecheck prüft seine tatsächlichen Voraussetzungen und wirtschaftlichen Grenzen. Kein Modellaufruf, Kauf, Deployment, Gitpush, Installation oder GitHub-Action-Lauf.

## Belastbare Quellen und deren Grenzen

1. Authentifizierter Firestore-Read am **06.11.2026, 17:28:47 UTC**, Projekt `skydown-a6add`. Vier feste Dokumentziele mit Feldmasken: Zahlungszuordnung, Runtimeguards, Paid-Policy und gemeinsamer Textbudget-Monatsdatensatz. Keine Nutzer, Prompts, Nachrichten, Belege, Secrets, Anfrage-Unterkollektionen oder Queryjobs gelesen. Die Abfragen können reguläre Firestore-Lesekosten verursachen; „nur lesend“ bedeutet nicht garantierte Kostenfreiheit.
2. Lokale aktuelle Reservierungs-/Routingquellen; daraus folgen Quellcodegrenzen, nicht automatisch der tatsächlich bereitgestellte Cloudstand.
3. Apple-Deutschland-Preise und Proceeds aus dem angemeldeten **historischen Check vom 25.10.2026**. Heute nicht erneut in App Store Connect bestätigt; der öffentliche App-Store-Abruf war mit dem verfügbaren Webzugang nicht möglich. Keine alten Werte als aktuelle Auszahlungen ausgeben.
4. Aktuell geprüfte offizielle Google-/Apple-Dokumentation. Modell-Standardpreise werden nicht mit Priority-/Batch-/Developer-API-Preisen vermischt.

Evidenz auf SSD: `/Volumes/SkyOS-Workspace/IDE/CI-2026-11-06/subscription-economics/` mit `readiness.log`, `apple-de-scenario.json` und `capacity-scenario.json`. Der Readinessleser protokolliert Quelle, Zeitpunkt und festen Umfang; alle zusätzlichen Zugriffe sind GETs, keine Konfigurationswrites.

## Was heute in Firebase steht

| Gegenstand | Bestätigter Befund |
| --- | --- |
| iOS Creator / Studio | Kennungen `com.skydown.ai.creator` / `com.skydown.ai.studio` hinterlegt |
| Android Creator / Studio | Beide Produktkennungen leer; daraus folgt keine bestätigte Google-Verkaufsbereitschaft |
| Jahresangebote | Sämtliche iOS-/Android-Jahreskennungen leer; keine Jahrespreise oder Rabatte bestätigen/erfinden |
| Stripe-Preise | Creator-/Studio-Price-IDs leer |
| Verkaufsschalter | `aiSubscriptions.enabled=true`; dieser Schalter beweist weder funktionsfähige Angebote auf jeder Plattform noch Kostenfreigabe |
| Bezahlter Kostenvertrag | `adminConfig/aiPaidPolicy` liefert **404**: kein Datensatz, nicht „Budget 0“ und keine aktive Schema-2-Policy |
| Gemeinsames Textbudget November | `aiTextRouteBudgets/2026-11` liefert **404**: keine Momentaufnahme; weder 0 € Rechnung noch erfolgreiche laufende Budgetdurchsetzung dadurch belegt |
| Runtime | Kostenguard an; `dailyBurnCapMicros=100000`; pro Konto/Tag Text 120, Bild 20, Agent 40; globale Tagesmengen 1500/180/350 |
| Agent | Primär-/Fallbackprovider `manus`; keine belastbare EUR-Kostenbasis im gelesenen Runtimeausschnitt |
| Marketingordnung | `planOrder=[free,pro,creator]`, obwohl die verknüpften bezahlten Backendpläne Creator/Studio heißen; verständliche Namen und Reihenfolge vor Verkauf abnehmen |

Ein fehlender Monatsdatensatz darf nicht als vorhandene Restkapazität oder Null-Istkosten dargestellt werden. Funktionsbereitstellung, aktueller Envflag und Modellbetrieb wurden in diesem Durchgang nicht geprüft.

## Zentraler Widerspruch: gemeinsamer 2-€-Pool und verkaufte Abos

Die lokale Textquelle reserviert 30.000 EUR-Mikro (= 0,03 €) pro angenommenem Modelllauf und höchstens 2.000.000 Mikro (= 2 €) pro UTC-Kalendermonat, **gemeinsam für alle Konten einschließlich Owner/Team**. `floor(2.000.000 / 30.000) = 66` angenommene Läufe, Restreservierung 0,02 €. Keine Aussage über Anzahl tatsächlicher Rechnungspositionen oder erfolgreich beantworteter Chats.

Dieser gemeinsame Guard greift im Textcallable zusätzlich zum individuellen Abovertrag. Er wird nicht mit Verkäufen vergrößert. Ein privates 1-€-/2,50-€-Kundenbudget allein kann ihn nicht umgehen. Schon ein Studio-Kunde mit dem unten vorgeschlagenen 75-Einheiten-Standardkontingent könnte nicht vollständig bedient werden; drei Creator-Kunden mit je 30 Einheiten ebenfalls nicht. Viele registrierte Nutzer erzeugen dagegen nicht automatisch Kosten, wenn sie nichts ausführen.

**Folgerung: Mit unverändertem gemeinsamen Pool keine neuen garantierten bezahlten Textmengen für viele Kunden versprechen.** Entweder bleibt das ein begrenzter Pilot ohne solche Leistungsversprechen, oder die kostenlose Betreiber-/Teambasis wird später ausdrücklich von einem nach real bestätigten Erlösen finanzierten Paid-Pool getrennt. Das wäre eine eigene Implementierungs-/Freigabeentscheidung: keine automatische Budgeterhöhung, keine Finanzierung aus geschätztem Bruttoumsatz, kein Entfernen der globalen Schutzlinie in diesem Check.

Zusätzlich laufen `authorizeAiUsage` und die gemeinsame Textreservierung in zwei getrennten Transaktionen. Stoppt der gemeinsame Pool nach erfolgreicher individueller Reservierung, können Abo-/Tagesreservierungen bereits belastet sein, obwohl noch kein Modell lief. Bestehende Reservierungen werden konservativ nicht automatisch freigegeben. Vor garantierten verkauften Mengen braucht dieser Fall einen gemeinsamen Annahmevertrag oder eine sicher korrelierte Kompensation/Erklärung, keinen pauschalen Zählerreset.

## Preisbasis und ausschließlich vorläufige Monatskalkulation

Die alten Apple-Zahlen werden als datierte Vergleichsbasis genutzt, nicht als heute bestätigter Storepreis. Nach Apples Standard-Abologik hängt der Erlös unter anderem von Steuern, bezahlter Laufzeit und Programmberechtigung ab; eine Small-Business-Einschreibung wird nicht angenommen. [Apple: Auto-renewable Subscriptions](https://developer.apple.com/app-store/subscriptions/).

| Monatlicher Plan | DE-Brutto, beobachtet 25.10. | angezeigte Year-1-Proceeds damals | vorgeschlagenes KI-Reservierungsbudget | angenommener übriger variabler Aufwand + Erstattungsreserve | kalkulatorischer Rest |
| --- | ---: | ---: | ---: | ---: | ---: |
| Creator | 4,99 € | 2,94 € | 1,00 € | 0,50 € + 0,25 € | 1,19 € |
| Studio | 9,99 € | 5,88 € | 2,50 € | 0,50 € + 0,25 € | 2,63 € |

Die drei Abzugswerte sind **unbestätigte Szenarioannahmen**, keine aktivierten Limits oder gemessenen Kosten. Der Rest ist Deckungsbeitrag vor Fixkosten, Arbeitszeit und Einkommensteuern, **kein Gewinn**. Angezeigte Proceeds wurden bereits nach Storeabzügen ermittelt; MwSt/Storegebühren nicht nochmals pauschal abziehen. Der 5-€-Betreiberwunsch ist keine zusätzliche Erlösquelle je Kunde.

Bei Google unterscheiden die aktuellen Hinweise nach Region/Installationszeitpunkt und Transaktionstyp; automatisch verlängerte Abos werden in den genannten eingeführten Regionen mit Service- plus Billinganteil beschrieben. Ohne reale Produkte und eigene Proceeds keine fremde Markt-/Programmquote als eigenen Nettoerlös festschreiben. [Google: Servicegebühren](https://support.google.com/googleplay/android-developer/answer/112622?hl=de).

## Kontingentvorschlag zur Entscheidung — nicht aktiv

Mit dem bestehenden Textreservierungssatz entsprechen 1,00 € höchstens 33, 2,50 € höchstens 83 Standard-Einheiten. Konservativer Vorschlag innerhalb dieser Budgets:

| Plan | Text-Einheiten pro Abo-Nutzungsmonat | reservierte Kosten bei vollständiger Standardnutzung | reine Advanced-Nutzung (Gewicht 2) | reine Pro-Nutzung (Gewicht 4) |
| --- | ---: | ---: | ---: | ---: |
| Creator | 30 | 0,90 € | 15 Anfragen | 7 Anfragen, 2 Einheiten übrig |
| Studio | 75 | 2,25 € | 37 Anfragen, 1 Einheit übrig | 18 Anfragen, 3 Einheiten übrig |

Das sind gewichtete Einheiten, nicht uneingeschränkt gleich viele Chats. Die lokale Einzelkostenberechnung kann bei anderen Routen höher reservieren; Zählweise und UI müssen übereinstimmen. Der separate gemeinsame Textpool zählt Modellläufe und bleibt unabhängig davon auf höchstens 66 begrenzt. **Daher sind auch diese Vorschläge derzeit nicht als lieferbare Kundenkontingente freigegeben.**

Kostenpflichtige Bilder, Manus-Agenten, Tools, externe Workflows und Fallbacks nicht in ein neues Paket rechnen, solange deren tatsächliche erlaubte Route, Kontext-/Ausgabegrenzen und Preise unbekannt sind. Keine bestehenden Kundenleistungen unter diesem Audit stillschweigend kürzen. Klassisches CRUD, FAQ und Nutzerchat sind keine verkauften Modellanfragen; ihre Firebase-/Betriebskosten trotzdem separat berücksichtigen.

## Verifizierter Texttarif, keine Rechnungsschätzung aus dem Bauch

Die offizielle Standardpreistabelle nennt für Gemini 3.5 Flash-Lite an Non-global-Endpunkten 0,33 USD pro Mio. Eingabe- und 2,75 USD pro Mio. Ausgabe-/Reasoningtokens. Die lokale EU-Textimplementierung entspricht dieser Modellfamilie, nicht einem neueren teureren Modell. [Google: aktuelle Modellpreise](https://cloud.google.com/model-garden/pricing).

Die vorhandene Reserve nutzt maximal 32.000 UTF-8-Promptbytes, 256 angenommene Overheadtokens und 1.024 Ausgabetokens für eine vorsichtige Oberrechnung: `(32.256 × 0,33 + 1.024 × 2,75) / 1.000.000 = 0,01346048 USD`. Mit explizitem Rechenpuffer von 2 EUR/USD sind das 0,02692096 EUR; reserviert werden 0,03 EUR. Das ist **kein aktueller Wechselkurs und kein tatsächlicher EUR-SKU-/Steuernachweis**. EUR-Rechnung, gegebenenfalls Anbietersteuern, wirklich gezählte Tokens und maximale Modell-/Toolausgaben bleiben abzugleichen. Kein Grounding, Bild, weiterer Kandidat oder automatischer Modellretry wird dadurch mitfinanziert.

## Nächste getrennte Freigabeschritte

1. Aktuelle eigene Apple-Preise/Proceeds, Gruppenrangfolge und tatsächlich zugesagte Leistungen bestätigen; alte Screenshots nicht zu Livepreisen erklären.
2. Gemeinsame kostenlose/Owner-Finanzierung versus bezahlte Finanzierung entscheiden und sichere gemeinsame Annahme/Reservierung umsetzen; Kostendeckel nicht einfach hochsetzen.
3. Erst danach konkrete monatliche Kundeneinheiten und Kosten-/Betriebsreserven genehmigen, Schema-2-Vertrag bewusst befüllen und nativ verständlich anzeigen. Free/Advanced/Pro versus Creator/Studio sprachlich trennen.
4. Google-Händler-/Produkt-/Preis- und Jahresangebote separat bestätigen. Jahresrabatt oder Jahreserlös wird nicht aus `Monat × 12` erfunden; keine Jahreskennung anlegen, bis das Angebot entschieden ist.
5. Erst nach tatsächlicher Store-/Refund-/Grace-/Restore-/Budgetabnahme gezielter Rollout. Keine Aktivierung in diesem Durchgang.

## Prüfung dieses Arbeitsschritts

Zwei Läufe des nur lesenden Konfigurationslesers: zuerst zwei, danach vier feste Dokumentziele. Keine Listenabfrage von Kunden oder Anfragehistorien. Die vorhandene lokale Szenariorechnung und eine lokale reine Kapazitätsrechnung ausgeführt; Syntaxprüfung des erweiterten Lesers, Betriebspolicy-Statik und `git diff --check` erfolgreich. **Keine neuen funktionalen Tests oder Emulatorläufe in diesem Audit**; die 148/34 Tests gehören zum vorangegangenen Implementierungsschritt. Nur Leser und Dokumentation geändert, keine Produktions-/Clientlogik. Lokal auf `main`, kein Commit/Push; Build 10060 nicht neu gebaut oder angefasst.
