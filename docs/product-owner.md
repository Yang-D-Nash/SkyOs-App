# SKYDOWN · Product Owner

Stand: 26.12.2026 · Dieses Dokument steuert Entscheidungen, nicht den Livebetrieb.
Es ist weder eine Store-Abnahme noch eine Preisliste für individuelle Kundenprojekte.

## 1. Was SKYDOWN anbietet

| Bereich | Was der Nutzer erwartet | Was vor einer Freigabe nachzuweisen ist |
| --- | --- | --- |
| Filmproduktion und Postproduktion | Passendes Paket, verständlicher Preis, unverbindliche Anfrage | Paket-ID, Preisbasis und Lieferumfang auf allen Kanälen identisch; Eingang und Antwortweg überprüft |
| ZweiZwei, Artists und Filme | Werke finden, abspielen und zur Auswahl zurückkehren | Richtige Zuordnung und erreichbare Medien; Rückweg und leere/entfernte Inhalte auf beiden Plattformen geprüft |
| Merch | Farbe, Größe und Preis erkennen; Bestellung und Versand verfolgen | Kaufbare Varianten und Gesamtpreis; bestätigte Zahlung, Versand und Wiederaufnahme ohne Doppelbestellung |
| Godai und Workflows | Hilfe erhalten, ohne unerwartete Ausführung oder Kosten | Nutzungslimits, Lade-/Fehlerzustände und klare Bestätigung vor externen Aktionen; Nutzung und tatsächliche Kosten getrennt |
| Konto, Chat und Support | Kontakt und Hilfe finden; private Daten bleiben beim richtigen Konto | Kontowechsel, Einwilligungen, Meldung/Blockierung und Mitteilungszustellung am Kandidaten prüfen |

Produktversprechen gehören in die [Nutzeranleitung](handbooks/de/nutzung.md); Betriebsaktionen,
Rollen und Notfallsteuerung ins [Owner-Runbook](owner-admin.md). Zugangsdaten, Kundenvorgänge und
interne Kalkulation bleiben außerhalb dieser Dokumente.

## 2. Wie ein neues Angebot freigegeben wird

1. Zielgruppe, zu liefernde Fassungen, Zeit-/Materialgrenzen, [Korrekturrunden](skydown-angebotsbetrieb.md#korrekturrunden-im-angebot-festlegen) und Ausschlüsse schriftlich festlegen.
2. Aufwand für Abstimmung, Dreh, Sichtung, Postproduktion, Korrektur und Übergabe privat
   kalkulieren. Eigene Technik nicht als Geräteverleih verkaufen. Anreise, Mietlocation und
   andere Fremdkosten nur nach Prüfung zuordnen. Deckungsbeitrag ist nicht Gewinn.
3. Betrag, Währung, Preisbasis und Kundengruppe gemeinsam freigeben. Verbraucherpreise sind
   als Gesamtpreise zu prüfen ([§ 2 PAngV](https://www.gesetze-im-internet.de/pangv_2022/__2.html),
   [§ 3 PAngV](https://www.gesetze-im-internet.de/pangv_2022/__3.html));
   reine Nettoangebote als B2B abgrenzen. Keine Umsatzsteuer oder steuerliche Einordnung aus einem
   Altangebot ableiten. Vor der Veröffentlichung fachlich prüfen, ob die Abgrenzung auf allen Kanälen verständlich ist.
4. [Leistungsübersicht](skydown-leistungen-und-preise.md), Serverkatalog, native Assets,
   Website und Sprachvertrag abgleichen. Bestehende Anfragen und bereits versendete Angebote behalten ihren Stand.
5. Testanfrage und Rückweg erst mit dem freigegebenen Kandidaten abnehmen:
   Website-E-Mail-Entwurf, native Referenz, kein Kaufversprechen, keine doppelte Anfrage bei Wiederholung.

Der [Angebotsbetrieb](skydown-angebotsbetrieb.md) ergänzt die konkrete Kalkulation, Produktionsabnahme
und Übergabe. Der öffentliche Katalog umfasst nur die darin ausgewiesenen Videopakete.

## 3. Was „aktuell“ bei SKYDOWN heißt

| Status | Beleg |
| --- | --- |
| Quelle gesichert | Commit und Referenz auf GitHub `main` |
| Lokal geprüft | Kommandos, Datum und Ergebnisse; zwischen statisch, Build und Laufzeit unterscheiden |
| Auslieferung vorbereitet | Signierte Kandidaten je Plattform und geprüfter Backend-Rolloutplan |
| Verfügbar | Tatsächlich sichtbarer Store-Track beziehungsweise Live-Website und aktiver Backendstand, getrennt belegt |
| Freigegeben | Owner-Entscheidung mit Befunden, verbleibenden Risiken sowie Rückweg und Supportkontakt |

Für den nächsten Release: Kandidaten bauen und die Laufzeitprüfung für iOS/Android separat
dokumentieren. Historische Nachweise nicht als Freigabe übernehmen. Siehe
[Release-Checkliste](release-checklist.md) und [Plattformmatrix](skydown-platform-sync.md).

## 4. Wartbarkeit bis 2029

- **Eine Regel, eine Quelle:** fachliche Zahlen im Katalog, technische Verträge im Repo, Betriebsfreigaben als datierte Nachweise.
- **Ein Verantwortlicher je Änderung:** festhalten, wer entscheidet, was Nutzer davon merken und wie der Rückweg aussieht.
- **Messbar statt behauptet:** Geschwindigkeit, Stabilität, Sprachabdeckung und Kosten nur mit benanntem Messumfang veröffentlichen. Quellressourcen in zehn Sprachen belegen keine vollständige Geräteabnahme.
- **Nachhalten:** bei Preis-, Anbieter-, Rollen- oder Releaseänderungen die betroffenen Anleitungen und die Freigabeakte im selben Änderungspaket prüfen. Alte PDFs bleiben datierte Ausgaben, keine zweite Quelle.
