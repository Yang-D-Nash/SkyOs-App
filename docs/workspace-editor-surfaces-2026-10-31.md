# Skydown: weitere Screens und Editorflächen

Stand: 31.10.2026, lokaler main-Arbeitsstand auf Yotta. Keine Installation,
kein Commit/Push, kein Server-/Store-Rollout und keine Live-Datenänderung.

Nachtrag auf ausdrücklichen Installationsauftrag: Der aktuelle iOS-Stand wurde am
31.10.2026 erneut gebaut, signaturgeprüft und als Build 10059 erfolgreich auf
„iPhone von Yang D. Nash“ installiert. Kein automatischer Start, keine vorherige
Deinstallation oder bewusster Datenreset. Android nicht installiert; Bedien- und
visuelle Abnahme bleiben offen. Git-Push und Store-/Serveränderungen weiterhin
nicht ausgeführt.

## Für Nutzer und Owner

Die Marke bleibt in den Einstiegen präsent. In der Verwaltung tritt die
Inszenierung zugunsten ruhiger, lesbarer Formulare zurück. Der neue kompakte
Editor-Kopf zeigt Bereich, Überschrift und konkreten Hinweis; seine Lichtmarkierung
gehört zum jeweiligen Raum. Er zeigt weder einen angeblich gespeicherten Zustand
noch eine neu erteilte Berechtigung an.

| Bereich | Umsetzung in beiden nativen Clients |
| --- | --- |
| Katalogpflege | Gemeinsame kompakte Kopffamilie statt zusätzlicher großer Markenbühne; doppelter Android-Titel entfernt |
| Kategorie | Gemeinsamer Shop-Kontext und Hinweise; Neuanlage/Bearbeitung ausdrücklich unterschieden |
| Piece / Preise | Kompakte Kopfstruktur; iOS zeigt sie auch außerhalb des ersten Bearbeitungsbereichs; Android übernimmt sie im getrennten Preiseditor |
| Bestellbearbeitung | Gleiche Kopffamilie, weiterhin manuelle POD-Bestellung; Bestellreferenz bleibt auswählbar/kopierbar |
| Chat-Moderation | Ruhiger Verwaltungsraum mit unverändertem Hinweis auf ausschließlich gemeldete Ausschnitte |
| Abo-Prüfung / Projektbenachrichtigungen | Klar als lesende Owneransicht gekennzeichnet; Android erhält den Verwaltungs-Hintergrund |
| Einstellungen / Mitteilungseinstieg | Vorhandene Markenbühnen ausdrücklich an Verwaltungs-Lichtwelt gebunden |
| Ownerhub | Android-Markenbühne ebenfalls an Verwaltung gebunden, wie bereits auf iOS |

### Video-Zuordnung

Song, Format und Kategorie verwenden die neue Auswahlfeld-Familie. Feldname und
aktueller Wert bleiben getrennt sichtbar, Texte umbrechen, die Auswahlfläche
hat mindestens 48 Punkte/dp Innenhöhe. Die native Menüauswahl zeigt den gewählten
Wert; unter Android zusätzlich mit Auswahlsemantik und Häkchen. Der Aufklappkopf
hat auf beiden Plattformen mindestens 48 Punkte/dp Höhe und eine Raster-/Pfeilführung.

Unbekannte Werte bleiben sichtbar statt unbemerkt als „Nicht zugeordnet“ zu
erscheinen. Auch ohne neue Katalogvorschläge bleibt eine bereits vorhandene
Songreferenz zugänglich. Das Aufheben der Songverknüpfung erhält nun auch auf
Android Titel und Artistnamen im Entwurf, wie auf iOS; der gemeinsame Hinweis
erklärt dies. Es wird dadurch nichts gespeichert oder hochgeladen. Speichern
bleibt Aufgabe des vorhandenen Videoeditors.

## Für Entwickler

- SDK-freie Präsentationsbausteine `SkydownWorkspaceHeader` und
  `SkydownEditorChoiceField` existieren separat unter den nativen Design-/Component-
  Verzeichnissen. Keine neue Featurelogik im App-Einstieg, kein neues Framework.
- Raumfarben werden nur für die dekorative Markierung eingesetzt. Lesetext und
  Feldwerte behalten die semantischen Themefarben. iOS nutzt die vorhandene ruhige
  Panelvariante; Android eine deckende, umrandete Materialfläche.
- Auswahlwerte gehören weiterhin dem Featureentwurf. Menüöffnung ändert sie
  nicht. Androids flüchtiges Menü schließt bei geändertem Wert oder geänderter
  Verfügbarkeit und öffnet nicht nach einer vorübergehenden Sperre erneut.
- Speichercallbacks, Serverrevisionen, Entwurfs-/Verwerfensicherungen, Rollenprüfung,
  Uploadmechanik, Zahlungs- und private Kostenpfade wurden nicht neu implementiert.
  Bestehende Uploads starten weiterhin separat vom Speichern; ihre Hinweise bleiben.
- Der alte private Android-`CatalogChoice`-Renderer und überflüssige Imports sind
  entfernt. `check_workspace_editor_surfaces.mjs` ist im gerätefreien Gesamtcheck
  enthalten: kleine IO-freie UI-Blätter, Paarverwendung, Umbruch, Auswahlgröße,
  unbekannte Werte und ausdrückliche Entwurfserhaltung. Das ist Sourceinspektion,
  kein Interaktions-/Berechtigungsnachweis.

## Kosten, Prüfung und Grenzen

Die neuen UI-Blätter starten keine Firebase-/KI-Abfragen, Uploads oder dauerhaften
Animationen. Bestehender Appbetrieb und Bildabrufe bleiben kostenrelevant; daraus
folgt kein allgemeiner Eurodeckel.

Prüfprotokolle: `/Volumes/SkyOS-Workspace/IDE/CI-2026-10-31/workspace-editors-*`.
Der abschließende Build-/Prüfstand steht in der Modernisierungs-Ausführungsliste.
Keine Funktionstests ausgeführt; die Bedienabnahme bleibt beim Betreiber.

Nicht abgeschlossen sind der gerenderte Vergleich aller Screens in Hell/Dunkel,
Großschrift, Querformat und Tastaturzuständen, Android-Kontrast-/Transparenzparität
sowie die vollständige funktionale Katalog-/Finanzparität. Insbesondere wird durch
diese UI-Arbeit keine Android-Freigabe für bisher gesperrtes Kategorien-Ausblenden/
Löschen oder eine vollständige Produkt-/Preisplan-Neuanlage behauptet. Weitere
spezialisierte Rollen-, Runtime-, Prompt- und Artisteditoren brauchen eigene
Durchgänge. Keine vollständige App- oder Pixelparität behauptet.
