# KI/Agent: adaptive Einstiege und ehrliche Statusdarstellung

iOS AIEmptyStateHeader: feste dekorative Live-Plakette entfernt. Sie war nicht an einen
Verbindungs-/Providerstatus gebunden und konnte Verfügbarkeit suggerieren. Keine neue
Verfügbarkeitsbehauptung als Ersatz. Icon/Titel sowie Moduschips wechseln bei Accessibility-
Schriftgrößen auf vertikale Anordnung. Titel verwenden semantische System-Textstile und Header-
Semantik statt fester Punktgrößen. AgentEmptyStateHeader erhält dieselbe Titelregel.

KI-Composer: Erklärung der Antworttiefe jetzt Subheadline und ohne Drei-Zeilen-Limit. Menüwahl,
Busy-Sperren und Generierungs-/Kostenlogik unverändert. Keine zusätzliche Modellanfrage.

Noch offen: übrige Chips mit einzeiligem Text, Composer-Tastatur auf kleinen Geräten, Android-
Gegenstücke sowie Konto-/Settings-Feedback (teilweise kurzlebige Toasts). Nicht durch diese
Änderung als appweit abgenommen ausgeben.

Prüfung: Swift-Syntax, statische Modulgrenzen und iOS-Build:
`/tmp/skyos-iphone-20261015.QGZGEM/ai-adaptive-quality-ios.log`.
Keine Funktions-/Screenshotabnahme, Testsuiten, Installation oder Live-Änderung.
