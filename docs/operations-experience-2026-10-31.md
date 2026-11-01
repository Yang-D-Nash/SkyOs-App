# Zusammenhängende Verwaltungs- und Servicewege

Stand: 31.10.2026. Lokaler Arbeitsstand auf `main` auf Yotta. Ergänzt den vorherigen Chat-/Profil-/Settings-Pass; keine Installation, kein Commit/Push, kein Storeupload oder Live-Rollout.

## Was Nutzer sehen

Bestellungen verwenden auf beiden Plattformen die gemeinsame Markenbühne und Shop-Lichtwelt statt einer separaten Verlaufsgrafik. Die vorhandenen Zähler beziehen sich ausdrücklich auf geladene Bestellungen; sie sind keine Zahlungsbestätigung. Status, Preise, Zahlungsabgleich, Seiteneinteilung und Detailziele bleiben unverändert.

Mitteilungen bekommen dieselbe Bühnenfamilie. Bei vorhandenen Einträgen bleibt die Überschrift kompakt. Kategorie-Schalter sind aufklappbar, damit nicht ständig das ganze Einstellungsformular vor dem Verlauf steht. Ungespeicherte Änderungen samt Speichern/Verwerfen bleiben außerhalb des aufgeklappten Bereichs sichtbar. Einklappen verwirft und speichert nichts.

Eine noch nicht geladene Versandfreigabe wird als unbekannt angezeigt, nicht als gesperrt oder erlaubt. Systemerlaubnis, Kategorien und Serverfreigabe bleiben verschiedene Voraussetzungen. Das Öffnen oder Aufklappen startet keinen Pushversand. Vorhandene Filter-, Gelesen-, Öffnen- und Nachladeaktionen bleiben erhalten.

## Was Owner und Admins sehen

- Owner-Hub: Marken-Kontextkopf, anschließend der vorhandene Agent-/Briefing-Einstieg. Die noch nicht angebundenen Kennzahlkarten sind unter einer ausdrücklich so beschrifteten, zunächst geschlossenen Übersicht erreichbar. Fehlende Daten bleiben Striche, nicht Nullwerte. Öffnen dieser Übersicht lädt keine neuen Kennzahlen. Die Roadmap ist ausdrücklich als geplant/nicht aktiv gekennzeichnet.
- Abwicklung: gemeinsame Kontextkarte mit Bestellreferenz und Hinweis auf die externe manuelle PODpartner-Bestellung. Diese Ansicht bestellt und bezahlt weiterhin nichts.
- Kundenvorschau: eigener ruhiger Bereich mit ausgewähltem Status und eingegebener Sendungsnummer. Die Beschriftung macht deutlich, dass erst bestätigtes Speichern aktualisiert. Private Kosten und Lieferantenreferenzen werden nicht an diese neue Vorschau-Komponente übergeben. Das ist kein neuer Sicherheitsnachweis der gesamten Bestellarchitektur.
- Hauptaktion „Änderungen dokumentieren“ und nachgeordnetes „Gespeicherten Stand neu laden“ stehen untereinander und sind visuell unterscheidbar. Bestehende Busy-/Loaded-/Dirty-Freigaben, Konflikt-/Verwerfungsdialoge und Rückmeldungen bleiben maßgeblich.
- Androids Abwicklung berücksichtigt Systemleisten und Tastatur und nutzt die gemeinsamen gerundeten Eingabeflächen. Keine neue globale schwebende Leiste, die Inhalte überdeckt.

## Technische Grenzen

Neue fokussierte UI-Blätter: native `NotificationInboxHeader` und `FulfillmentPresentationCards`; Android `OrdersOverviewCard` aus dem großen Bestellroot ausgelagert. Gemeinsame `BrandHeroSurface`/`BrandHeroCard`, Markenassets, Farb-/Form-/Bewegungstokens werden wiederverwendet. Neue Aufklappwechsel respektieren reduzierte Bewegung; keine endlosen Effekte, neuen Medien oder Frameworks.

ViewModels/Stores, Services/Repositories, Zahlungs-/Steuer-/Margen-/Revisionslogik, Backend, Rules und echte Daten wurden in diesem Pass nicht geändert. Die Android-Aktualisieren-Schaltfläche ist während ungespeicherter Kategorieänderungen zusätzlich deaktiviert; der bestehende Store-/ViewModel-Schutz bleibt bestehen. Keine neue Billinganbindung, Kostenabfrage, Kontingentänderung oder Eurodeckel-Zusage. Bestehende Laufzeit-Lese-/Schreibaktionen können bei späterer Benutzung weiterhin ihre üblichen Kosten verursachen.

`scripts/check_operations_experience_boundaries.mjs` ist im lokalen statischen Qualitätslauf registriert. Er prüft gezielte Quellverträge für kleine SDK-freie UI-Blätter, kompakte gefüllte Postfächer, explizite Kategorieentwürfe, unbekannte Versandfreigabe und die Parameter der Kundenvorschau. Größenlimits der bestehenden Roots wurden nicht angehoben. Statische Textverträge sind keine Laufzeit- oder Zugriffssicherheitsprüfung.

## Nachweise

- iOS-Debugbuild erfolgreich, ohne Start/Installation. Der bekannte generische DVTiPhonePlaceholder-Hinweis zur Betriebssystemversion bleibt; keine projektweite Warnungsfreiheit behauptet.
- Android-Debugkompilation und Detekt erfolgreich: 14 Aufgaben, 17 Sekunden; im abschließenden Protokoll keine Compilerwarnung.
- Gesamter lokaler statischer Qualitätslauf und `git diff --check` bestanden. Keine funktionalen Tests, Emulator-/Geräteabnahme, echten Nachrichten, Pushs, Käufe, Uploads oder Modellaufrufe.
- Protokolle auf SSD: `/Volumes/SkyOS-Workspace/IDE/CI-2026-10-31/operations-experience-{static,android,ios}.log`.

## Offen

Gerenderte Hell-/Dunkel-/Großschrift-/Tastatur-/Querformat- und VoiceOver-/TalkBack-Abnahme auf beiden Plattformen; Langreferenzen, lange Trackingnummern, Aufklappen mit ungespeicherten Änderungen, echte Speicher-/Konflikt-/Netzwerkfehler und Leistung. Neue Service-/Abwicklungs-Kopftexte haben Deutsch/Englisch; bestehende und manche Ownertexte sowie weitere Sprachen bleiben unvollständig lokalisiert. Nicht jeder Spezial-/Admineditor oder Support-Unterpfad wurde in diesem Pass überarbeitet. Gemeinsame Bildsprache ist umgesetzt, vollständige visuelle, Navigations- oder Funktionsparität nicht nachgewiesen.
