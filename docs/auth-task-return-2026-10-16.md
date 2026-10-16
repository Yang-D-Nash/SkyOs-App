# Anmeldung: Aufgabenbezug und gemeinsame Abschlussbehandlung

## Umgesetzt

LoginView bietet einen optionalen Abschlusscallback. Passwort-ViewModel und tatsächliche AuthManager-Sitzungsänderung laufen in denselben einmaligen Abschluss: erst bei vorhandenem User-ID-Kontext, dann Callback und Schließen. Bestehende Aufrufer bleiben durch optionalen Parameter kompatibel. Dies berücksichtigt auch Anmeldewege, deren Abschluss nicht nur im lokalen Passwort-ViewModel signalisiert wird. Keine Identität oder Rolle wird dadurch vergeben.

Die zentrale App-Shell merkt beim Loginaufruf ein zuvor aktives Warenkorb-, Profil- oder Einstellungsmodal als Rückkehrziel. Nach bestätigtem Abschluss wird dieses auf iPhone/iPad erst im Sheet-onDismiss erneut angefordert; beim Desktopinspektor ohne Sheet separat behandelt. Anmeldung aus einem Hauptbereich behält den zugrunde liegenden Tab und erzeugt kein künstliches Modalziel. Der zentrale Warenkorb-Gastzugang verwendet nun den Kontext `.cart` statt `.standard`. Keine automatische Bestellung, Zahlung, KI-Anfrage oder Rollenänderung.

Musik-Login nutzt einen neuen neutralen Textschlüssel: Kontoanmeldung und weiterhin mögliches Gastentdecken, kein unbelegtes Favoriten-/Verlaufsversprechen. Deutsch und Englisch ergänzt; übrige Sprachen nutzen vorerst den englischen Fallback. Alte ungenutzte Übersetzungsschlüssel sind noch nicht global bereinigt.

## Grenzen

Rückkehr hier nach erfolgreicher Anmeldung, nicht nach Abbruch. Kein generelles Taskresume über Prozessneustart, beliebige Deep Links oder beliebig tiefe Sheets. Neu erstellte CartView kann lokale Formularentwürfe neu initialisieren; daher keine Behauptung exakter Formzustandswiederherstellung. Lokale Logins in Cart-/Settings-internen Sheets behalten ihre eigenen bestehenden Präsentationswege. Social-/Registration-Sheets, Callback-/Dismissreihenfolge, Loginabbruch, erneut bestätigte Sitzung und Desktopinspektor müssen funktional geprüft werden. Die lokale Callback-/Sitzungsprüfung ersetzt keine Backendautorisierung.

Keine Testsuiten, Installation, Nachricht, Cloudmutation, Zahlung, Commit oder Push. Arbeit auf main. Statische Screen-/Shop-/Settingsgrenzen, deutsche/englische Strings-Syntax und `git diff --check` erfolgreich. Finaler signierter iOS-Debug-Build erfolgreich (`/tmp/skyos-auth-task-return-final-20261016.log`, `BUILD SUCCEEDED`). Keine funktionale oder Sicherheitsabnahme.
