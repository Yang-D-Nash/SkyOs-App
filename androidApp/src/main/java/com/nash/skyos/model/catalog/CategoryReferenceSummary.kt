package com.nash.skyos.model.catalog

/** Loaded-only orientation, never a reference lock or permission to delete. */
data class CategoryReferenceSummary(val names: List<String>, val complete: Boolean) {
    val message: String get() {
        if (!complete) return "Zuordnungen noch nicht vollständig geladen. Speichern bleibt gesperrt."
        val preview = names.take(3).joinToString(", ")
        return "${names.size} zugeordnete Pieces im geladenen Serverstand, einschließlich archivierter und alter Einträge." +
            (if (preview.isEmpty()) "" else " $preview${if (names.size > 3) " …" else ""}") +
            " Momentaufnahme, keine Live-Sperre. Ausblenden erhält alle Zuordnungen; erneutes Einblenden ist kein automatischer Verkaufsstart."
    }
    companion object {
        fun needsHideConfirmation(wasVisible: Boolean, willBeVisible: Boolean) = wasVisible && !willBeVisible
        fun matchesLoadedRevision(opening: String, current: String?) = opening.isNotBlank() && opening == current
        const val deletionBlocked = "Kategorien werden nicht endgültig gelöscht. Bitte ausblenden; Produkt- und Bestellzuordnungen bleiben erhalten."
    }
}
