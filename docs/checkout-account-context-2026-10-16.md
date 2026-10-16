# Bestellung und Checkout: Kontokontext und Mengen

## Umsetzung

Bestell- und Hosted-Checkoutanfragen erfassen UID und lokale Sitzungsidentität vor dem ersten await. Nach Antwort/Fehler darf nur derselbe Kontokontext den Warenkorb ändern oder Erfolg/Fehler anzeigen. Die Sessionbeobachtung invalidiert bei UID-Wechsel vorgemerkte Checkoutauswahl und Rückkehrzuordnung. Eine verspätete Antwort des vorigen Kontos wird nicht als Erfolg für das neue Konto präsentiert. UID und lokale Generation berücksichtigen zusätzlich beobachtete A→B→A-Wechsel.

Während einer laufenden Bestell-/Checkoutvorbereitung verhindert ein lokaler Requestmarker parallele Aufrufe und Add/Remove/Mengen-/Clear-Mutationen über die ViewModelmethoden. Die ursprüngliche öffentliche Auswahl wird bei einem bloßen Kontowechsel nicht automatisch gelöscht. Eine vor dem Wechsel bereits serverseitig angenommene Bestellung wird hierdurch weder rückgängig gemacht noch erstattet. Die neue Sitzung darf ihre Antwort nur nicht übernehmen. Netzwerk-/Providerabbruch und serverseitige Idempotenz sind separate Aufgaben.

Checkout-Rückkehr wird in CartView nur verarbeitet, wenn eine vorgemerkte Checkoutauswahl zum aktuellen Konto existiert. Damit keine fremde Rückkehr-Erfolgsmeldung ohne eigenen lokalen Checkoutkontext. Der Redirect ist weiterhin kein verifizierter Zahlungsnachweis; tatsächlicher Status bleibt serverseitig. Das lokale Gate ersetzt keine Session-ID-/Nonceprüfung und unterstützt keine Wiederherstellung nach Prozessneustart.

Hinzufügen akzeptiert 1–10 Stück und lehnt eine Erhöhung über zehn pro Variante ausdrücklich ab; keine stille Kürzung beim Hinzufügen. Die existierende Stepperbegrenzung bleibt 1–10. Varianten-ID jetzt auch beim Auffinden einer zu ändernden Position berücksichtigt. Backendmengenvertrag und alle externen/direct-Published-Mutationen nicht vollständig auditiert.

## Grenzen

Keine neue Zahlung, Bestellung, Nachricht, Cloudmutation oder Shopöffnung ausgeführt. Lokaler Zustandsschutz ist kein Sicherheitsnachweis für den kompletten Checkout. Kontaktformularzustände in CartView, Owner-Bypass in alten Checkoutgates, Doppelklick-/Retry-Vertrag zum Backend und bestätigte echte Zahlung bleiben weitere Abnahme. Neue deutsche Meldungen benötigen Übersetzungen. Mengenfehler-/Busy-Feedback über bestehende ViewModel-Toastoberfläche; Sichtbarkeit über offenen Bestätigungssheets noch funktional zu prüfen. Keine Testsuiten oder Installation. Arbeit auf main ohne Commit/Push.

Statische Shopgrenzen und `git diff --check` erfolgreich. Finaler signierter iOS-Debug-Build erfolgreich (`/tmp/skyos-checkout-account-context-verified-20261016.log`, `BUILD SUCCEEDED`). Keine funktionale oder Sicherheitsabnahme.
