# Shopify-Ablösung · 15. Oktober 2026

Ziel ausdrücklich bestätigt: eigener Firebase-Katalog, eigene Zahlungsabwicklung und später direkte PODpartner-Anbindung, ohne Shopify als Pflichtdienst. Dies ist eine lokale Zwischenetappe, keine vollständig abgeschlossene Entfernung und kein Deployment.

## Jetzt bearbeitet

Fortsetzung: Beide Settings-Oberflächen enthalten keine Shopify-Konfigurationsformulare mehr; Domain-, Token-, Collections-Abruf und Speichern wurden aus den betreffenden Ansichten entfernt. Die direkten Shopify-Schnelleinstiege im Owner-Operationsbereich sind entfernt. Historische Workspace-Routen bleiben als kompatible Kennungen bestehen und zeigen nur einen DE/EN-Ablösungshinweis, keine betriebsbereite Integration. Android benennt die weiterhin fehlende vollständige Katalogpflege ausdrücklich. Gespeicherte Konfigurationen, Legacy-Modelle/-Services und historische Referenzen wurden nicht gelöscht. Keine Tests/Builds oder Veröffentlichung.

- Beide Shop-ViewModels laden bereits ausschließlich Firebase, ohne öffentlichen Shopify-Fallback oder automatischen Import.
- Backend-Callables `syncShopifyMerch` und `listShopifyCollections` bleiben als kompatible Endpunktnamen erhalten, führen aber keine Shopify-Anfragen mehr aus. Nach Security-/Ownerprüfung liefern sie `shopify_retired`. Die beiden Funktionen benötigen kein Shopify-Secret mehr.
- `processConfirmedMerchOrders` benötigt kein Shopify-Secret und ruft keine Shopify-Auftragserstellung mehr auf. Bezahlte POD-Fälle ohne historische Submission/unklaren In-flight-Status werden transaktional `direct_provider_review_required`. Keine Produktion oder Zahlung wird dadurch ausgelöst. Bereits extern zugeordnete oder als submitting/submitted markierte Fälle werden nicht blind neu verarbeitet. Kein historischer Datenumbau.
- Neue PODpartner-Bestellungen werden im zentralen Normalisierungspfad vor Persistierung/Bestandsreservierung und vor Stripe-Erstellung mit `direct_fulfillment_unavailable` abgelehnt. Das betrifft auch Gratis-POD-Bestellungen. Ohne fertigen Lieferantenersatz darf der Weg nicht weiter Zahlungen für vermeintlich automatische Produktion annehmen. Manuelle Fulfillmentprodukte behalten ihre bisherigen Prüfungen.
- Settings laden auf beiden Plattformen Shopify-Collections nicht mehr automatisch beim Öffnen/Ownerwechsel.

## Noch nicht entfernt

Legacy-Einstellungsformulare, Service-Dateien, GraphQL-/Importhelfer, Konfigurationsmodelle, Warenkorb-/Varianten-Metadaten und historische Statusbezeichnungen sind noch vorhanden. Einzelne Settings-Aktionen können weiterhin den jetzt gesperrten Endpunkt aufrufen; diese Oberfläche muss gezielt durch eigene Katalogpflege ersetzt werden. Secrets/Cloudfunktionen wurden nicht produktiv gelöscht oder rotiert. Vorhandene Produkte/Bestellungen und Shopify-Referenzen bleiben erhalten, damit Rückfragen und Migration möglich sind.

Die direkte PODpartner-Anbindung ist weiterhin nicht implementiert. Historische als submitting markierte oder bereits an Shopify übergebene Bestellungen benötigen zuerst einen externen Statusabgleich, keine automatische Neuübergabe. Der Ersatztrigger erzeugt einen Prüfzustand, aber noch keine vollständig integrierte Owner-Alarmierung oder kontrollierte Fallbearbeitung. Bereits laufende alte deployte Instanzen können ohne tatsächlichen Rollout weiter altes Verhalten haben.

## Nächste Schritte

1. Alte Shopify-Adminoberflächen ersetzen/entfernen und verbleibende Referenzen nach aktivem Verbraucher versus historischem Datenfeld trennen.
2. Direkte PODpartner-API/Konto-/Produktzuordnung prüfen; eindeutige externe Referenzen, Kosten/Versand und Wiederaufnahme implementieren.
3. Historische Bestellungen kontrolliert inventarisieren; keine neue Produktion für unklare Fälle.
4. Nach erneuter Testerlaubnis: keine Shopify-Netzaufrufe aus aktiven Wegen, beide gesperrten Endpunkte, POD-Sperre vor Zahlung/Reservierung, manuelle Bestellungen und alte Zahlungswebhooks prüfen. Neue Prüfstatus in beiden Clients sichtbar machen.
5. Erst separat freigegebener Rollout macht die Änderungen wirksam. Keine Tests, Builds, Regelvalidierung, Cloudänderungen oder echten Bestellungen in dieser Etappe.
