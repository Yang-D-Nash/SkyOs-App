# Android-Support: natives Gegenstück zum iOS-Vertrag

## Umsetzung

Separates Supportmodul mit SDK-freien Records/Repositoryvertrag, accountgebundenem Firebase-Callableadapter, eigener ViewModel und Compose-Liste/Gespräch/Formular. Navigation aus dem Messenger: Kontakt & Support für angemeldete Konten, zugewiesener Arbeitsplatz für Owner/Admin, Support-Eingang für Owner. UI-Zugänglichkeit ist keine Berechtigung: unverändertes Backend autorisiert Queue, Assign, Take und Messagezugriffe. Kein allgemeiner Zugriff auf private Nutzerchats, keine direkten Firestorewrites oder zusätzlichen Listener.

Abgeglichene Aktionen: listMine/assigned/queue, create mit stabiler ID bis bestätigter Listenaktualisierung, revisionsgebundenes assign/take/close, messages mit Cursor, send mit stabiler ID bei unbestätigter Wiederholung. Senden nur bei serverseitigem canSend; bestätigte Nachrichten werden lokal ergänzt, ohne einen bestätigten Send bei nachfolgendem Readfehler als fehlgeschlagen auszugeben. Umfang: letzte 30 Tickets, ältere Nachrichtenseiten, Melden von Fehlern und E-Mailalternative. Konto- und Queuebindung der ViewModel über separate Keys. Manuelle Aktualisierung wie iOS; weder sofortige Antwort noch Live-Support/Push zugesichert.

## Verifikation und Grenzen

Chat-Schichtenguard um Support-Domain/State/UI und Callable-only-Transport erweitert. Whitespace und Shopstatik geprüft. Vollständiger Android-Debug-APK-Build erfolgreich (assembleDebug, Exit 0, 58 Tasks). iOS in diesem Paket unverändert; erfolgreicher Build aus dem vorigen Paket gilt nicht als neue funktionale Abnahme. Keine funktionalen Tests, Nachrichtentexte, Kontoänderungen, Cloud-/Rules-/Flagänderung, Installation oder Storeeinreichung. Bestehende lokale Änderungen bleiben erhalten; Arbeit auf main, kein neuer Commit/Push.

Offen: native Geräte-/Mehrgeräte-/Offline-/Sessionwechselabnahme, Dialoge bei großer Schrift, vollständige Lokalisierung und visuelle Gleichheit. Owner-Chatmoderation und Operationsdashboard sind noch nicht auf Android nachgezogen. Support-Echtzeit ist auf beiden Plattformen nicht Bestandteil dieses Pakets. Realtime-Nutzerchatrollout und seine Readkostenprüfung bleiben separat offen. Vorhandener KI-Server bleibt unverändert.
