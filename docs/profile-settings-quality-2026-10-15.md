# Profil und Einstellungen: adaptive Kontodarstellung

iOS Profil: Rollen-/Planzeile, Avatar-/Identitätsblock und externe Links werden bei Accessibility-
Schriftgröße vertikal. Benutzername nutzt semantischen Title-Stil/Heading statt fester 28 pt.
Bio verwendet Body-Schrift und entfällt bei großer Schrift nicht nach zwei Zeilen. Profil-
Uploadstatus verwendet denselben StatePanel wie andere Ladezustände. Keine neue Uploadlogik.

Konkrete Korrektur: Linkzählung addiert Instagram und WhatsApp unabhängig. Zuvor ergab die
ternäre Verknüpfung bei nur WhatsApp null statt eins. Keine Änderung der Zieladressen.

SettingsUtilityRow: gemeinsame Shortcutzeile erhält umbrechende Subheadline-Labels und 44-pt-
Mindesthöhe; bei großer Schrift vertikal. Alle vorhandenen Aktionen bleiben an ihren Callbacks.

Offen: Header-Overlayaktionen im Profil (mögliche Konkurrenz bei sehr großer Schrift), komplette
Editierformulare, Gallery-Detail, SettingsAdminWorkspaceListRow, kontobezogene Feedback-Lebensdauer
und Android-Gegenstücke. Kein kompletter Profil-/Settingsabschluss oder Sicherheitsnachweis.

Prüfung: Swift-Syntax, statische Modulgrenzen/Diff und iOS-Debugbuild.
Logs: `/tmp/skyos-iphone-20261015.QGZGEM/profile-settings-quality-ios.log`, final
`/tmp/skyos-iphone-20261015.QGZGEM/profile-settings-final-ios.log`.
Keine Testsuiten, Geräte-/Screenshotabnahme, Installation oder Live-Rollout.
