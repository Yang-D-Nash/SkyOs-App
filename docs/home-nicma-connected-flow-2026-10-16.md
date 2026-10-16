# Home → Studio → Musik: verbundener Nutzerweg

## Bestätigte Probleme und Änderungen

HomeServicesOverview leitete Studio ebenso wie Video/Appentwicklung ausschließlich zum allgemeinen Projektentwurf. Jetzt öffnet die Hauptaktion das bereits vorhandene NICMA-Studioangebot, sofern der Home-Router diesen Einstieg anbietet. Der Projektentwurf bleibt als klar benannte Nebenaktion verfügbar. Ohne Studioziel bleibt der bestehende Entwurfsweg erhalten; keine tote Schaltfläche ergänzt. Der vorhandene Artist-Routenkanal erkennt die explizite NICMA-STUDIO-Anforderung und öffnet die NICMA-Oberfläche statt eine falsche 22-Artistseite anzulegen/anzuzeigen. Keine Firebase-Mutation.

Der NICMA-Bereich nutzte eine einzige ArtistPageView-Identität für zwei Profile mit jeweils eigenem Bearbeitungs-, Track- und Medienzustand. NicmaProducerView bindet die View-Identität jetzt an das gewählte Profil. Bestehendes onDisappear pausiert den Hero-Player. Dies verhindert die Weiterverwendung alter lokaler UI-Zustände beim normalen Profilwechsel; laufende Serviceantworten/Upload-Konflikte sind dadurch nicht pauschal auditiert.

Der neue reine Präsentationsbaustein NicmaProfileSwitcher erklärt die beiden Ziele als „Musik & Künstler“ und „Studio & Leistungen“, zeigt Beschreibungen und explizite Auswahlmarkierung statt rein dekorativem Punkt. Während aktiver Bearbeitung ist der Profilwechsel gesperrt, mit Hinweis auf Speichern/Verwerfen. Aktiven Bereich erneut auswählen löst keinen Wechsel aus. Mindest-Touchflächen, flexible Texthöhe, Auswahltraits, Haptik und reduzierte Übergangsbewegung über vorhandene Motion-Funktion erhalten. Kein neues Framework.

Deutsche Settings-Bereichsnamen von „Experience Layer / Personal / Studio / Command“ auf „Einstellungsbereich / Mein Konto / Meine Werkzeuge / Verwaltung“ geändert. Nur Sprache, keine Rechteänderung. Technische Detailtexte und andere Sprachen bleiben weitere Arbeit.

## Grenzen

Dies ist ein zusammenhängendes Home-/Musik-/Studio-Paket, nicht die gesamte App. Andere Home-Anfragewege, tatsächlicher Anfrageversand, Video, Konto-/Artist-Zuordnung, KI, Nutzerchat und Kundenkauf benötigen eigene vollständige Abnahme. Artistberechtigungen unverändert. Editieren/Upload bei Kontowechsel, ungespeicherte Änderungen beim Schließen außerhalb des Profilwechslers und Providerwiedergabe bleiben gesondert zu prüfen. Neue deutsche Texte in Präsentationskomponenten benötigen noch Übersetzungen. Keine neuen automatischen Tests laut Betreiberentscheidung; keine funktionale Geräteabnahme, Installation oder Cloud-/Storeveröffentlichung. Arbeit auf main; keine Commits/Pushes.

## Prüfungen

Screen-/Settings-Komponentengrenzen, `git diff --check` und deutsche Strings-Syntax erfolgreich. Finaler signierter iOS-Debug-Build erfolgreich: `/tmp/skyos-home-studio-flow-20261016.log`, `BUILD SUCCEEDED`. Kein Nachweis funktionaler oder visueller Abnahme.
