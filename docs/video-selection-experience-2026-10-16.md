# Video: öffentliche Auswahl neben dem Fokus

Unter dem Fokusplayer steht jetzt ein natives, standardmäßig zugeklapptes „Film auswählen“-Disclosure mit dem ausgewählten Titel als Zusammenfassung. Es zeigt bereits geladene Videos aus derselben Liste wie der vorhandene Reelviewer. Normale Nutzer müssen nicht erst Vollbild oder einen Adminbereich öffnen, um einen bestimmten Clip in den Fokus zu setzen.

VideoClipSelectionRow ist SDK-freie Darstellung mit Titel, Projekt, Auswahlstatus und Callback. Die Auswahl ruft den bestehenden load(video:)-Pfad auf: pausieren, Fokus setzen, gegebenenfalls Playeritem vorbereiten; kein play()-Aufruf. Danach scrollt die Seite mit Reduce-Motion-fähiger Animation zurück zum Fokus. Native Videopufferung beim Vorbereiten bleibt möglich; „kein Wiedergabestart“ bedeutet nicht „kein Netzwerkabruf“. Externe Original-/YouTube-/Vollbildrouten und Upload-/Adminaktionen bleiben erhalten.

Titel sind mehrzeilig, Buttons haben Mindesthöhe und Selected-Trait. Die Liste enthält keine Bearbeiten-/Löschenaktionen. Standard-Hero-Untertitel ist nun redaktionell statt einer Layoutanleitung; ein redundanter Standarddetailtext entfällt. Vom Admin konfigurierte Texte/Bilder bleiben vorrangig.

Keine funktionale Testsuite, Geräteinstallation, Cloudänderung oder Gitübertragung. Alle Providerkombinationen, Fokus-/Scrollwechsel, Langtext und große Schrift müssen auf Gerät abgenommen werden. Bestehende Backendberechtigungen werden hier nicht neu geprüft. Android unverändert.

Verifikation: finaler generischer iOS-Geräte-Debug-Build erfolgreich (`/tmp/skyos-iphone-20261015.QGZGEM/video-selection-experience-final-ios.log`, BUILD SUCCEEDED). Sechs statische Boundaryguards, DE-/EN-Stringprüfung und Git-Whitespaceprüfung erfolgreich. Lokal auf main, ohne Commit/Push.
