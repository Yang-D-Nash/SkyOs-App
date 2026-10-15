# PODpartner-Direktanbindung: Nachweise vor Implementierung

Stand: 15. Oktober 2026. Öffentliche offizielle Hilfeseiten recherchiert; keine authentifizierte Kontoinspektion, keine Providerkontakte oder Produktionsbestellungen.

## Rechercheergebnis

PODpartner beschreibt fertige Integrationen für Shopify, Etsy, Wix, WooCommerce und Squarespace. Dort werden angepasste Produkte mit Bildern/Beschreibungen veröffentlicht und Bestellungen importiert. Produktion startet nach Zahlung an PODpartner. Das bestätigt nicht, dass ein frei zugänglicher Direkt-API-Vertrag für diese eigene App verfügbar ist.

Quellen:
- https://www.podpartner.com/help-center/ecommerce-integrations?classify=2
- https://www.podpartner.com/help-center/what-happens-after-the-integrations?detail=83
- https://www.podpartner.com/help-center?keyword=online

Es wurde keine belastbare öffentliche Dokumentation mit authentifizierten Endpunkten, Berechtigungen, Payloads, Webhook-Signatur und Idempotenzregeln gefunden. Das ist kein Nachweis, dass ein privater API-Zugang ausgeschlossen ist. Generische „POD partner sample API“-Dokumente anderer Anbieter sind kein PODpartner-Vertrag.

## Benötigte Bestätigung von PODpartner

1. Eigene native App mit eigenem Firebase-Katalog und Checkout ohne Shopify: Direktzugang erlaubt/verfügbar? Vertrag, Authentifizierung, Testkonto und Quoten.
2. Eigene gestaltete Produktvorlagen samt Druckdatei-/Designrevision, Varianten-IDs, Mockup-Bildern, Nutzungsrechten und Pagination abrufbar?
3. Produktionskosten einschließlich Druck/Branding, Währung, Verfügbarkeit, Zielland-Versandoptionen, Steuern und Importabwicklung vor Kundenzahlung verbindlich abfragbar? Wie lange gilt ein Angebot?
4. Bestellanlage mit eindeutiger Händlerreferenz, Wiederholschutz und Abfrage nach dieser Referenz? Unklare Timeouts dürfen nicht blind wiederholt werden.
5. Bestellimport versus tatsächliche Lieferantenzahlung/Produktionsfreigabe: Welche API bzw. automatische Belastung ist möglich, mit welchen Limits? Kundenzahlung und Providerfinanzierung sind getrennte Vorgänge.
6. Signierte Produkt-/Preis-/Verfügbarkeits-/Versandereignisse, Event-ID, Wiederholung und Reihenfolge? Alternativ genehmigtes Polling mit Aktualitätsgrenzen; keine unbelegte Echtzeitzusage.
7. Stornierung, Erstattung, Fehlproduktion, Teillieferungen und tatsächliche Lieferantenbelege abrufbar?

## Geplanter Datenbesitz

- App/Admin: Kategorien, Verkaufspreise, redaktionelle Texte, Sichtbarkeit, gewünschter Mindest-Deckungsbeitrag und manuell gewählte Titelbilder.
- Provider: versionierte Design-/Produkt-/Variantenreferenz, Herkunftsbilder, Produktionskosten, Lieferbarkeit und Auftragsstatus.
- Synchronisation darf Verkaufspreise oder eigene Bilder nicht still überschreiben. Konflikte/offene Kosten sichtbar machen, fehlende Providerwerte nie als Null behandeln. Kosten und Providerzugänge bleiben server-/ownerseitig, nicht in öffentlichen Produktdokumenten.
- Bestellung benötigt unveränderlichen Preis-/Steuer-/Kosten-/Designsnapshot und bestätigte Zahlung vor Übergabe. Mindestmarge vor Kundenzahlung prüfen; Status nach Auszahlung/Belegabgleich von der Planung trennen.

## Aktuelle Grenze

Gezielte Nachsuche nach „API integration“, „open API“ und „API key“ auf der offiziellen Domain hat keinen verifizierbaren Entwicklervertrag geliefert. Offizieller Kontakt zur Klärung: `service@podpartner.com` oder der Website-Livechat, laut https://www.podpartner.com/help-center/how-do-i-contact-the-podpartner-support-team?detail=179. Keine Anfrage versendet.

Zusätzliche Kostenrisiken: Laut https://www.podpartner.com/help-center/after-sales-support/how-do-i-contact-the-podpartner-support-team?classify=7&page=1 können nachträgliche Zahlungsanforderungen für erneute Zustellung, Versand-Upgrades oder Adressänderungen entstehen. Damit ist eine ursprüngliche Produktionskostenschätzung nicht gleich dem endgültigen Bestellgewinn. Diese Gebühren benötigen Belegzuordnung und Nachkalkulation; sie sind im aktuellen CSV nicht integriert. Die Lieferantenbedingungen https://www.podpartner.com/terms-of-service beschreiben außerdem begrenzte Erstattungsmöglichkeiten und Verantwortlichkeit für falsche Größen/Adressen. Diese Lieferantenbedingungen dürfen nicht ungeprüft als Kunden-Widerrufsbedingungen übernommen werden.

Direkte POD-Bestellungen bleiben im vorbereiteten Backend gesperrt (`direct_fulfillment_unavailable`). Dieser Quelltext ist noch nicht als Backend ausgerollt. Kein Ersatz durch Browserautomation oder erfundene Endpunkte. Keine neue Plattform oder kostenpflichtige Infrastruktur ohne Entscheidung des Betreibers.

Nächste Eingabe: offizielle Dokumentation bzw. Bestätigung eines PODpartner-Direktzugangs. Erst danach einen echten Adapter implementieren. Falls nicht verfügbar: ausdrücklich zwischen unterstützter Vermittlungsplattform, anderem Lieferanten oder manueller Abwicklung entscheiden.

## Anfragevorlage (nicht versendet)

We operate our own native iOS/Android application with a Firebase product catalog and independent checkout. We want to synchronize our customized PODpartner product templates, variants, mockup images, availability and costs, obtain destination-specific shipping/tax quotes, submit paid orders with idempotent merchant references, fund production, and receive signed order/tracking events. Is a direct/private API available without Shopify or another commerce platform? Please provide official API documentation, access requirements, sandbox options, rate limits, webhook authentication, order payment mechanics and invoice retrieval details.
