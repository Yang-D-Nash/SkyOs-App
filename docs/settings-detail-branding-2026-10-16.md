# Settings-Details: Marken- und Modularitätspaket

PaymentProviderSettingsCard, StripeBackendSecretsCard, BankTransferSettingsCard, SettingsArtistPageCard und SettingsArtistPageCreateCard sind aus SettingsView in eigene SwiftUI-Dateien ausgelagert. Die Komponenten erhalten Werte, Bindings und bestehende Callbacks; kein neuer Datenzugriff oder Netzwerktransport.

Gemeinsame ruhige Paneloberflächen, Markentitel und semantische Überschriften ersetzen lokale Definitionen. Aktions-/Statusgruppen passen sich Accessibility-Schrift an. Artist-Namensfelder verwenden die gemeinsame Fokus-/Kontrastdarstellung und behalten Wortkapitalisierung sowie deaktivierte Autokorrektur. Die vorhandene 64-Zeichen-Behandlung bleibt unverändert. Die Editorauswahl zeigt lange Namen mehrzeilig, wechselt bei Accessibility-Schrift auf eine Spalte und trägt den Selected-Trait. Selektionsregeln für NICMA/22 und Save-/Deletecallbacks bleiben erhalten.

IBAN/BIC nutzen eine technische Tastatur ohne automatische Korrektur. Keine neue Bankvalidierung oder Zahlungsfreigabe. Der textbasierte Statusvergleich „Verbunden“ ist bestehende Legacylogik und bleibt offen. Angaben zum Secret-Transport sind bestehende UI-Texte, kein hier erbrachter Nachweis des Backendverhaltens.

Admin-Workspace-Sheets verwenden die gemeinsame Administration-Lichtwelt. Gesperrt-Hinweise nutzen lesbare Textfarben und ruhige Kontrastflächen statt weißer Schrift auf durchscheinendem Rot. Rollenübersicht und Kontokarten erhalten konsistente Überschriften; Kontolimitfelder stehen bei großer Schrift untereinander. Rollen-/Ownergates und Kostenlimits unverändert.

Der Settings-Guard umfasst die fünf neuen Komponenten mit eigenen Größen-/Layergrenzen. Die Rootobergrenze sinkt von 6.800 auf 6.300 Zeilen. Ein Text-Falschpositiv bei „Firestore. Live or test keys…“ wurde durch Prüfung tatsächlicher Member-/Aufrufsyntax statt beliebiger Punkte nach SDK-Namen korrigiert. Guards bleiben gezielte statische Prüfungen, keine vollständige Abhängigkeits- oder Sicherheitsanalyse.

Keine funktionalen Tests, Installation, Cloudveröffentlichung, Git-Übertragung oder Androidänderung. Visuelle Abnahme bei Hell/Dunkel, großer Schrift und langen Namen sowie Speicher-/Sitzungswechselabläufe bleiben offen.

Verifikation: finaler generischer iOS-Debug-Build erfolgreich (`/tmp/skyos-iphone-20261015.QGZGEM/settings-detail-brand-final-ios.log`, BUILD SUCCEEDED). Alle sechs Boundaryguards, JavaScript-Syntaxprüfung des Settings-Guards und Git-Whitespaceprüfung erfolgreich. SettingsView umfasst nach diesem Paket 6.255 Zeilen und bleibt eine große Legacy-Orchestrierungsdatei. Änderungen lokal auf main, ohne Commit/Push.
