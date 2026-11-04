package com.nash.skyos.ui.model

/** Local form recovery, not a concurrent server-write contract. */
internal data class ArtistPageEditorDraft(
    val name: String,
    val editorUids: Set<String>,
    val sourceName: String = name,
    val sourceEditorUids: Set<String> = editorUids,
    val revision: Long = 0,
    val generation: Long = 0,
    val pending: Attempt? = null,
    val saveFailed: Boolean = false,
) {
    data class Attempt(val token: Long, val revision: Long, val name: String, val editorUids: Set<String>)

    val canSave: Boolean get() = pending == null && name.isNotBlank()
    val isDirty: Boolean get() = name != sourceName || editorUids != sourceEditorUids

    fun editName(value: String): ArtistPageEditorDraft = value.take(64).let { limited ->
        if (name == limited) this else copy(name = limited, revision = revision + 1, saveFailed = false)
    }

    fun editEditors(value: Set<String>): ArtistPageEditorDraft =
        if (editorUids == value) this else copy(editorUids = value, revision = revision + 1, saveFailed = false)

    fun refreshed(name: String, editorUids: Set<String>): ArtistPageEditorDraft {
        val nextName = if (pending == null && this.name == sourceName) name else this.name
        val nextEditors = if (pending == null && this.editorUids == sourceEditorUids) editorUids else this.editorUids
        return copy(
            name = nextName, editorUids = nextEditors, sourceName = name, sourceEditorUids = editorUids,
            revision = revision + if (nextName != this.name || nextEditors != this.editorUids) 1 else 0,
        )
    }

    fun startingSave(): ArtistPageEditorDraft {
        if (!canSave) return this
        return copy(generation = generation + 1,
            pending = Attempt(generation + 1, revision, name.trim().take(64).trim(), editorUids), saveFailed = false)
    }

    fun finished(attempt: Attempt, succeeded: Boolean): ArtistPageEditorDraft {
        if (pending != attempt) return this
        if (!succeeded) return copy(pending = null, saveFailed = true)
        return copy(
            name = if (revision == attempt.revision) attempt.name else name,
            editorUids = if (revision == attempt.revision) attempt.editorUids else editorUids,
            sourceName = attempt.name, sourceEditorUids = attempt.editorUids, pending = null, saveFailed = false,
        )
    }

    fun cancelling(): ArtistPageEditorDraft = copy(generation = generation + 1, pending = null)
}
