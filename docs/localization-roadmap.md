# SKYDOWN · Freigabeplan für App-Sprachen

Ziel: DE, EN, ES, FR, IT, JA, NL, PL, PT, TR auf iOS und Android. Der
[Sprachenaudit](localization-audit.md) belegt vorhandene Ressourcen und konkrete Lücken.
Das DE-/EN-Referenzinventar ist in allen zehn Sprachpaketen auf beiden Plattformen
vollständig. Das ist der Stand der Ressourcen, nicht der Freigabestatus:
Keine der zehn Sprachen ist damit bereits für sämtliche Nutzerwege abgenommen.

**Ziel für den nächsten signierten Kandidaten:** jede Sprache auf iOS und Android
abnehmen (20 Kombinationen). Erwartet werden übersetzte Texte und zugängliche
Bedienung in allen angebotenen nativen Abläufen, einschließlich Fehlern, leeren
Listen, Offline-Zuständen und Wiederaufnahme. Eine über Provider, System oder
Backend kommende Meldung separat prüfen; ein Markenname oder bewusst
unübersetzbarer Nutzerinhalt ist kein Fallback.

Der native Paketablauf ist als erster vollständiger Übersetzungsumfang im Quellcode
umgesetzt: 15 Pakete, Preiszusätze, Konditionen, Formular, Prüfung, Fehlermeldungen
und Speicherbestätigung. Belege: [Angebotsbetrieb](skydown-angebotsbetrieb.md#5-anfrage-und-freigabe-pro-kanal)
und `node scripts/check_production_package_localization.mjs`. Das ist keine Abnahme
des übrigen App-UI, der Website, ausgehender Betreiber-Mails oder bereits ausgelieferter Builds.

## Reihenfolge

1. **Deutsch und Englisch als vollständige Grundlage:** Redaktionelle DE-/EN-Texte abgleichen.
   Zuerst Konto und Löschung, Preise und Checkout, Projektanfragen, Godai-Zugang sowie Support-
   und Benachrichtigungszustände prüfen. Übersetzungslücken nicht durch leere Werte verdecken.
2. **Fest verdrahtete Inhalte lösen:** Formular, Fehlermeldungen, Auswahl und Screenreader-Labels
   lokalisieren. Pakettexte und serverseitige Meldungen als eigene Arbeitsstränge behandeln.
   Paket-IDs, Preiswerte und bestehende Preis-Schnappschüsse bleiben stabil.
3. **Weitere acht Sprachen nachziehen:** Fehlende Schlüssel und auffällige Fallbacks sichten.
   Fachlich prüfen, ob eine sachlich richtige Übersetzung vorliegt; Markennamen oder
   länderspezifische Anforderungen nicht blind ersetzen. Für PT eine tatsächlich geprüfte
   Sprachvariante festhalten, nicht aus `pt` eine Regionsfreigabe ableiten.
4. **Inhalte außerhalb der UI abnehmen:** Store-Texte und Screenshots, öffentliche Website,
   Handbücher, CMS-Texte, Push/Mails, Rechts- und Hilfetexte, Provider-Seiten sowie Godai
   und Diktat haben getrennte Nachweise. Eine lokalisierte Beschriftung ersetzt keinen davon.

## Nachweis pro Sprache und Kandidat

Für jede veröffentlichte Kombination aus Plattform, Build und Sprache die tatsächlich
erreichbaren Bereiche ablaufen. Beleg: `Commit · Build · Gerät/OS · Sprache/Region ·
Nutzerweg · Zustand · Ergebnis · offener Fehler · Prüfer/Datum`.

Auf iOS mit VoiceOver, auf Android mit TalkBack prüfen: Name und Rolle von
Icon-Aktionen, ausgewählter oder deaktivierter Zustand, Fokus nach dem Schließen
eines Dialogs, Vorlesereihenfolge und Ansagen bei aufgetretenen Fehlern. Zusätzlich
eine kurze, eine lange und eine japanische Fassung auf kleinen Bildschirmen mit
größerer Schrift prüfen; bei Auffälligkeiten die betroffene Sprache einzeln abnehmen.

| Prüfbereich | Erwartung |
| --- | --- |
| Einstieg und Konto | Start, Login, Fehler, Ablehnung, Rückweg und irreversible Aktionen sind verständlich. |
| Medien und Leistungen | Kategorien, klare Auswahl, Paketumfang, Preiszusätze, Anfrage und Rückkehr stimmen; keine falsche Sprache in statischen und serverseitigen Texten. |
| Merch und Mitgliedschaften | Währung, Preisbasis, Versand, Pflichttexte, Checkout-Zustände und Rückkehr korrekt; Plural, Datums-/Zahlenformat und Anbieterübergabe passend. |
| Godai, Chat, Support und Push | Einwilligung, Kosten-/Limit-Hinweise, Lade-, Leer-, Fehler- und Retry-Zustände nachvollziehbar. KI-Antwortsprache getrennt prüfen. |
| Typografie und Zugänglichkeit | Kleiner Bildschirm, große Schrift, lange Texte, japanischer Umbruch, Fokus und Screenreader. Keine abgeschnittenen Pflichttexte. |

Fehlende oder irreführende Zahlungs-, Preis-, Datenschutz- und Löschtexte sind
Freigabeblocker für die betroffene Sprachfassung. Das Apple-Sprachenfeld, die
Store-Listing-Übersetzung und eine in der App abgenommene Sprache nicht gleichsetzen.
Diese Planung bewirkt keine Sprachentfernung, Store-Änderung oder Veröffentlichung.
