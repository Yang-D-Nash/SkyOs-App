# Sourcecheckpoint und Speicherbereinigung

Ziel: den tatsächlichen lokalen Entwicklungsstand auf main sichern, mit GitHub abgleichen und zusätzlich auf dem verfügbaren APPS-Laufwerk archivieren. Kein App-/Cloud-/Storeupdate, keine Datenbanklöschung und keine neue Funktionsentwicklung. Der Owner prüft anschließend selbst und entscheidet über das nächste Update.

## Warum ein zusätzlicher Checkpoint nötig ist

Nach e9afb09 lagen ältere KI-Texttransport-/Kostenrichtlinien und native Versionsvorbereitungen noch uncommitted vor. Sie gehören zum tatsächlichen Arbeitsstand und werden jetzt zusammenhängend als Quellstand gesichert. Quellcodeversionierung ist kein erneuter Modell-, Preis-, Rules- oder Functionsrollout. Die lokalen Versionen 1.0.7/10059 bleiben ungeprüfte Storekandidaten, keine Zusage eines freien Buildslots oder signierten Releaseartefakts. Ein inzwischen nicht mehr verwendeter Streamingimport wurde entfernt.

Prüfung in diesem Schritt: Backendsyntax und vorhandene statische Qualitäts-/Konfigurationsprüfer, Source-/Secretmusterprüfung, Git-Whitespaceprüfung. Keine zusätzlichen funktionalen KI-, Emulator- oder Kaufläufe. Die bisherigen gezielten Nachweise und offenen Gesamt-CI-/Storepunkte bleiben eigene Prüfstände. Nach der Bereinigung wird nicht sofort neu gebaut, weil das die entfernten Caches wieder erzeugen würde.

## Sicherungsumfang

Zusätzliche Offline-Sicherung: vollständiges Git-Bundle einschließlich Commitverlauf und Quellarchiv aus versionierten sowie nicht ignorierten Dateien, mit Restoreanleitung und SHA-256-Prüfsummen. GitHub ist eine weitere Kopie, kein Ersatz für uncommittete oder ignorierte lokale Daten. Das APPS-Laufwerk ist vorhanden; ein Laufwerk namens JTSSD war nicht gemountet. Vorhandene APPS- und Yotta-Inhalte bleiben unberührt.

Nicht im Quellarchiv: ignorierte Umgebungsdateien, Signing-/Zugangsschlüssel, lokale Firebasekonfigurationen soweit ignoriert, Keychain, SDKs, Dependencies, Buildcache, Release-/Xcodearchive und Cloud-Datenbanken. Diese Originale werden nicht gelöscht; es handelt sich nicht um ein vollständiges Mac-/Secrets-/Firestorebackup. Der externe Datenträger ist kein durch diese Aktion verschlüsseltes Tresorvolume. Private Source-/Ownerdokumentation deshalb wie vertrauliche Geschäftsdaten behandeln.

## Eng begrenzte Bereinigung

Nur regenerierbare Zwischenprodukte dieses Projekts: androidApp/build, shared/build, build, .gradle und die identifizierte Skydown_App-DerivedData. Keine globalen Gradle-/SDK-/Simulatordaten oder anderen Projektcaches entfernen. Quellcode, Git, Medien, lokale Geheimnisse und Releasearchive bleiben lokal erhalten. Keine aktiven fremden Buildprozesse stoppen.

Vorher werden vorhandene Android-Outputs einschließlich APK/AAB/Mapping sowie der vorhandene intermediäre Releasebundle und iOS-Releaseprodukte in .local-preserved-artifacts auf demselben Mac verschoben und zusätzlich separat archiviert. Die Originale werden dadurch nicht als freigegebene oder zum aktuellen Code passende Releaseartefakte ausgezeichnet; insbesondere ältere APK/AABs bleiben als ältere Dateien erkennbar. Xcode-Archives und Signingmaterial bleiben an ihrem bisherigen Ort.

Nach erfolgreicher externer Quell-/Git-Sicherung werden nur die exakt geprüften Cacheverzeichnisse endgültig entfernt. Sie lassen sich durch neue Builds regenerieren, werden aber nicht als Geheimnisse enthaltende Cachekopien auf einem unverschlüsselten ExFAT-Laufwerk verteilt. Releaseprodukte bleiben gesondert erhalten. Der externe Stick dient als Archiv, nicht als neues aktives Entwicklungsverzeichnis; tar erhält Dateinamen und Symlinks auch auf ExFAT. Ergebnisse und tatsächlicher Backupordner werden bei der Übergabe genannt.
