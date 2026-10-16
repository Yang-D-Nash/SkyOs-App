# Screenübergreifendes Integrationspaket

Status: Quelltextintegration. Kein Nachweis einer vollständig modernisierten oder releasefertigen Gesamt-App.

## Konkreter Umfang

| Bereich | In diesem Paket umgesetzt | Noch offen |
| --- | --- | --- |
| Login/Registrierung | Vorhandener Premium-Feldtyp auf gemeinsame FieldTokens/FieldSurface, Fokus und Accessibility-Label umgestellt; API/IDs erhalten | Authabläufe, Fehlermeldungen und Layout auf Gerät |
| Checkout/Kontakt | Vorhandene Premium-Feldnutzer erben dieselbe Grundlage, technische Keyboard-/Content-Type-Konfiguration erhalten | Kauf-/Adressvalidierung und sämtliche Checkout-Sonderfälle |
| Profil | Aktivität auf Disclosure, KI-Datenfreigabe auf ToggleRow, Eingaben während Save gesperrt; adaptive Dashboard-/Historienzeilen; vier UI-Module für Status, Identität, Grid und Viewer | Sitzungs-/Upload-/Löschabläufe, visuelle Kontraste insbesondere bestehender Hero-Pills |
| Galerie | Viewer-Lade-/Fehleranzeige auf StatePanel, Retry/IDs erhalten, Titel bei großer Schrift ungekürzt | Bilder tatsächlich laden, große Titel/Caption und Screenreader auf Gerät |
| Musik | Beide Artist-Leerzustände auf StatePanel mit Suchleeren-Aktion, vorhandene IDs erhalten | Such-/Player-/Artistnavigation sowie weitere Medienkarten |
| Video | Leere Bibliothek und Equipment mit StatePanel; bestehende Rollenunterschiede erhalten | Player-/Embed-/Upload-/Admin-Details; kein neuer Playback-Mechanismus |
| KI/Bot und Agent | Gemeinsame Nutzungs-/Alternativ-/Wartehinweise, Pausiert-Zustand auf StatePanel; gemeinsame adaptive Abo-Infokarte und gemeinsames Abo-Sheet mit Kompatibilitätseinstiegen | Composer/Anhänge/Social-Optionen, umfangreiche Task-/Notizflächen und Kosten-/Autorisierungsabnahme |
| Support | Felder/Message/Fehler auf gemeinsame Komponenten, AutoFill-Content-Types erhalten; Form/Schließen während Submission gesperrt und submitted Draft eingefroren | Konto-/Antwort-/Netzwerk-/Abbruchfälle und unsaved-discard-Konzept |
| Produktionsanfrage | Lead-Sheet/Formbausteine separat, gemeinsame Felder/Status/Toggle; adaptive Summary ohne künstliches Schrumpfen; Form/Schließen während Submission gesperrt; Motion-Fallback | Übrige Rechner-Schritte, Übermittlung, Zustimmung/Fehlerabläufe auf Gerät |

## Architektur und Semantik

Der bestehende SkydownPremiumTextInput wurde aus der großen Button-Datei gelöst. Er behält Icon-/Accent-/Secure-/Zeilen-/Identifier-Konfiguration, nutzt nun aber gemeinsame Fokus-/Kontrast-/Disabled-Tokens statt einer separaten Gradient-/Randdefinition. TextContentType ist explizit durchreichbar. Kein neuer globaler UI-State, keine Provider-/Firebase-Aufrufe im Designsystem.

Die sechs bisherigen lokalen Upgrade-/Alternativ-/Retrykarten von Bot/Agent wurden durch drei gemeinsame Präsentationsbausteine ersetzt. Sie zeigen nur vorhandene Backendangaben; kein Timer, automatischer Retry, Budgetdeckel oder Upgradezwang hinzugefügt. Membership-Preistext und Kauf-/Restore-/Manage-Callbacks bleiben an den bestehenden Storefront-/Featurevertrag gebunden. Die gemeinsame Darstellung beweist weder Entitlements noch Kaufkorrektheit.

Die Kontaktfreigabe der Produktionsanfrage behält ihren bisherigen Erklärungstext und ihr Binding; keine fachliche oder rechtliche Erweiterung. Kalkulation und Steuersatz unverändert. Profil-KI-Freigabetext unverändert, keine neuen Datenübermittlungen.

## Verifikation und Grenzen

Finaler generischer iOS-Debug-Build erfolgreich (`/tmp/skyos-iphone-20261015.QGZGEM/remaining-screens-final-ios.log`, BUILD SUCCEEDED). Alle sechs statischen Boundaryguards, JS-Syntax des neuen Guards, Deutsch-/Englisch-Stringdateiprüfung und Git-Whitespaceprüfung erfolgreich. Rootgrößen nach dem Schnitt: Profil 878, Bot 1.553, Agent 3.269, Produktionsrechner 1.667 Zeilen. Diese Zahlen sind Strukturhinweise, keine Qualitätsprozente.

check_screen_components.mjs ergänzt fokussierte Größen-/Layergrenzen für neue Module und ausdrücklich nur Migrationsobergrenzen für die großen Rootdateien. Der Guard ist in der bestehenden Hygiene-CI verdrahtet, nicht auf GitHub ausgeführt. Vorhandene übrige Guards bleiben erhalten. Kein Guard ist eine funktionale/visuelle Sicherheitsabnahme.

Neue Titel/Hinweise sind Deutsch/Englisch ergänzt; weitere Sprachen nutzen den vorhandenen Fallback, bestehende überwiegend deutsche Anfrage-/Admintexte wurden nicht vollständig übersetzt. Preview-Code ist kein gerenderter UI-Nachweis.

Änderungen lokal auf main, kein Commit/Push, keine Test-Suite, Installation, externen Anfragen, AI-Runs, Käufe oder Cloud-Veröffentlichung. Android unverändert. Bestehende uncommittete Arbeit bleibt erhalten.

## Vor Abschluss der verbleibenden Screens

- Medien-Player/Detail-/Upload-/Adminzustände und KI-Composer/Task-/Notizflächen einzeln durchgehen.
- Umfangreiche Settings-Verwaltung und übrige Rechner-Schritte nicht als bereits zerlegt behandeln.
- Screenshot-/Geräteabnahme für Hell/Dunkel, große Schrift, Kontrast, Reduce Motion, lange Übersetzungen und alle Hauptnavigationen.
- Aktuellen Gesamtdiff konsolidieren, danach bewusstes Git-/Releasepaket. Keine Quelltextintegration mit Live-Release gleichsetzen.
