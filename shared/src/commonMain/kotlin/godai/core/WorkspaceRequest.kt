package godai.core

/** Absent change = keep the field; a present change with a null ID explicitly clears it. */
data class AssignmentChange(val id: String?)

sealed interface WorkspaceRequest {
    data object ListWorkspace : WorkspaceRequest

    data class SaveProject(
        val name: String,
        val instructions: String,
        val icon: String,
        val id: String? = null,
    ) : WorkspaceRequest

    data class SaveAssistant(
        val name: String,
        val instructions: String,
        val icon: String,
        val starters: List<String>,
        val id: String? = null,
    ) : WorkspaceRequest

    data class DeleteProject(val id: String) : WorkspaceRequest
    data class DeleteAssistant(val id: String) : WorkspaceRequest

    data class AssignSession(
        val sessionId: String,
        val project: AssignmentChange? = null,
        val assistant: AssignmentChange? = null,
    ) : WorkspaceRequest
}
