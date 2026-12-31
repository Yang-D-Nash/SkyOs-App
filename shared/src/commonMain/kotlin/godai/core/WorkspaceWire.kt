package godai.core

/** Payloads for manageAiWorkspace. The host owns authentication, transport and error presentation. */
object WorkspaceWire {
    fun encode(request: WorkspaceRequest): Map<String, Any?> = when (request) {
        WorkspaceRequest.ListWorkspace -> mapOf("action" to "list")
        is WorkspaceRequest.SaveProject -> mapOf(
            "action" to "saveProject",
            "project" to buildMap<String, Any> {
                put("name", request.name)
                put("instructions", request.instructions)
                put("icon", request.icon)
                request.id?.let { put("id", it) }
            },
        )
        is WorkspaceRequest.SaveAssistant -> mapOf(
            "action" to "saveAssistant",
            "assistant" to buildMap<String, Any> {
                put("name", request.name)
                put("instructions", request.instructions)
                put("icon", request.icon)
                put("starters", request.starters)
                request.id?.let { put("id", it) }
            },
        )
        is WorkspaceRequest.DeleteProject -> mapOf("action" to "deleteProject", "id" to request.id)
        is WorkspaceRequest.DeleteAssistant -> mapOf("action" to "deleteAssistant", "id" to request.id)
        is WorkspaceRequest.AssignSession -> buildMap {
            put("action", "assignSession")
            put("sessionId", request.sessionId.uppercase())
            request.project?.let { put("projectId", it.id) }
            request.assistant?.let { put("assistantId", it.id) }
        }
    }

    fun decodeSnapshot(data: Map<*, *>): WorkspaceSnapshot {
        val assignments = buildMap {
            (data["assignments"] as? Map<*, *>)?.forEach { (key, value) ->
                val map = value as? Map<*, *> ?: return@forEach
                val assignment = WorkspaceAssignment(nonempty(map["projectId"]), nonempty(map["assistantId"]))
                if (key is String && !assignment.isEmpty) put(key.uppercase(), assignment)
            }
        }
        val limits = (data["limits"] as? Map<*, *>)?.let { map ->
            val unlimited = map["unlimited"] == true
            WorkspaceLimits(
                projects = if (unlimited) null else (map["projects"] as? Number)?.toInt(),
                assistants = if (unlimited) null else (map["assistants"] as? Number)?.toInt(),
            )
        } ?: WorkspaceLimits()
        return WorkspaceSnapshot(
            projects = (data["projects"] as? List<*>).orEmpty().mapNotNull(::project),
            assistants = (data["assistants"] as? List<*>).orEmpty().mapNotNull(::assistant),
            assignments = assignments,
            limits = limits,
        )
    }

    fun decodeProject(data: Map<*, *>): WorkspaceProject =
        project(data["project"]) ?: error("Invalid workspace response")

    fun decodeAssistant(data: Map<*, *>): WorkspaceAssistant =
        assistant(data["assistant"]) ?: error("Invalid workspace response")

    private fun nonempty(value: Any?): String? = (value as? String)?.takeIf { it.isNotEmpty() }

    private fun project(value: Any?): WorkspaceProject? {
        val map = value as? Map<*, *> ?: return null
        return WorkspaceProject(
            id = nonempty(map["id"]) ?: return null,
            name = nonempty(map["name"]) ?: return null,
            instructions = map["instructions"] as? String ?: "",
            icon = map["icon"] as? String ?: "folder",
        )
    }

    private fun assistant(value: Any?): WorkspaceAssistant? {
        val map = value as? Map<*, *> ?: return null
        return WorkspaceAssistant(
            id = nonempty(map["id"]) ?: return null,
            name = nonempty(map["name"]) ?: return null,
            instructions = map["instructions"] as? String ?: "",
            icon = map["icon"] as? String ?: "sparkles",
            starters = (map["starters"] as? List<*>)?.filterIsInstance<String>().orEmpty(),
        )
    }
}
