# SKYDOWN · Markenstandard

Stand: 21.12.2026. Grundlage sind Firmenmanifest und Angebotsfundament auf Yotta.
Der [Plattformabgleich](skydown-platform-sync.md) dokumentiert die Umsetzung in Website und App.

## Namen und Zuständigkeiten

| Name | Verwendung |
| --- | --- |
| **SKYDOWN** | Dachmarke und Produktname für App, Website, Filmproduktion und Merch. In neuer öffentlicher Copy ohne Namenszusatz. |
| **ZweiZwei** | Musikbereich und bestehende Werk-/Artist-Zuordnungen. Kein alternativer App-Name. |
| **Yang Movies** | Werkbezogener Filmcredit, wenn die konkrete Mitwirkung belegt ist. |
| **Godai** | Name des KI-Assistenten, nicht die Herkunft oder Bezeichnung eines zugrunde liegenden Modells. |
| **22kydwn**, **Skydown x 22**, **SkyOS** | Historische Store- oder Projektnamen, vorhandene Kennungen und Originalwerke. Nicht als neue Dachmarke verwenden. |

Bundle- und Paket-IDs, technische Pfade, historische Rechnungsnamen und Originalcredits
bleiben erhalten. Anbieter- und Händlerdaten sind getrennt von der Marke zu prüfen und
gehören in die vorgesehenen öffentlichen Angaben, nicht in Designtexte.

## Gestaltung und Copy

- Originales SKYDOWN-Logo und Brush-Schrift für kurze Markenmomente nutzen. Keine
  Neuzeichnung oder überlagernde Grafik, die Logo, Titel oder wichtige Inhalte schlechter lesbar macht.
- Echte Arbeiten mit eindeutigen Credits zeigen. Freigegebenes Symbolmaterial so kennzeichnen;
  Referenzen anderer Produktionen sind kein Nachweis eigener Arbeit.
- Filmische Licht- und Übergangseffekte geben Orientierung. Formular, Preis, Navigation,
  Fehler und Erfolg bleiben verständlich, auch bei großer Schrift und reduzierter Bewegung.
- Nutzertexte benennen tatsächliche Ergebnisse: **Anfrage** statt Buchung, **Entwurf**
  statt Versand, **Preis auf Anfrage** statt leerem oder rechnerischem Nullpreis.
  Siehe [Angebotsbetrieb](skydown-angebotsbetrieb.md).
- Website, iOS und Android vergleichen: Namensschreibweise, Bild-/Werkzuordnung,
  Ziele der primären Aktionen und Fallback bei nicht verfügbarer Funktion.

## Quellen und Freigabe

- [Redaktioneller Vertrag](../shared/contracts/skydown-editorial.json) für Reihenfolge, Routen und Asset-IDs.
- [Website-Architektur](website-architecture.md) und [App-Abgleich](skydown-platform-sync.md) für
  Auslieferung, native Assets und zulässige Plattformunterschiede.
- [Store-Entwurf](release/skydown-next-store-refresh.md) für Metadaten und Bildmotive.
  Ein Quelltextabgleich ändert keinen Store-Eintrag.

```sh
node scripts/check_skydown_platform_sync.mjs
node scripts/check_platform_design_parity.mjs
node scripts/check_website_public.mjs
```

Diese Guards belegen Konsistenz im Quellcode, nicht visuelle Geräteabnahme,
Nutzungsrechte oder den Stand bereits veröffentlichter Inhalte.
