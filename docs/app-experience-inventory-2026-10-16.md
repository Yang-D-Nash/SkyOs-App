# Appweites Erlebnis: Inventar, Rollen und Umsetzung

## Geltungsbereich und Evidenz

Quelltextsichtung der iOS-App am 16.10.2026, keine funktionale Abnahme. Hauptanker: MainTabView, HomeView/HomeServicesOverview, MusicView, ArtistPageView, ArtistPagesStore, NicmaProducerView/StudioServiceMenu, VideoHubView, ShopView, ProfileView und SettingsView. Firestore-Regelquelle für Artist-Seiten gelesen, veröffentlichte Regelversion nicht abgeglichen. Android, alle Unterdialoge, echte Konto-Wechsel und laufende Provider nicht vollständig auditiert. Dieses Dokument ersetzt keine solche Prüfung. Keine Fertig-Prozentzahl.

## Vorhandene Einstiege und Nutzungsaufträge

| Bereich | Bestehender Einstieg / Ziel | Beobachtung aus Quelle | Nächste vollständige Abnahme |
| --- | --- | --- | --- |
| App-Hülle | Fünf Tabs: Merch, Musik, Home, Video, KI; Profil/Settings/Warenkorb als Modal | MainTabView vereinte Navigation und mehrere Featureoberflächen; Home ist initialer Tab, aber mittig in der Tabreihenfolge | Tabwechsel, Modalüberlagerung, Login-Rückkehr, Deep Links, Sitzung/Logout |
| Home | Marke, Medien, vier Leistungsbereiche, Owner-Workflows | HomeServicesOverview beschreibt Bild/Sound/digitale Produkte/Pieces; viele getrennte Einstiegsmöglichkeiten | Kunde versteht Angebot ohne technische Begriffe; jede Hauptaktion erreicht ein echtes Ziel; Ownerwerkzeuge nur berechtigt |
| Musik | Katalog → Künstler → Songs/Vorschau; Studio-Abzweig | Normaler Start `.catalog`, weitere alte Hub-Destination vorhanden; Artist-Rückweg bisher `.hub` | Suchen, auswählen, abspielen/fehlende Vorschau, externer Anbieter, Rückkehr ohne Kontextverlust |
| Artist-Seite | Inhalt, Medien, Links; zugeordnete Bearbeitung | `editorUids`, canEdit und Ownerzuordnung existieren. Source-Rules erlauben Erstellen/Löschen Owner; zugeordnete Updates ohne Identitäts-/Zuordnungsänderung | Owner weist registrierten Account zu; genau dieser Account bearbeitet nur erlaubte Seite; fremder Account nicht; Konflikt/Fehler sichtbar |
| NICMA / Studio | NICMA STUDIO als Standard; NICMA-ArtistPage mit Profilwechsel, StudioServiceMenu | Studioangebot und Künstlerdarstellung über ArtistPage verbunden; Servicepreise redaktionell, keine Buchung | Musikidentität und Angebot verständlich; Anfrage hat klaren Empfänger und bestätigten Abschluss; keine doppelte Pflege |
| Video | VideoHub + Equipment/Kollaboration/Clips | Große Featuredatei mit mehreren Verantwortlichkeiten; bestehende Provider-Einbettung | Clipwahl → Player → Fehler/Retry/externer Fallback; Wiedergabe bei Wechsel; keine verdeckten Controls |
| Shop | Kollektion → Produkt → Auswahl → Warenkorb | Kundenkatalog war bei geschlossenem Shop blockiert; im vorherigen Paket behoben. Datenabdeckung kein Einkaufsnachweis | Gast/Kunde sieht Farben/Größen; Bild/Preis passend; Mengenlimits; Warenkorb → Zahlung → bestätigter Status |
| KI | Bot/Agent, Verlauf und optionaler Workflowbereich | Technische Begriffe und Ausführungsoberfläche teilen sich zentralen Shell-Code | Fragen vs. Aktionen verständlich; Stream/Abbruch/Retry; Limits/Kosten; Ergebnisse lesen/teilen; kein fremder Verlauf |
| Nutzerchat | Noch kein abgenommener eigener Nutzerchat | Nicht mit KI-Chat gleichsetzen | Produktkonzept, Kosten, Datenschutz, Blockieren/Melden und Moderation vor Implementierung |
| Profil/Auth | Konto, Profil, Galerie; Authmodal | Eigene Featureoberfläche und zentrale Modalsteuerung | Login/Logout/Recovery/Löschen, Gästewege, Datenschutz, leer/geladen/Fehler; Rückkehr zur ursprünglichen Aufgabe |
| Einstellungen | Persönlich, Creatorbereich, Owner-Konsole | Rootpicker zeigt Creatorbereich jedem angemeldeten Konto; nicht automatisch ein Rechtefehler, aber Verständlichkeitsprüfung nötig | Kunde erhält verständliche Kontoeinstellungen; Artist seine Seite; Owner Administration; keine versehentlich globale Mutation |
| Bestellungen/Verwaltung | Kundenstatus, Ownerkatalog, manuelle Abwicklung | Bestehende Module getrennt; Sourcechecks keine Runtimeprüfung | Zahlung nicht mit Auftragserfolg verwechseln; Supportweg, Ownerbenachrichtigung, manuelle Produktion/Tracking/Reconciliation |

## Verbindliche Rollenmatrix (Ziel, nicht vollständig bestätigter Iststand)

| Fähigkeit | Gast | Kunde | Zugeordneter Artist | Owner / berechtigter Admin |
| --- | --- | --- | --- | --- |
| Öffentliche Inhalte/Produkte ansehen | Ja | Ja | Ja | Ja |
| Persönliche Daten/Bestellungen | Nein | Nur eigene | Nur eigene | Nur explizit berechtigter Verwaltungsumfang |
| Globale Inhalte/Katalog/Preise pflegen | Nein | Nein | Nein | Ja, entsprechend tatsächlicher Serverberechtigung |
| Artist-Inhalt bearbeiten | Nein | Nein | Nur zugeordnete Seite | Owner; weitere Adminrechte nur explizit beschlossen/abgesichert |
| Artist-Accounts zuordnen/Rollen ändern | Nein | Nein | Nein | Owner; bestehende Regeln nicht pauschal auf Admin erweitern |
| KI benutzen | Nach Produktfreigabe | Nach Entitlement/Limits | Nach Entitlement/Limits | Ebenfalls Kosten-/Sicherheitsgrenzen |

## Architektur-/Codebefunde

Vor diesem Paket: MainTabView 2.397 Zeilen, SettingsView 5.936, VideoHubView 3.578, HomeView 592, MusicView 423. Größe ist ein Wartbarkeitssignal, kein Fehlerbeweis. Keine willkürlichen Frameworkupdates aus einer UX-Forderung ableiten.

Im Paket: Musik-Shell aus MainTabView in ZweizweiTabView und MusicHubPresentation ausgelagert. Ein Feature besitzt jetzt seine Navigation/Präsentation, die zentrale Shell verdrahtet es. Artist-Rückweg auf Katalog vereinheitlicht. Weiter offen: alter Musik-Hub und seine Hilfsdarstellung, große KI-/Settings-/Videobereiche. Nicht lediglich Dateien aufteilen: Zustands- und IO-Verantwortung müssen jeweils geklärt werden.

ArtistPagesService hat NICMA-Sociallink-Spiegelung und save-then-delete beim Umbenennen. Diese gekoppelten Schreibwege benötigen gesonderte Konflikt-/Teilfehlersicht; keine unbelegte Atomizität behaupten. Keine Servermutation in diesem Paket.

## Reihenfolge der verbindlichen Arbeitspakete

1. **Orientierung und Wege:** Navigationsinventar vervollständigen, Rückwege/Modalzustand/Gast-Rückkehr konsistent, Kundenaktionen verständlich. Musik-Rückweg als erste Korrektur. Nicht alle Tabs sofort umsortieren oder bestehenden Zugriff umdefinieren.
2. **Rollen und Inhaltsbesitz:** Ownerzuordnung, Artistbearbeitung, Settingssichtbarkeit und tatsächliche Rules/Storage/Backendgrenzen gemeinsam prüfen. Keine Rechte aus UI-Sichtbarkeit ableiten.
3. **Home + Musik + NICMA:** Nutzer versteht Marke, Musik entdecken und Studioleistung anfragen. Eindeutige Hauptaktionen, weniger doppelte Einstiegsebenen, Inhalte aus einer Quelle.
4. **Video + Medien:** Auswahl, Wiedergabe, Providerfehler und Rückkehr als abgeschlossener Weg. Playerzustand und Equipment-/Kollaboration getrennt modularisieren.
5. **Shop + Bestellungen:** Vollständiger Verbraucherkaufweg einschließlich falscher/fehlender Variante, Mengen, Zahlungsabbruch und Support. Katalogimport nicht als Abschluss zählen.
6. **Profil + Einstellungen + Auth:** Persönliche Aufgaben ohne Administration; Gäste-/Kontowechsel und Datenschutz durchziehen.
7. **KI + Nutzerchat:** KI verständlich und kostengeschützt; Nutzerchat getrennt planen. Kein Chat-Button ohne tragfähigen Flow.
8. **Interaktionssystem:** Bestehende Motion-/Farbtokens konsolidieren. Auswahlfeedback, Speichern/Fehler, Übergang und Bestätigung pro obigem Flow integrieren. Keine dekorative Bewegung als Ersatz für fehlende Funktion. Reduce Motion und große Schrift erhalten.

## Definition „fertiger Nutzerweg“

Einstieg → verständliche Aktion → unmittelbare sichtbare Rückmeldung → Ergebnis oder handlungsfähiger Fehler → nachvollziehbarer Rückweg. Gilt in Hell/Dunkel, mit VoiceOver/großer Schrift, bei Gast/erlaubtem Konto und ohne Verwaltung für Kunden. Lade-/Leer-/Fehlerzustand getrennt; asynchrone Antworten an Konto und aktuelle Aufgabe binden. Kein Weg ist durch Kompilierung allein abgenommen.

## Nachweisführung

Dieses erste Paket: Shop-, Settings- und Screen-Komponentengrenzen sowie `git diff --check` erfolgreich. Finaler signierter iOS-Build erfolgreich (`/tmp/skyos-app-experience-shell-final-20261016.log`, `BUILD SUCCEEDED`). Keine Testsuiten, Installation, Cloudmutation, Commits oder Pushes.

Je Paket: Quellen/Änderungen, Rollenwirkung, Daten-/Kostenwirkung, statische Prüfung, Build, Installation, Betreiberabnahme separat dokumentieren. Auf Nutzerwunsch keine Testsuiten; fehlende funktionale Prüfung bleibt sichtbar. Keine Cloud-/Storeveröffentlichung oder neue Installation ohne passenden Auftrag. Dieses Paket ist Beginn der appweiten Überarbeitung, keine Vollständigkeitsbehauptung für alle Screens.
