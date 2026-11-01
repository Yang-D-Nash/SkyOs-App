# Support und Admin-Editoren: zusammenhängender Erlebnispass

Stand: 31.10.2026, lokaler `main`-Arbeitsstand auf Yotta. Keine Installation, kein Commit/Push, kein Cloud-/Store-Rollout oder echter Vorgang. Neuer als der zuletzt auf Nash installierte Stand.

## Für Nutzer: Support ohne falsche Live-Zusagen

- Eigene Anfragen, zugewiesene Anfragen und Support-Eingang verwenden dieselbe Markenbühne und Verwaltungs-Lichtwelt auf iOS/Android. Gefüllte Übersichten erhalten eine kompakte Überschrift; die Ticketkarten zeigen kurze Vorschauen, tatsächlichen Status und Datum. Der vollständige Text bleibt in der Unterhaltung erreichbar.
- Das Anfrageformular verwendet gemeinsame native Eingabeflächen, sichtbare Zähler und eine eindeutige Sendeaktion. Androids bisher enges Dialogformular wurde zu einem tastatur-/systemleistenbewussten Bildschirm. Abbrechen behält wie bisher die im Elternscreen vorhandenen Eingaben; bestätigter Eingang setzt den Entwurf über den bestehenden Rückgabepfad zurück.
- iOS verwendet für die 120-/2000-Eingabegrenzen nun UTF-16-Längen wie Android und die serverseitige Zeichenbasis. Der Server prüft weiterhin zusätzlich, unter anderem nach Trimmen; UI-Zähler ersetzen seine Validierung nicht.
- Anliegen sind in der Unterhaltung aufklappbar und bei geöffneter Vorschau in der Höhe begrenzt. Androids Kontext, Aktualisieren und E-Mail-Link scrollen mit dem Verlauf, statt feste Bildschirmhöhe vor den Nachrichten zu belegen. Die gemeinsame Chat-Eingabe bleibt darunter.
- iOS-Supportnachrichten verwenden jetzt dieselbe Sprechblasen-/Kopier-/Teilen-Darstellung wie der Nutzerchat; Android verwendet nun ebenfalls dessen Composer. Sendefreigabe, Entwurferhalt und Bestätigung bleiben beim bestehenden Store/ViewModel. Android nutzt bei seinem unspezifischen Busy-Signal eine neutrale Verarbeitung statt einer erfundenen Sendebestätigung.
- Unbekannter Gesprächsstatus heißt nicht automatisch „wartet auf Übernahme“. Bekannt übernommene Anfragen bleiben ausdrücklich manuell aktualisiert. Keine neue automatische Echtzeit-Verbindung, Pushfreigabe, Ende-zu-Ende-Verschlüsselung oder Antwortzeitgarantie implementiert.

## Für Owner und Supportverantwortliche

Zuweisung ist pro Ticket aufklappbar. Die eingegebene Supportkonto-ID gehört jetzt zur stabilen Kartenidentität und nicht mehr zu allen Zeilen zugleich. iOS behandelt sie weiter als technische Eingabe ohne automatische Großschreibung/Korrektur. Eigenzuweisung und gezielte Zuweisung verwenden dieselben bisherigen Callbacks und Rollenprüfungen.

„Anfrage schließen“ fragt auf beiden Plattformen ausdrücklich nach. Erst die Bestätigung ruft den bisherigen Schließenpfad auf; Abbrechen übermittelt nichts. Eine positive lokale Auswahl wird nicht als erfolgreicher Serverabschluss dargestellt. Die Anfrage wird dabei nicht gelöscht.

Moderation verwendet die gleiche Verwaltungswelt. Der Prüfablauf ist sichtbar als Prüfen → Begründen → Bestätigen gegliedert. Begründungsfelder verwenden die gemeinsame Eingabefamilie; iOS zählt die 500er-Grenze ebenfalls in UTF-16. Android hebt die Kontosperre destruktiv hervor und berücksichtigt die Tastatur. Die vorhandenen Bestätigungsdialoge, Report-ID-/Revision-Prüfungen, maximal fünf gemeldeten Nachrichten und Ownerrechte bleiben unverändert. Kein allgemeiner Zugriff auf private Chats.

## Katalog- und Videoeditoren

- Katalogübersichten erhalten die gemeinsame Shop-Markenbühne. iOS-Piece-/Kategorieeditoren zeigen den lokalen Entwurf ausdrücklich; Androids bestehende Katalogpflege zeigt ebenfalls einen Dirty-Hinweis und eine hervorgehobene Speicheraktion. Bereits gestartete Bilduploads sind ausdrücklich vom Speichern der Zuordnung getrennt.
- Androids Name-/Beschreibungsfelder verwenden die gemeinsamen Eingabeflächen. Generische Katalogrückmeldungen bleiben neutral, weil ihr State keine verlässliche Erfolgs-/Fehlerart trägt; es wird kein grüner Erfolg aus einem Ladeende abgeleitet. Der Meldungstext und bestehende Invalidierungs-/Bearbeitungsgates bleiben erhalten.
- iOS erklärt „Slug“ als Kurzkennung; Feldbindung und gespeicherter Schlüssel bleiben gleich. Der bestehende Bereichswähler erhält eine deckende Lesefläche statt Materialhintergrund.
- Die Videozuordnung verwendet einen deckenden gerundeten Bereich, expliziten Aufklappzustand und reduzierte Bewegung. Feldfolge auf beiden Plattformen: Songzuordnung, Kanal, Format, Kategorie, Artists, Songtitel. Ein Hinweis trennt lokalen Metadatenentwurf vom Speichern im übergeordneten Editor. Bestehende Song-/Artist-Mapping-Callbacks und Berechtigungen werden nicht neu definiert.

Wichtige Grenze: Androids Katalogpflege besitzt weiterhin nicht die gesamte Kategorie-, Preis-/Kosten-, Veröffentlichungs- und Finanz-CRUD-Breite des iOS-Adminbereichs. Ein neuer Kopf oder Button ersetzt diese Funktionen nicht. Das ist weiterhin eine Funktionsparitätsaufgabe, nicht als erledigt markiert.

## Für Entwickler

Fokussierte, SDK-freie Präsentationsblätter: native `SupportInboxHeader`, `SupportRequestCard`, `SupportConversationSummary` sowie iOS `SupportRequestDraftForm` und Android `SupportRequestComposerDialog`. Rootscreens binden Zustand und bestehende Callbacks; Services/Repositories, Stores/ViewModels, Backend und Rules bleiben unverändert. iOS-Karten setzen native Nebenaktionen auf Borderless, damit mehrere Buttons in einer List-Zeile nicht zu einer gemeinsamen Zeilenaktion werden. Die Gesprächsöffnung verwendet ein tatsächliches Navigationsziel.

Gemeinsame Markenassets, Bühnen, Eingaben, Aktionsflächen, Panel-/Radius- und Bewegungstokens statt neuer Frameworks oder Medien. Aufklappen/Fokus sind endliche Wechsel mit Reduced-Motion-Unterstützung, keine Daueranimation. Keine neuen Abfragen, Provideraufrufe, Preis-/Steuerberechnungen, Kostenlimits, Rollen oder Pushaktivierungen. Bestehende Laufzeitaktionen können bei späterer Verwendung weiterhin normale Kosten verursachen.

`scripts/check_support_editor_experience.mjs` ergänzt den statischen Qualitätslauf: begrenzte IO-freie Komponenten, echte Gesprächsziele, explizites Schließen, zeilengebundene Zuweisung, UTF-16-Eingabegrenzen, gemeinsame Chatkomponenten und scrollender Android-Kontext. Bestehende Größenlimits nicht angehoben. Das ist gezielte Quellprüfung, kein Interaktions-, Datenschutz- oder Sicherheitsnachweis.

## Prüfung und offene Abnahme

Erfolgreich: iOS-Debugbuild; Android-Debugkompilation/Detekt (14 Aufgaben, 10 Sekunden); kompletter lokaler statischer Qualitätslauf und `git diff --check`. Keine funktionalen Tests, Emulator-/Geräteprüfung, Nachrichten, Uploads, Moderationsentscheidungen, Käufe oder Modellaufrufe. iOS weiterhin mit bekanntem generischem DVTiPhonePlaceholder-Hinweis zur Betriebssystemversion; keine projektweite Warnungsfreiheit behauptet.

Protokolle: `/Volumes/SkyOS-Workspace/IDE/CI-2026-10-31/support-editors-{static,android,ios}.log`.

Offen bleiben gerenderter Plattformvergleich, Hell/Dunkel, große Schrift, Querformat, Tastaturwechsel, VoiceOver/TalkBack, lange Anliegen/IDs, mehrere parallele Zuweisungsentwürfe, Schließen/Abbrechen, Serverkonflikte, Antwortverlust, Rollenentzug und Kontowechsel. Neue Support-/Admintexte sind überwiegend deutsch; vollständige Lokalisierung und sämtliche Spezialeditoren — etwa Rechtstexte, Rollen-, KI-/Runtime- und Aboverwaltung — sind nicht mit diesem Pass abgeschlossen. Vollständige visuelle oder funktionale 1:1-Parität wird nicht behauptet.
