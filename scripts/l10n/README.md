# Übersetzungs-Pipeline (iOS + Android)

Damit wurden am 05.12.2026 ES, FR, IT, JA, NL, PL, PT und TR aufgefüllt. Nur lokale Dateien, kein Netzwerk.
Die Übersetzung selbst macht ein Mensch oder ein KI-Helfer pro Sprache. Die Skripte bereiten nur vor, prüfen und spielen ein.

Arbeitsordner: `$L10N_WORK`, Standard `tmp/l10n-work/` (nie committen).

1. `python3 scripts/l10n/build.py`
   Sammelt alle Schlüssel, die in einer der 8 Sprachen fehlen oder wörtlich dem Englischen entsprechen, aus
   `Skydown App/*.lproj/Localizable.strings` und `androidApp/src/main/res/values*/strings.xml`. Gleiche englische
   Texte werden nur einmal übersetzt. Platzhalter (`%@`, `%1$@`, `%d`, `%1$s` …) werden zu `⟦0⟧`, `⟦1⟧` geschützt.
   Ergebnis: `in/chunk_1..4.json` (`id`, `key` als Kontext, `en`) und `items.json`.
2. Übersetzen: Je Sprache und Paket `out/<lang>/chunk_<n>.json` schreiben, ein JSON-Objekt `{"<id>": "<Übersetzung>"}`.
   Regeln, die bisher galten: informelle Anrede, `⟦n⟧` und literale `\n` unverändert lassen, Markennamen
   (Skydown, 22KYDWN, NICMA, Co-Writer, PODpartner, Manus …) nicht übersetzen, UI-Texte kurz halten.
3. `python3 scripts/l10n/check.py <lang> <n>`: Vollständigkeit, Platzhalter und `\n` je Paket prüfen.
4. `python3 scripts/l10n/apply.py es fr …`: Spielt die Übersetzungen ein (vorhandene Schlüssel ersetzen,
   fehlende anhängen). Verbindliche Rechtstexte (`legal_privacy_*`, `legal_tc_*`, `legal_tos_*`,
   `legal_subscription_*`, `legal_imprint_*`, `legal_ai_notice_*`) werden absichtlich nicht maschinell eingespielt.
5. Danach: `plutil -lint` für die `.strings`-Dateien, `xmllint --noout` für die `strings.xml`-Dateien, nach doppelten
   Schlüsseln suchen (Android-Einträge, bei denen `name=` nicht das erste Attribut ist, erkennt `apply.py` nicht) und beide
   Apps bauen.

`build.py` meldet auch Texte, die absichtlich gleich bleiben (Markennamen, „Instagram“, „Studio“ …). Stand 05.12.2026: 357
solche Resttexte, davon 71 Rechtstexte.
