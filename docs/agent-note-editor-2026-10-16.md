# Agent-Notizen: fokussierte Modernisierung

Der Detail-Editor ist aus AgentView in AgentNoteDetailSheet und AgentNoteDraftStore ausgelagert. Die Oberfläche verwendet gemeinsame Feld-, Status- und Aktionskomponenten. Schreibfehler werden nicht mehr durch `try?` verschluckt; der Editor schließt nur nach erfolgreichem Callback. Laufende Operationen sperren Eingaben und weitere Aufrufe. Löschen und Verwerfen benötigen eine Bestätigung.

Der Editor bindet Schreibaktionen an Konto und Editor-Generation. Kontowechsel schließen den offenen Editor. NoteStore prüft vor Schreibzugriffen die aktuelle Firebase-Identität; verspätete Listener-/Refreshantworten werden anhand Konto und Generation verworfen. Das ersetzt keine Firestore-Regeln und ist kein Nachweis einer vollständigen Sicherheitsprüfung. Bereits gestartete Serveroperationen werden dadurch nicht zurückgerollt.

Der statische Screen-Komponentenguard umfasst die beiden neuen Module. DE-/EN-Texte sind ergänzt. Kompilierung und statische Prüfungen werden separat protokolliert; funktionale Tests, Offline-/Sitzungswechselprüfung und visuelle Geräteabnahme stehen weiterhin aus. Kein Cloud-Rollout, keine Installation und kein Commit/Push sind Teil dieses Pakets. Composer, Social-Formulare und weitere Medienzustände bleiben Folgearbeit.
