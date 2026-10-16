# Studio: Angebot statt verschachtelter Karten

NICMA STUDIO zeigt seine vorhandenen Pakete in StudioServiceMenu als offene, nummerierte Liste mit Trennlinien statt einzelner Karten innerhalb einer übergeordneten Karte. Titel, Detail und Preis kommen unverändert aus resolvedStudioPackages, einschließlich des bestehenden Fallbackkatalogs. Keine Empfehlung, neue Preiskalkulation, Zahlungs- oder Buchungsfunktion. Der Hinweis führt zu den bestehenden Kontaktlinks, nicht zu einer neuen Übermittlung.

Der Hero zeigt die Bio nicht mehr doppelt: ein separater lesbarer Absatz bleibt, der identische Detailtext im Hero entfällt. Mix-/Master-/Rec-Badges sind eine passive redaktionelle Zeile. Der Music-/Studio-Profilwechsel erhält adaptive Aktionsanordnung, mehrzeilige Titel, Mindesthöhe und Selected-Trait. Navigationscallbacks bleiben unverändert.

StudioServiceMenu ist SDK-freie Darstellung und im Screen-Komponentenguard erfasst. Die vorhandenen Paketmodelle erzeugen UUIDs beim Mapping; die rein positional dargestellte Liste nutzt deshalb die Indexposition als Viewidentität, nicht neu erzeugte UUIDs. Keine Sortier-/Auswahl-/Editierzustände pro Zeile.

Keine funktionalen Tests, Installation, Cloudänderung oder Gitübertragung. Preis-/Leistungsinhalte wurden nicht fachlich geprüft. Visuelle Geräteabnahme für lange Preise, Hell/Dunkel und große Schrift bleibt offen; Android unverändert.

Verifikation: finaler generischer iOS-Geräte-Debug-Build erfolgreich (`/tmp/skyos-iphone-20261015.QGZGEM/studio-service-experience-final-ios.log`, BUILD SUCCEEDED). Sechs statische Boundaryguards, DE-/EN-Stringprüfung und Git-Whitespaceprüfung erfolgreich. Arbeitsstand lokal auf main; kein Simulatornachweis wegen weiterhin gemeldetem veraltetem CoreSimulator-Dienst.
