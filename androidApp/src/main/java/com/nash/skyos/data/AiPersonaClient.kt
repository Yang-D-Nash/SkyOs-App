package com.nash.skyos.data

import android.util.Base64
import com.google.firebase.functions.FirebaseFunctions
import com.google.firebase.functions.FirebaseFunctionsException
import com.nash.skyos.R
import com.nash.skyos.util.rethrowCancellation
import java.text.Normalizer
import java.util.concurrent.TimeUnit
import kotlinx.coroutines.CancellationException
import kotlinx.coroutines.tasks.await

// Personen-Auswahl für die Bild-KI (Owner 05.12.2026). Alles liegt nur auf dem Server
// (aiPersonaReferences, private Storage-Bilder; keine Firestore- oder Storage-Regel für Clients):
//   listAiPersonas    freigegebene Personen (Name, Namensvarianten, Vorschaubild)
//   manageAiPersonas  Owner-Verwaltung
// Das Referenzbild selbst kommt nie in die App; der Server schickt es mit der Szene an die Bildbearbeitung.

/** Freigegebene, für dieses Konto sichtbare Person. */
data class AiPersona(
    val id: String,
    val displayName: String,
    val aliases: List<String>,
    val previewBytes: ByteArray?,
) {
    override fun equals(other: Any?): Boolean = other is AiPersona && other.id == id &&
        other.displayName == displayName && other.aliases == aliases
    override fun hashCode(): Int = id.hashCode()
}

enum class AiPersonaStatus(val raw: String, val titleRes: Int) {
    Draft("draft", R.string.settings_ai_persona_status_draft),
    Approved("approved", R.string.settings_ai_persona_status_approved),
    Blocked("blocked", R.string.settings_ai_persona_status_blocked);
    companion object { fun from(raw: String?) = entries.firstOrNull { it.raw == raw } ?: Draft }
}

enum class AiPersonaAudience(val raw: String, val titleRes: Int) {
    Owner("owner", R.string.settings_ai_persona_audience_owner),
    Team("team", R.string.settings_ai_persona_audience_team),
    Everyone("everyone", R.string.settings_ai_persona_audience_everyone);
    companion object { fun from(raw: String?) = entries.firstOrNull { it.raw == raw } ?: Owner }
}

enum class AiPersonaRole(val raw: String, val titleRes: Int) {
    Artist("artist", R.string.settings_ai_persona_role_artist),
    Producer("producer", R.string.settings_ai_persona_role_producer),
    Crew("crew", R.string.settings_ai_persona_role_crew),
    Other("other", R.string.settings_ai_persona_role_other);
    companion object { fun from(raw: String?) = entries.firstOrNull { it.raw == raw } ?: Other }
}

enum class AiPersonaReferenceKind(val raw: String, val titleRes: Int) {
    Face("face", R.string.settings_ai_persona_kind_face),
    Wardrobe("wardrobe", R.string.settings_ai_persona_kind_wardrobe);
    companion object { fun from(raw: String?) = entries.firstOrNull { it.raw == raw } ?: Face }
}

/**
 * Winkel der Referenzfotos. Frontal ist Pflicht (liefert das Vorschaubild); die übrigen verbessern die
 * Gesichtstreue und kommen auf dem Server zusammen mit frontal auf ein Referenzblatt.
 */
enum class AiPersonaReferenceSlot(val raw: String, val titleRes: Int) {
    Front("front", R.string.settings_ai_persona_slot_front),
    Left("left", R.string.settings_ai_persona_slot_left),
    Right("right", R.string.settings_ai_persona_slot_right),
    Profile("profile", R.string.settings_ai_persona_slot_profile),
    Body("body", R.string.settings_ai_persona_slot_body);
    companion object { fun from(raw: String?) = entries.firstOrNull { it.raw == raw } }
}

/** Owner-Sicht: App-Profil, Projektcredit und Bildfreigabe getrennt. */
data class AiPersonaRecord(
    val id: String,
    val revision: Int,
    val displayName: String,
    val aliases: List<String>,
    val artistId: String?,
    val role: AiPersonaRole,
    val creditNote: String,
    val referenceKind: AiPersonaReferenceKind,
    val audience: AiPersonaAudience,
    val status: AiPersonaStatus,
    val archived: Boolean,
    val ownerNote: String,
    val traits: String,
    val hasReference: Boolean,
    val referenceSlots: Set<AiPersonaReferenceSlot>,
    val approvalBlocker: String?,
    val previewBytes: ByteArray?,
) {
    override fun equals(other: Any?): Boolean = other is AiPersonaRecord && other.id == id && other.revision == revision &&
        other.hasReference == hasReference && other.referenceSlots == referenceSlots && other.status == status &&
        other.archived == archived
    override fun hashCode(): Int = 31 * id.hashCode() + revision
}

data class AiPersonaDraft(
    val personaId: String? = null,
    val expectedRevision: Int? = null,
    val displayName: String = "",
    val aliases: List<String> = emptyList(),
    val artistId: String? = null,
    val role: AiPersonaRole = AiPersonaRole.Artist,
    val creditNote: String = "",
    val referenceKind: AiPersonaReferenceKind = AiPersonaReferenceKind.Face,
    val audience: AiPersonaAudience = AiPersonaAudience.Owner,
    val ownerNote: String = "",
    val traits: String = "",
) {
    companion object {
        fun from(record: AiPersonaRecord) = AiPersonaDraft(
            personaId = record.id, expectedRevision = record.revision, displayName = record.displayName,
            aliases = record.aliases, artistId = record.artistId, role = record.role, creditNote = record.creditNote,
            referenceKind = record.referenceKind, audience = record.audience, ownerNote = record.ownerNote,
            traits = record.traits,
        )
    }
}

sealed interface AiPersonaAction {
    data object Load : AiPersonaAction
    data object SeedDrafts : AiPersonaAction
    data class Upsert(val draft: AiPersonaDraft) : AiPersonaAction
    class UploadReference(val personaId: String, val revision: Int, val slot: AiPersonaReferenceSlot,
        val reference: ByteArray, val preview: ByteArray) : AiPersonaAction
    data class ClearReference(val personaId: String, val revision: Int, val slot: AiPersonaReferenceSlot?) : AiPersonaAction
    data class SetStatus(val personaId: String, val revision: Int, val status: AiPersonaStatus) : AiPersonaAction
    data class Archive(val personaId: String, val revision: Int) : AiPersonaAction
}

/** Fehler mit klarer Meldung in der App-Sprache; der Grund kommt vom Server (`details.reason`). */
class AiPersonaException(val reason: String, cause: Throwable? = null) :
    IllegalStateException(AiPersonaMessages.message(reason), cause) {
    companion object {
        /** Nur Fehler der Personen-Auswahl; alles andere behandelt der Bild-Chat wie bisher. */
        fun from(error: Throwable): AiPersonaException? {
            val details = (error as? FirebaseFunctionsException)?.details as? Map<*, *> ?: return null
            val reason = details["reason"] as? String ?: return null
            return if (reason.startsWith("persona_")) AiPersonaException(reason, error) else null
        }
    }
}

object AiPersonaMessages {
    fun message(reason: String): String = AppTextResolver.string(resource(reason))

    fun resource(reason: String): Int = when (reason) {
        "offline" -> R.string.ai_persona_error_offline
        "persona_not_found" -> R.string.ai_persona_error_not_found
        "persona_blocked" -> R.string.ai_persona_error_blocked
        "persona_reference_missing" -> R.string.ai_persona_error_reference_missing
        "persona_edit_unavailable" -> R.string.ai_persona_error_edit_unavailable
        "persona_conflict" -> R.string.settings_ai_persona_error_conflict
        "persona_reference_not_face" -> R.string.settings_ai_persona_error_not_face
        "persona_artist_taken" -> R.string.settings_ai_persona_error_artist_taken
        "persona_exists" -> R.string.settings_ai_persona_error_exists
        "persona_image_invalid", "persona_image_too_large" -> R.string.settings_ai_persona_error_image
        else -> R.string.settings_ai_persona_error_generic
    }
}

open class AiPersonaClient(
    private val functions: FirebaseFunctions = FirebaseFunctions.getInstance("us-central1"),
) {
    open suspend fun listSelectable(): List<AiPersona> {
        val data = call("listAiPersonas", emptyMap(), timeoutSeconds = 30)
        return (data["personas"] as? List<*>).orEmpty().mapNotNull { item ->
            val map = item as? Map<*, *> ?: return@mapNotNull null
            val id = map["personaId"] as? String ?: return@mapNotNull null
            val name = map["displayName"] as? String ?: return@mapNotNull null
            AiPersona(id, name, (map["aliases"] as? List<*>).orEmpty().filterIsInstance<String>(), decode(map["previewBase64"]))
        }
    }

    open suspend fun manage(action: AiPersonaAction): List<AiPersonaRecord> {
        val data = call("manageAiPersonas", payload(action), timeoutSeconds = 90)
        return (data["personas"] as? List<*>).orEmpty().mapNotNull { record(it as? Map<*, *>) }
    }

    private fun payload(action: AiPersonaAction): Map<String, Any?> = when (action) {
        AiPersonaAction.Load -> mapOf("action" to "list")
        AiPersonaAction.SeedDrafts -> mapOf("action" to "seedDrafts")
        is AiPersonaAction.Upsert -> buildMap {
            val draft = action.draft
            put("action", "upsert")
            put("displayName", draft.displayName)
            put("aliases", draft.aliases)
            put("artistId", draft.artistId)
            put("role", draft.role.raw)
            put("creditNote", draft.creditNote)
            put("referenceKind", draft.referenceKind.raw)
            put("audience", draft.audience.raw)
            put("ownerNote", draft.ownerNote)
            put("traits", draft.traits)
            draft.personaId?.let { put("personaId", it) }
            draft.expectedRevision?.let { put("expectedRevision", it) }
        }
        is AiPersonaAction.UploadReference -> buildMap {
            put("action", "uploadReference")
            put("personaId", action.personaId)
            put("expectedRevision", action.revision)
            put("slot", action.slot.raw)
            put("referenceBase64", Base64.encodeToString(action.reference, Base64.NO_WRAP))
            if (action.slot == AiPersonaReferenceSlot.Front) {
                put("previewBase64", Base64.encodeToString(action.preview, Base64.NO_WRAP))
            }
        }
        is AiPersonaAction.ClearReference -> buildMap {
            put("action", "clearReference")
            put("personaId", action.personaId)
            put("expectedRevision", action.revision)
            action.slot?.let { put("slot", it.raw) }
        }
        is AiPersonaAction.SetStatus -> mapOf("action" to "setStatus", "personaId" to action.personaId,
            "expectedRevision" to action.revision, "status" to action.status.raw)
        is AiPersonaAction.Archive -> mapOf("action" to "archive", "personaId" to action.personaId,
            "expectedRevision" to action.revision)
    }

    private fun record(map: Map<*, *>?): AiPersonaRecord? {
        map ?: return null
        val id = map["personaId"] as? String ?: return null
        return AiPersonaRecord(
            id = id,
            revision = (map["revision"] as? Number)?.toInt() ?: 0,
            displayName = map["displayName"] as? String ?: return null,
            aliases = (map["aliases"] as? List<*>).orEmpty().filterIsInstance<String>(),
            artistId = map["artistId"] as? String,
            role = AiPersonaRole.from(map["role"] as? String),
            creditNote = map["creditNote"] as? String ?: "",
            referenceKind = AiPersonaReferenceKind.from(map["referenceKind"] as? String),
            audience = AiPersonaAudience.from(map["audience"] as? String),
            status = AiPersonaStatus.from(map["status"] as? String),
            archived = map["archived"] as? Boolean ?: false,
            ownerNote = map["ownerNote"] as? String ?: "",
            traits = map["traits"] as? String ?: "",
            hasReference = map["hasReference"] as? Boolean ?: false,
            referenceSlots = (map["referenceSlots"] as? List<*>).orEmpty()
                .mapNotNull { AiPersonaReferenceSlot.from(it as? String) }.toSet(),
            approvalBlocker = map["approvalBlocker"] as? String,
            previewBytes = decode(map["previewBase64"]),
        )
    }

    private fun decode(value: Any?): ByteArray? = (value as? String)?.takeIf { it.isNotBlank() }?.let {
        runCatching { Base64.decode(it, Base64.DEFAULT) }.getOrNull()
    }

    private suspend fun call(name: String, payload: Map<String, Any?>, timeoutSeconds: Long): Map<*, *> {
        if (!AppNetworkMonitor.isOnline.value) throw AiPersonaException("offline")
        val result = try {
            functions.getHttpsCallable(name).apply { setTimeout(timeoutSeconds, TimeUnit.SECONDS) }.call(payload).await()
        } catch (error: Throwable) {
            if (error is CancellationException) rethrowCancellation(error)
            throw AiPersonaException.from(error) ?: error
        }
        return result.data as? Map<*, *> ?: throw AiPersonaException("invalid_response")
    }
}

/**
 * Erkennt Namen aus der Personen-Auswahl in der Szene („Nash“ → Yang D. Nash). Nur ein Vorschlag:
 * ausgewählt wird nie automatisch. Mehrere Treffer heißen: nachfragen.
 */
object AiPersonaMatcher {
    fun matches(text: String, personas: List<AiPersona>): List<AiPersona> {
        val haystack = " ${normalized(text)} "
        if (haystack.isBlank()) return emptyList()
        return personas.filter { persona ->
            (listOf(persona.displayName) + persona.aliases).any { name ->
                val needle = normalized(name)
                needle.length >= 3 && haystack.contains(" $needle ")
            }
        }
    }

    fun normalized(value: String): String =
        Normalizer.normalize(value, Normalizer.Form.NFD)
            .replace(Regex("\\p{M}+"), "")
            .lowercase()
            .replace(Regex("[^\\p{L}\\p{N}]+"), " ")
            .trim()
}
