# Rechtliche Identität, Pseudonyme und Produktionscredits

## Lokale Korrektur

Der vom Owner bestätigte Betreibername ersetzt den abweichenden bisherigen Standard in beiden nativen Legal-/Rechnungskonfigurationen, Rechnungs-Kontaktfallbacks und lokalisierten Editorbeispielen. Frühere exakte Standardwerte bleiben ausschließlich als Migrationserkennung erhalten; individuelle Konfigurationen werden nicht pauschal überschrieben. Auch der bisherige vollständige Impressumsstandard mit E-Mail/Telefon wird als Altwert erkannt. Die bestehende Anschrift wird nicht verändert oder an neue Dienste übertragen.

Kein serverseitiger Rechnungsdatensatz, bestehendes Rechnungsdokument, Firebase-Konfiguration, Storeeintrag oder veröffentlichter Rechtstext wird damit geändert. Der Backend-Rechnungsaussteller liest weiterhin seine eigenen Einstellungen. Ein korrigierter Client-Fallback ist kein Nachweis korrekter Live-Rechnungen.

## Getrennte Ebenen

- Rechtlicher Betreiber und Rechnungssteller: bestätigte rechtliche Angaben, nicht ausschließlich eine Künstler-/Geschäftsbezeichnung. Rechtsform, exakte behördliche Schreibweise und Geschäftsanschrift vor Veröffentlichung abgleichen.
- Öffentliche Produktionsmarke: Skydown / Yang D. Nash gemäß den gewünschten und werkbezogen bestätigten Credits.
- Mix und Master: Nicma Music gemäß Ownerklarstellung; nicht automatisch dieselbe Rolle wie Filmproduktion, Recording, musikalische Komposition oder Rechteinhaberschaft.
- Pseudonyme/maskierte Mitwirkende: eigenständige öffentliche Identitäten. Keine öffentliche Aliasverknüpfung, Kontozuordnung oder KI-Bestätigung einer dahinterstehenden Person. Auch diese Dokumentation enthält bewusst keine entsprechende Zuordnung.

Eine allgemeine Aussage über den eigenen Produktionsumfang wird nicht ungeprüft als Alleincredit auf jedes alte Werk geschrieben. Werkbezogene Mitwirkende, Fremdmaterial und abweichende Rollen bleiben zu prüfen. Credits ersetzen keine Nutzungsrechte, Einwilligungen oder Vereinbarungen.

## KI-Verhalten

Beide lokalen Standard-Hilfetexte enthalten keine fest eingebettete Betreiberanschrift mehr, sondern verweisen auf das aktuelle Impressum bzw. dessen Live-Facts. Fehlende Angaben dürfen nicht aus Modellwissen ergänzt werden. Zusätzlich sind Pseudonymtrennung und getrennte Produktions-/Mix-/Master-Credits vorgegeben. Bestehende serverseitige bzw. Owner-angepasste Prompts werden nicht überschrieben. Promptvorgaben allein sind keine technische Anonymitätsgarantie; Retrieval, Profile, Medienmetadaten und vorhandene Veröffentlichungen sind gesondert zu prüfen.

## Rechtliche Freigabe bleibt offen

- [§ 5 DDG](https://www.gesetze-im-internet.de/ddg/__5.html): Betreiberidentifikation, Niederlassungsanschrift und Kontaktangaben sind im einschlägigen geschäftlichen Angebot erforderlich. Ein Markenname allein ersetzt die Anbieteridentität nicht.
- [§ 14 UStG](https://www.gesetze-im-internet.de/ustg_1980/__14.html): Für reguläre Rechnungen sind unter anderem vollständige Ausstellerangaben und steuerliche Pflichtfelder zu beachten. Das bestehende Backend sperrt die automatisierte Rechnungserstellung ohne Steuerkennung und ausdrückliche Ownerprüfung; diese Schranken bleiben unverändert.
- [§ 31 UrhG](https://www.gesetze-im-internet.de/urhg/__31.html): Nutzungsrechte sind eigenständig zu behandeln; eine Namensnennung oder ein Sociallink ist keine Lizenz.
- Impressum, Datenschutzhinweise (insbesondere YouTube/Spotify, Chat und KI), Verbraucherinformationen, Widerruf, Lieferangaben, Bild-/Musikrechte, Kontaktwege und tatsächliche Rechnungsabläufe benötigen eine zusammenhängende Freigabe. Keine pauschale Aussage „rechtssicher“ aus diesem Patch.

Keine zusätzliche Privatadresse, Steuerkennung oder Pseudonym-Identitätszuordnung in diesem Bericht hinterlegt. Kein Deploy, keine Installation und keine funktionalen Tests.

Verifikation: vollständiger unsignierter iOS-Debug-Build und Android `compileReleaseKotlin` erfolgreich; bestehende gerätefreie Qualitätsprüfungen bestanden. Neuer Guard `check_legal_identity_boundaries.mjs` prüft Plattformkonsistenz der Standardidentität und die ausdrücklich gesetzten Promptgrenzen, nicht Modellverhalten oder rechtliche Zulässigkeit.
