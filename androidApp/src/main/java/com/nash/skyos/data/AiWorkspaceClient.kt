package com.nash.skyos.data

import com.google.firebase.functions.FirebaseFunctions
import com.google.firebase.functions.FirebaseFunctionsException
import kotlinx.coroutines.tasks.await

// KI-Seitenleiste (Owner 04.12.2026): Projekte und eigene Assistenten. Alles liegt nur auf dem Server
// (users/{uid}/aiProjects, aiAssistants, aiWorkspace/assignments; keine Firestore-Regel) und läuft über das
// Callable `manageAiWorkspace`, das die Tarifgrenzen prüft. iOS: AIWorkspaceService.swift.

data class AiWorkspaceProject(val id: String, val name: String, val instructions: String, val icon: String)

data class AiWorkspaceAssistant(
    val id: String,
    val name: String,
    val instructions: String,
    val icon: String,
    val starters: List<String>,
)

data class AiWorkspaceAssignment(val projectId: String? = null, val assistantId: String? = null) {
    val isEmpty: Boolean get() = projectId == null && assistantId == null
}

/** Was mit einer Chatfrage an `generateAiText` geht – der Server liest die Anweisungen selbst. */
data class AiWorkspaceSelection(val sessionId: String, val projectId: String?, val assistantId: String?)

/** null = unbegrenzt (Owner, Crew). */
data class AiWorkspaceLimits(val projects: Int? = 3, val assistants: Int? = 1)

data class AiWorkspaceSnapshot(
    val projects: List<AiWorkspaceProject> = emptyList(),
    val assistants: List<AiWorkspaceAssistant> = emptyList(),
    /** Schlüssel: Chat-ID in Großbuchstaben. */
    val assignments: Map<String, AiWorkspaceAssignment> = emptyMap(),
    val limits: AiWorkspaceLimits = AiWorkspaceLimits(),
)

object AiWorkspaceCatalog {
    const val InstructionsMax = 4000
    const val NameMax = 60
    const val StarterMax = 120
    const val StartersMax = 4
    val icons = listOf("sparkles", "folder", "music", "mic", "pen", "lightbulb", "megaphone", "calendar",
        "chart", "heart", "star", "camera", "book", "rocket", "flame", "globe")
}

/** Verständliche Servermeldung (Tarifgrenze, gelöschter Eintrag, Eingabefehler). */
class AiWorkspaceException(message: String) : Exception(message)

class AiWorkspaceClient(
    private val transport: suspend (Map<String, Any?>) -> Map<*, *> = defaultTransport(),
) {
    suspend fun load(): AiWorkspaceSnapshot {
        val data = call(mapOf("action" to "list"))
        val assignments = buildMap {
            (data["assignments"] as? Map<*, *>)?.forEach { (key, value) ->
                val map = value as? Map<*, *> ?: return@forEach
                val assignment = AiWorkspaceAssignment(id(map["projectId"]), id(map["assistantId"]))
                if (key is String && !assignment.isEmpty) put(key.uppercase(), assignment)
            }
        }
        val limits = (data["limits"] as? Map<*, *>)?.let { map ->
            val unlimited = map["unlimited"] as? Boolean ?: false
            AiWorkspaceLimits(
                projects = if (unlimited) null else (map["projects"] as? Number)?.toInt(),
                assistants = if (unlimited) null else (map["assistants"] as? Number)?.toInt(),
            )
        } ?: AiWorkspaceLimits()
        return AiWorkspaceSnapshot(
            projects = (data["projects"] as? List<*>).orEmpty().mapNotNull { project(it as? Map<*, *>) },
            assistants = (data["assistants"] as? List<*>).orEmpty().mapNotNull { assistant(it as? Map<*, *>) },
            assignments = assignments,
            limits = limits,
        )
    }

    suspend fun saveProject(existing: AiWorkspaceProject?, name: String, instructions: String, icon: String): AiWorkspaceProject {
        val payload = buildMap<String, Any> {
            put("name", name); put("instructions", instructions); put("icon", icon)
            existing?.let { put("id", it.id) }
        }
        return project(call(mapOf("action" to "saveProject", "project" to payload))["project"] as? Map<*, *>)
            ?: throw IllegalStateException("Invalid workspace response")
    }

    suspend fun deleteProject(id: String) {
        call(mapOf("action" to "deleteProject", "id" to id))
    }

    suspend fun saveAssistant(existing: AiWorkspaceAssistant?, name: String, instructions: String, icon: String,
                              starters: List<String>): AiWorkspaceAssistant {
        val payload = buildMap<String, Any> {
            put("name", name); put("instructions", instructions); put("icon", icon); put("starters", starters)
            existing?.let { put("id", it.id) }
        }
        return assistant(call(mapOf("action" to "saveAssistant", "assistant" to payload))["assistant"] as? Map<*, *>)
            ?: throw IllegalStateException("Invalid workspace response")
    }

    suspend fun deleteAssistant(id: String) {
        call(mapOf("action" to "deleteAssistant", "id" to id))
    }

    /** Chat in ein Projekt verschieben; null nimmt ihn heraus. */
    suspend fun moveToProject(sessionId: String, projectId: String?) {
        call(mapOf("action" to "assignSession", "sessionId" to sessionId, "projectId" to projectId))
    }

    private suspend fun call(payload: Map<String, Any?>): Map<*, *> {
        if (!AppNetworkMonitor.isOnline.value) throw AiWorkspaceException(
            AppTextResolver.string(com.nash.skyos.R.string.ai_workspace_offline))
        return try {
            transport(payload)
        } catch (error: FirebaseFunctionsException) {
            val readable = error.code in setOf(FirebaseFunctionsException.Code.RESOURCE_EXHAUSTED,
                FirebaseFunctionsException.Code.INVALID_ARGUMENT, FirebaseFunctionsException.Code.NOT_FOUND,
                FirebaseFunctionsException.Code.PERMISSION_DENIED)
            if (readable && !error.message.isNullOrBlank()) throw AiWorkspaceException(error.message!!)
            throw error
        }
    }

    private fun id(value: Any?): String? = (value as? String)?.takeIf { it.isNotEmpty() }

    private fun project(map: Map<*, *>?): AiWorkspaceProject? {
        val id = id(map?.get("id")) ?: return null
        val name = (map?.get("name") as? String)?.takeIf { it.isNotEmpty() } ?: return null
        return AiWorkspaceProject(id, name, map["instructions"] as? String ?: "", map["icon"] as? String ?: "folder")
    }

    private fun assistant(map: Map<*, *>?): AiWorkspaceAssistant? {
        val id = id(map?.get("id")) ?: return null
        val name = (map?.get("name") as? String)?.takeIf { it.isNotEmpty() } ?: return null
        return AiWorkspaceAssistant(id, name, map["instructions"] as? String ?: "", map["icon"] as? String ?: "sparkles",
            (map["starters"] as? List<*>)?.filterIsInstance<String>().orEmpty())
    }

    companion object {
        private fun defaultTransport(): suspend (Map<String, Any?>) -> Map<*, *> = { payload ->
            FirebaseFunctions.getInstance("us-central1").getHttpsCallable("manageAiWorkspace")
                .call(payload).await().data as? Map<*, *>
                ?: throw IllegalStateException("Invalid workspace response")
        }
    }
}
