# Künstlerseiten: Fortsetzung der Musik-Erfahrung

## Zweites Detailpaket

Biografien stehen jetzt in „Hinter dem Sound“ als natives Disclosure; vollständiger Text bleibt selektierbar. So blockiert eine lange Bio nicht mehr den Weg zu den Songs. Die Songliste zeigt zunächst drei Titel und lässt sich auf alle bereits geladenen Titel erweitern und wieder reduzieren. Das lädt keine weiteren Katalogseiten und behauptet keinen vollständigen externen Katalog. Künstlerwechsel setzt beide lokalen Aufklappzustände zurück.

Primäre externe Links nutzen die gemeinsame adaptive Aktionsgruppe. Linkanzahlen heißen LINKS statt LIVE; fehlende Links bedeuten nicht länger pauschal OFFLINE. Editoranzahlen erscheinen nur im vorhandenen canEdit-Kontext, nicht mehr als Inhalt für normale Hörer. Bestehende Backendberechtigungen und Linkziele unverändert. Keine neue Installation oder Veröffentlichung.

Verifikation zweites Detailpaket: finaler iOS-Geräte-Debug-Build erfolgreich (`/tmp/skyos-iphone-20261015.QGZGEM/artist-story-tracks-final-ios.log`). Sechs statische Boundaryguards, DE-/EN-Stringprüfung und Git-Whitespaceprüfung erfolgreich. Keine funktionalen Tests; visuelle Abnahme offen. Lokal auf main, kein Commit/Push.

Das angeschlossene, nicht eingehängte APPS-Laufwerk wurde mit diskutil regulär eingehängt; keine Reparatur, Formatierung oder Datenrücksetzung.

ArtistPageView nutzt die gemeinsame Musik-Lichtwelt. Abschnittstitel verwenden Markentypografie, mehrzeilige Darstellung und semantische Header. Spotlight ist jetzt ein nativer Button mit Accessibility-Label/-Hint und Mindesthöhe statt einer HStack-Tippgeste. Der bestehende AudioManager bleibt zuständig. Eine fehlende/leere Preview-URL deaktiviert die Aktion, entfernt das Play-Symbol und zeigt einen lokalisierten Hinweis; das ist keine Erreichbarkeitsprüfung der URL. Vorhandene Audiodateien oder Backenddaten werden nicht geändert.

Spotlight verwendet PREVIEW nur bei hinterlegter Preview-URL; Trackanzahlen heißen TRACKS statt LIVE. Allgemeine Supportmeldungen tragen nicht mehr pauschal „In Arbeit“, auch wenn sie tatsächlich einen Fehler oder leeren Feed beschreiben. Inhalte und Statusquellen bleiben unverändert.

Keine funktionalen Tests oder erneute Installation; der zuvor installierte Stand enthält dieses Folgepaket noch nicht. Visuelle Abnahme, Audio-/Netzwerkfehler sowie weitere Detailkomposition bleiben offen. Keine Cloudänderung oder Gitübertragung.

Verifikation: generischer iOS-Geräte-Debug-Build erfolgreich (`/tmp/skyos-iphone-20261015.QGZGEM/artist-experience-followup-ios.log`, BUILD SUCCEEDED). Xcode meldet daneben einen veralteten CoreSimulator-Dienst; keine Simulatorabnahme durchgeführt. Alle sechs statischen Boundaryguards, Stringdateiprüfung DE/EN und Git-Whitespaceprüfung erfolgreich.
