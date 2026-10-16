# Entdecken und kompakte Medienbereiche

Quelltextbefund: Home verwendete Scrollziele `release` und `video`, für die keine entsprechenden
View-IDs mehr gesetzt waren. Die produktive Home-Komposition erhält nun einen Navigationscallback
aus MainTabView und wechselt in die bestehenden Musik-/Video-Tabs. Beide Home-Player werden vorher
gestoppt. Hero- und Entdecken-Aktionen verwenden denselben Weg. Keine Wiedergabe automatisch gestartet.

Video: Equipment und Kooperationen sind standardmäßig eingeklappte DisclosureGroups. Bestehende
Hero-Aktionen öffnen den jeweiligen Bereich vor dem Scrollaufruf. Player und Produktionsrechner
bleiben unmittelbar sichtbar. Musik: die Einleitung ist aufklappbar; Künstlerliste und Suche bleiben
direkt erreichbar. DE-/EN-Beschriftungen ergänzt. Kein pauschales Einklappen aller Inhalte der App.

Syntax, Lokalisierungsdateien und statische Shopgrenzen geprüft. Buildprotokoll:
`/tmp/skyos-iphone-20261015.QGZGEM/explore-navigation-compact-build.log`.
Funktionale Navigation, Scrollverhalten nach dem Aufklappen, VoiceOver und große Schrift sind auf
dem Gerät noch abzunehmen. Keine automatisierten Tests, kein Cloud-Rollout. Android nicht verändert.
