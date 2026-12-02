package com.nash.skyos.ui.model

/** Editor eligibility only. Canonical roles, paid entitlements and budgets remain server-owned. */
object ManagedAccountEditorInput {
    enum class Issue { Required, WholeNumber, Range }
    fun limit(raw: String): Int? {
        val text = raw.trim()
        if (text.isEmpty() || text.any { it !in '0'..'9' }) return null
        return text.toIntOrNull()?.takeIf { it in 1..100_000 }
    }
    fun issue(raw: String): Issue? {
        val text = raw.trim()
        if (text.isEmpty()) return Issue.Required
        if (text.any { it !in '0'..'9' }) return Issue.WholeNumber
        return if (limit(text) == null) Issue.Range else null
    }
    fun valid(text: String, visual: String, agent: String): Boolean = listOf(text, visual, agent).all { limit(it) != null }
    fun revisionMatches(opening: Long?, current: Long?): Boolean = (opening ?: 0) >= 0 && (opening ?: 0) == (current ?: 0)
    fun planChoices(role: String): List<String> = when (role) {
        "owner" -> listOf("owner_unlimited")
        "admin" -> listOf("internal_team", "free", "creator", "studio")
        "subadmin" -> listOf("creator", "studio")
        "user" -> listOf("free", "creator", "studio")
        else -> listOf("free")
    }
    fun plan(role: String, selected: String): String = selected.takeIf { it in planChoices(role) } ?: planChoices(role).first()
}
