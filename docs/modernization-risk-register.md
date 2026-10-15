# Modernisierung · aktiver Risikostand

Stand: aktualisiert am 15. Oktober 2026. Dieser Stand unterscheidet bearbeiteten Quelltext von verifizierter Wirkung. iOS und Android wurden kompiliert; ein signierter iOS-Debugstand wurde auf Yang D. Nashs iPhone installiert, aber nicht gestartet oder funktional abgenommen. Keine Cloud-/Rules-Veröffentlichung. Die produktive Konfiguration ist nicht unabhängig geprüft; kein Eintrag bedeutet einen festgestellten Schaden. Neueste Nachweise: installation-workplan-2026-10-15.md.

| Risiko | Lokaler Stand | Nächster erforderlicher Nachweis / Arbeit |
| --- | --- | --- |
| Finanzbelege durch Owner-Client veränderbar/löschbar | Rules lokal auf Owner-Lesen und Server-Schreiben begrenzt | Negative Zugriffsfälle, Backendabgleich und kontrollierte Korrekturen prüfen |
| Bestellungen bei Kontolöschung verloren | Automatischer Bestelllöschpfad entfernt; bestehende Bestell-/Finanzdaten stoppen automatische Bereinigung | Endgültige Aufbewahrung/Anonymisierung und Supportprozess festlegen |
| Neue Bestellung während Cleanup | Gemeinsame transaktionale Lifecyclebarriere für zentrale Merch-Bestellerstellung und Lösch-Claim ergänzt | Beide Commit-Reihenfolgen und Teilfehler praktisch prüfen |
| Kontodaten durch reguläre Clients neu angelegt | Konto-/Profil-/eigene Schreibregeln und Storage-Uploadregeln berücksichtigen Lifecycle | Rules-Matrix, Zugriffslimits und alte Apps prüfen |
| Owner schreibt in gesperrte Kontobereiche | Betroffene Owner-Schreibausnahmen an Actor-/Target-Lifecycle gebunden | Positive/negative Ownerfälle, andere noch privilegierte Datenbereiche inventarisieren |
| Verspäteter Bootstrap-/Rollensync legt User erneut an | Registrierungs-Bootstrap, Auth-Create-/KI-Reparaturbootstrap sowie Firestore-Rollensync transaktional koordiniert | Auth-Claims bleiben separat; Auth-/Datenbank-Teilfehler und Migrationsfälle prüfen |
| Verspätete/neue Uploads | Slotvergabe samt Zähler transaktional koordiniert; Storage prüft Status; Avatar-Metadaten gemeinsam per Batch, Kontoprüfung vor Clientabschluss | Kein separater Finalize-Trigger in den untersuchten Wegen; akzeptierte Uploads/Orphan-Dateien, Download-Token, Galerieplatzreservierung und Cleanupabgleich offen |
| KI-Kosten über gewünschtem Budget | Native Text-Standardpfade nutzen jetzt Server-Streaming/Autorisierung statt direkten Modellaufruf; auf iOS installiert, nicht funktional abgenommen | Verifizierte EUR-Schätzung, Fallbackkosten, andere Routen, alte direkte Clients und Betreiberkonfiguration schließen; kein Rechnungsdeckel |
| KI-/Agent-/Aboarbeit nach Löschbeginn | KI-/native Abo-Einstiege gesperrt; Berechtigungen geschützt; Stripe-Reviewansichten; Abozustände/-referenzen stoppen automatischen Lösch-Claim | Direkter Textpfad, externe laufende Käufe, fachlicher Kündigungs-/Aufbewahrungsprozess, Review-Bearbeitung/Alarmierung und Eventreihenfolge offen |
| Zahlung bestätigt, Versand unvollständig | Eigener Katalog vorhanden; direkte PODpartner-Automatik fehlt | Shopify-Verbraucher ablösen, externe Referenzen/Recovery und Testmodus-Ende-zu-Ende prüfen |
| Anfrage gespeichert, Benachrichtigung fehlt/doppelt | Anfrage und Outbox atomar vorbereitet; deaktivierter Worker mit Claim/Lease, Konfigurationsaufschub und delivery_unknown statt blindem Retry | Operatorprozess, Message-ID-Domain, Zustellnachweise, Privacytexte und sichtbare Versandintegration fehlen; Versand bleibt gesperrt |
| Lokale personenbezogene Entwürfe bleiben zurück | Lokales Löschen mit Bestätigung vorhanden; Konto-Kontext schützt Anzeige | Logout/Kontolöschung/Gastkonflikte und lokale Cachebereinigung integrieren |
| Unbekannte Regressionen | Viele lokale Änderungen ohne aktuelle Gesamtabnahme | Erst nach erneuter Erlaubnis Builds, kritische Integration und Geräte-/Accessibility-Matrix |

## Umgang mit dem Teststopp

Quelltextarbeit bleibt möglich, ersetzt aber keine Sicherheitsprüfung. Keine Freischaltung oder Veröffentlichung aus diesem Register ableiten. Wenn die nächste Änderung von einem praktischen Nachweis abhängt, nicht durch weitere Behauptungen überspringen. Die neuesten Änderungen sind besonders Rules-/Auth-/Transaktions-sensibel und benötigen vor Liveeinsatz gemeinsame Verifikation.

## Nächste Prioritäten

1. Verbleibende privilegierte Hintergrundschreibwege und Aufbewahrungsentscheidung schließen, insbesondere Upload-Orphans und Abo-/Entitlements.
2. Aktivierte native Server-Textadapter funktional abnehmen; Kostenschätzungen, alte direkte Zugriffe und übrige KI-Routen schließen. Ohne bestätigte EUR-Schätzung bleibt Ownerzugriff blockiert.
3. Anfrage-Benachrichtigung und direkte Fulfillmentkette zuverlässig abschließen.
4. Erst nach Prüffreigabe kritische Gegenfälle nachweisen und dann über Veröffentlichung entscheiden.

Details zur Kontolöschung: `account-deletion-commerce-safety.md`. Historischer Gesamtaudit: `app-wide-benchmark-audit-2026-10-14.md`. Projektanfragevertrag: `project-inquiry-contract.md`. Produkt-/Designziel und Gesamtplan bleiben unverändert.
