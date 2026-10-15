# Backend-Shopify-Bereinigung

Im Quelltext auf main, nicht als Cloudänderung ausgeführt.

## Entfernt

- Shopify-Admin-/Storefront-/Public-HTTP-Zugriffe, GraphQL-Abfragen, Produkt-/Collection-Importer und Konfigurationsabgleich.
- Externe Shopify-Auftragserstellung einschließlich Payload-/Notizbauer und Submission-Prädikat. Nach Referenzsuche keine aktiven Verbraucher mehr; nicht durch einen neuen Lieferantenaufruf ersetzt.
- Lesen von Shopify-Token/Firestore-Konfiguration, Secretdeklaration und Beispiel-Umgebungsvariablen. Kein Secret im Cloudkonto gelöscht oder rotiert.
- Shopify-Konfiguration aus dem KI-Workspacekontext und Providerhinweis aus der FAQ-Katalogbeschreibung entfernt.
- Neue Bestellzustände/Gratisbestellungen und Stripe-Zahlungsbestätigung erzeugen keinen Shopify-Submission-Auftrag mehr. Manueller Zahlungsbestätiger lehnt andere Abwicklungsmodi vorab und transaktional ab und verspricht keine automatische Lieferantenbestellung.
- Shopify-Konfigurationsdokument aus der öffentlichen appConfig-Leseliste gestrichen. Keine globale Datenlöschung.

## Bewusst erhalten

Allgemeine Geld-, String-, Datums- und FAQ-Helfer aus dem zuvor gemischten Block bleiben erhalten. Historische Shopify-IDs, Kompatibilitäts-Callable-Namen mit expliziter retired-Antwort sowie Review-Schutz für alte externe Aufträge bleiben bestehen. Diese Felder sind kein aktiver Shopify-Client. Alte Warenkörbe müssen weiter kontrolliert abgelehnt oder eindeutig aufgelöst werden.

## Nachweise und Grenzen

JavaScript-Syntax, statischer Modul-/Retirement-Guard und Diff-Whitespaceprüfung erfolgreich. Referenzsuche nach entfernten Funktionen in Backend/Prüfskripten durchgeführt, keine Testausführung. Die letzte erfolgreiche native Kompilierung stammt aus der vorausgehenden Konsolidierung; diese Etappe verändert keine nativen Quellen.

Kein Firebase-Deployment, kein Datenumbau, keine echte Bestellung, kein Secretzugriff und keine verifizierte Live-Wirkung. Alte deployte Instanzen können bis zum separaten Rollout weiterhin alte Funktionen enthalten. Vor Rollout ist die Betreiberabnahme der Zahlungs-/Bestellfälle weiterhin erforderlich.
