package godai.core

data class WorkspaceProject(val id: String, val name: String, val instructions: String, val icon: String)

data class WorkspaceAssistant(
    val id: String,
    val name: String,
    val instructions: String,
    val icon: String,
    val starters: List<String>,
)

data class WorkspaceAssignment(val projectId: String? = null, val assistantId: String? = null) {
    val isEmpty: Boolean get() = projectId == null && assistantId == null
}

/** Identity only. The server resolves instructions for these references within the authenticated account. */
data class WorkspaceSelection(val sessionId: String, val projectId: String?, val assistantId: String?)

/** A null limit represents an unlimited collection. Only the server authorizes new entries. */
data class WorkspaceLimits(val projects: Int? = 3, val assistants: Int? = 1)

data class WorkspaceSnapshot(
    val projects: List<WorkspaceProject> = emptyList(),
    val assistants: List<WorkspaceAssistant> = emptyList(),
    /** Session UUIDs are indexed in uppercase. Project and assistant IDs remain case-sensitive. */
    val assignments: Map<String, WorkspaceAssignment> = emptyMap(),
    val limits: WorkspaceLimits = WorkspaceLimits(),
) {
    val canCreateProject: Boolean get() = limits.projects?.let { projects.size < it } ?: true
    val canCreateAssistant: Boolean get() = limits.assistants?.let { assistants.size < it } ?: true

    fun assignment(sessionId: String?): WorkspaceAssignment? = sessionId?.let { assignments[it.uppercase()] }

    fun project(sessionId: String?): WorkspaceProject? =
        assignment(sessionId)?.projectId?.let { id -> projects.firstOrNull { it.id == id } }

    fun assistant(sessionId: String?): WorkspaceAssistant? =
        assignment(sessionId)?.assistantId?.let { id -> assistants.firstOrNull { it.id == id } }

    fun selection(sessionId: String): WorkspaceSelection? {
        val project = project(sessionId)
        val assistant = assistant(sessionId)
        if (project == null && assistant == null) return null
        return WorkspaceSelection(sessionId, project?.id, assistant?.id)
    }

    fun withAssignment(sessionId: String, assignment: WorkspaceAssignment): WorkspaceSnapshot {
        val key = sessionId.uppercase()
        return copy(assignments = if (assignment.isEmpty) assignments - key else assignments + (key to assignment))
    }

    fun withProject(saved: WorkspaceProject): WorkspaceSnapshot =
        copy(projects = projects.replacingOrPrepending(saved) { it.id })

    fun withAssistant(saved: WorkspaceAssistant): WorkspaceSnapshot =
        copy(assistants = assistants.replacingOrPrepending(saved) { it.id })

    fun withoutProject(id: String): WorkspaceSnapshot = copy(
        projects = projects.filterNot { it.id == id },
        assignments = assignments.mapValues { (_, value) ->
            if (value.projectId == id) value.copy(projectId = null) else value
        }.filterValues { !it.isEmpty },
    )

    fun withoutAssistant(id: String): WorkspaceSnapshot = copy(
        assistants = assistants.filterNot { it.id == id },
        assignments = assignments.mapValues { (_, value) ->
            if (value.assistantId == id) value.copy(assistantId = null) else value
        }.filterValues { !it.isEmpty },
    )

    private inline fun <T> List<T>.replacingOrPrepending(saved: T, id: (T) -> String): List<T> {
        val key = id(saved)
        return if (any { id(it) == key }) map { if (id(it) == key) saved else it } else listOf(saved) + this
    }
}

object WorkspaceCatalog {
    const val InstructionsMax = 4000
    const val NameMax = 60
    const val StarterMax = 120
    const val StartersMax = 4
    val icons = listOf("sparkles", "folder", "music", "mic", "pen", "lightbulb", "megaphone", "calendar",
        "chart", "heart", "star", "camera", "book", "rocket", "flame", "globe")
}
