package com.nash.skyos.data

/** Ephemeral raw read baselines, never fields in an artistPages payload. */
data class ArtistPageExpectedDocument(val id: String, val exists: Boolean, val fingerprint: String?)
data class ArtistPageMutationVersion(
    val source: ArtistPageExpectedDocument,
    val baselineName: String,
    val related: List<ArtistPageExpectedDocument> = emptyList(),
    val storedName: String? = null,
    val storedSlug: String? = null,
    val createdAtSeconds: Long? = null,
    val createdAtNanoseconds: Int? = null,
    val storedCatalogArtistNames: List<String>? = null,
    val catalogIdentityMalformed: Boolean = false,
)
internal class ArtistPageMutationFailure(reason: Reason) : IllegalStateException(when (reason) {
    Reason.Conflict -> "Die Artist-Seite wurde geändert oder der neue Name ist bereits belegt. Bitte neu laden; dein Entwurf bleibt erhalten."
    Reason.MissingBaseline -> "Der geladene Seitenstand fehlt. Bitte die Artist-Seite neu öffnen, bevor du sie änderst."
    Reason.InvalidIdentity -> "Diese Artist-Seite kann unter dieser Adresse nicht geändert werden. Bitte neu laden."
    Reason.InvalidCatalogIdentity -> "Die gespeicherte Artist-Zuordnung ist ungültig. Bitte den Katalog prüfen; dein Entwurf bleibt erhalten."
    Reason.CatalogHistoryFull -> "Die Artist-Seite hat bereits zwölf Katalognamen. Bitte die Zuordnungen prüfen; dein Entwurf bleibt erhalten."
}) {
    enum class Reason { Conflict, MissingBaseline, InvalidIdentity, InvalidCatalogIdentity, CatalogHistoryFull }
}
internal data class ArtistPageMutationDocument(val exists: Boolean, val fingerprint: String?, val matchesDesired: Boolean)
internal data class ArtistPageMutationRequest(val source: ArtistPageExpectedDocument, val destinationID: String,
    val mirror: ArtistPageExpectedDocument?, val collisionID: String? = null) {
    companion object {
        fun preservingIdentity(source: ArtistPageExpectedDocument, desiredCanonicalID: String,
            renamed: Boolean, mirror: ArtistPageExpectedDocument?): ArtistPageMutationRequest =
            ArtistPageMutationRequest(source, source.id, mirror,
                desiredCanonicalID.takeIf { renamed && it != source.id })
    }
}
internal interface ArtistPageMutationPort {
    fun read(id: String): ArtistPageMutationDocument
    fun writeDestination(id: String)
    fun writeMirror(id: String)
    fun remove(id: String)
}

/** All reads precede staging. Atomicity and authorization remain the transaction's responsibility. */
internal object ArtistPageMutationDriver {
    fun save(request: ArtistPageMutationRequest, port: ArtistPageMutationPort) {
        val source = port.read(request.source.id)
        val destination = if (request.source.id == request.destinationID) source else port.read(request.destinationID)
        val mirror = request.mirror?.let {
            if (it.id == request.source.id || it.id == request.destinationID) fail(ArtistPageMutationFailure.Reason.InvalidIdentity)
            port.read(it.id)
        }
        val collision = request.collisionID?.takeIf { it != request.source.id && it != request.destinationID }?.let(port::read)
        if (collision?.exists == true) fail(ArtistPageMutationFailure.Reason.Conflict)
        val mirrorSatisfied = request.mirror == null || mirror?.exists == false || mirror?.matchesDesired == true
        if (destination.exists && destination.matchesDesired && mirrorSatisfied &&
            (request.source.id == request.destinationID || !source.exists)) return
        requireUnchanged(source, request.source)
        if (request.source.id != request.destinationID && destination.exists) fail(ArtistPageMutationFailure.Reason.Conflict)
        if (request.mirror != null && mirror != null) requireUnchanged(mirror, request.mirror)
        port.writeDestination(request.destinationID)
        if (request.mirror != null && mirror?.exists == true && !mirror.matchesDesired) port.writeMirror(request.mirror.id)
        if (request.source.id != request.destinationID && source.exists) port.remove(request.source.id)
    }
    fun delete(expected: ArtistPageExpectedDocument, port: ArtistPageMutationPort) {
        val source = port.read(expected.id)
        if (!source.exists) return
        requireUnchanged(source, expected)
        port.remove(expected.id)
    }
    private fun requireUnchanged(current: ArtistPageMutationDocument, expected: ArtistPageExpectedDocument) {
        if (current.exists != expected.exists) fail(ArtistPageMutationFailure.Reason.Conflict)
        if (expected.exists) {
            if (expected.fingerprint == null) fail(ArtistPageMutationFailure.Reason.MissingBaseline)
            if (current.fingerprint != expected.fingerprint) fail(ArtistPageMutationFailure.Reason.Conflict)
        }
    }
    private fun fail(reason: ArtistPageMutationFailure.Reason): Nothing = throw ArtistPageMutationFailure(reason)
}
