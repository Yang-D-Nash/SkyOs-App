package com.nash.skyos.model

object StoreProductConfigurationMutation {
    fun prepare(current: Map<String, Any?>?, expected: Map<String, Any?>?, draft: StoreProductConfiguration): Map<String, Any?> {
        check(current == expected) { "Abo-Konfiguration inzwischen geändert. Entwurf prüfen und Serverstand neu laden." }
        require(draft.issue == null) { draft.issue.orEmpty() }
        return current.orEmpty() + draft.normalized().values + ("enabled" to draft.enabled)
    }
}
