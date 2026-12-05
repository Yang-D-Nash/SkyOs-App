package com.nash.skyos.data

import android.util.Base64
import com.google.firebase.functions.FirebaseFunctions
import java.util.UUID
import java.util.concurrent.TimeUnit
import kotlinx.coroutines.tasks.await
import com.nash.skyos.util.AppLanguage

/** Rap-Co-Writer (Owner 04.12.2026), Server `songwritingCoWriter` → FreeLLMAPI. iOS: SongwritingCoWriterService. */
enum class CoWriterMode(val wire: String, val title: String, val placeholder: String, val hint: String) {
    Rhymes("REIME", "Reime", "Ein Wort, z. B. „Nacht“", "20 Reime, von einsilbig bis mehrsilbig."),
    Hook("HOOK", "Hook", "Thema und Stimmung der Hook", "3 Varianten à 4 Zeilen."),
    Verse("STROPHE", "Strophe", "Worum geht die Strophe?", "Reimsilben in [Klammern], Bars und BPM werden eingehalten."),
    Punch("PUNCH", "Punch", "Die Zeile, die härter werden soll", "5 härtere oder cleverere Versionen."),
    Check("CHECK", "Check", "Füge deinen Text ein", "Ehrliches Feedback mit Verbesserung pro Zeile."),
    Image("BILD", "Bild", "Optional: Was soll das Bild erzählen?", "Szene aus Foto oder Video, dazu 8 Zeilen."),
    Material("MATERIAL_AUSWERTEN", "Material", "Optional: Worauf soll ich achten?",
        "Themen, Bilder und 5–10 Zeilen aus Notizen, Memos, Fotos oder Videos."),
    Style("STIL_ANALYSE", "Mein Stil", "Füge ein paar eigene Zeilen ein", "Lernt deinen Stil – danach schreibe ich in deinem Ton.");

    val usesBeat: Boolean get() = this == Verse || this == Hook

    companion object {
        fun fromWire(value: String?): CoWriterMode? = entries.firstOrNull { it.wire == value }
    }
}

enum class CoWriterMediaKind { Image, Audio }

data class CoWriterMedia(
    val kind: CoWriterMediaKind,
    val fromVideo: Boolean,
    val bytes: ByteArray,
    val mimeType: String,
    val label: String,
    val id: String = UUID.randomUUID().toString(),
) {
    override fun equals(other: Any?) = other is CoWriterMedia && other.id == id
    override fun hashCode() = id.hashCode()
}

data class CoWriterStyleProfile(val text: String, val updatedAtIso: String?)

data class CoWriterResult(
    val mode: CoWriterMode,
    val lines: List<String>,
    val tags: List<String>,
    val notes: String,
    val missingMaterial: List<String>,
    val usedProfile: Boolean,
    val profile: CoWriterStyleProfile?,
    /** Titel der Bibliothekseinträge, die der Server für diese Anfrage mitgegeben hat. */
    val usedLibrary: List<String> = emptyList(),
    /** Kontostand nach dieser Anfrage, wie ihn der Server gebucht hat; null, wenn er fehlt (iOS: CoWriterUsage). */
    val usage: AiUsageSnapshot? = null,
)

/** Eintrag der Co-Writer-Bibliothek „Dein Gedächtnis“ (nur Text). iOS: CoWriterLibraryEntry. */
enum class CoWriterLibraryKind(val wire: String, val title: String) {
    Text("text", "Eigener Text"), Idea("idea", "Idee"), Note("note", "Notiz"),
    Transcript("transcript", "Transkript"), Scene("scene", "Szene");

    companion object {
        fun fromWire(value: String?) = entries.firstOrNull { it.wire == value } ?: Text
    }
}

data class CoWriterLibraryEntry(
    val id: String,
    val kind: CoWriterLibraryKind,
    val title: String,
    val text: String,
    val tags: List<String>,
    val updatedAtMillis: Long,
) {
    companion object {
        const val TEXT_MAX = 4000
        const val TITLE_MAX = 80
    }
}

/** limit null = unbegrenzt (Owner, Crew). */
data class CoWriterLibrarySnapshot(val entries: List<CoWriterLibraryEntry>, val limit: Int?)

class SongwritingCoWriterClient(
    private val transport: suspend (Map<String, Any>) -> Map<*, *> = defaultTransport(),
) {
    suspend fun generate(mode: CoWriterMode, input: String, notes: String, media: List<CoWriterMedia>,
                         bpm: Int?, bars: Int?, useProfile: Boolean, useLibrary: Boolean = true): CoWriterResult {
        fun encoded(kind: CoWriterMediaKind) = media.filter { it.kind == kind }.map {
            mapOf("data" to Base64.encodeToString(it.bytes, Base64.NO_WRAP), "mimeType" to it.mimeType,
                "source" to if (it.fromVideo) "video" else "file")
        }
        val payload = buildMap<String, Any> {
            put("action", "generate"); put("mode", mode.wire); put("input", input); put("useProfile", useProfile)
            put("useLibrary", useLibrary)
            put("requestId", UUID.randomUUID().toString())
            put("appLanguage", AppLanguage.code)
            put("material", mapOf("notes" to notes, "images" to encoded(CoWriterMediaKind.Image),
                "audio" to encoded(CoWriterMediaKind.Audio)))
            if (mode.usesBeat && bpm != null) put("bpm", bpm)
            if (mode.usesBeat && bars != null) put("bars", bars)
        }
        val data = transport(payload)
        val lines = (data["ergebnis"] as? List<*>)?.filterIsInstance<String>()
            ?: throw IllegalStateException("Invalid co-writer response")
        return CoWriterResult(
            mode = CoWriterMode.fromWire(data["modus"] as? String) ?: mode,
            lines = lines,
            tags = (data["tags"] as? List<*>)?.filterIsInstance<String>().orEmpty(),
            notes = (data["hinweise"] as? String).orEmpty().trim(),
            missingMaterial = (data["missingMaterial"] as? List<*>)?.filterIsInstance<String>().orEmpty(),
            usedProfile = data["usedProfile"] as? Boolean ?: false,
            profile = profile(data["profile"]),
            usedLibrary = (data["usedLibrary"] as? List<*>).orEmpty().mapNotNull { (it as? Map<*, *>)?.get("title") as? String },
            usage = parseAiUsageSnapshot(data["usage"]),
        )
    }

    suspend fun saveProfile(text: String): CoWriterStyleProfile? =
        profile(transport(mapOf("action" to "save_profile", "text" to text))["profile"])

    suspend fun loadLibrary(): CoWriterLibrarySnapshot {
        val data = transport(mapOf("action" to "library_list"))
        return CoWriterLibrarySnapshot((data["entries"] as? List<*>).orEmpty().mapNotNull { entry(it as? Map<*, *>) },
            (data["limit"] as? Number)?.toInt())
    }

    suspend fun saveLibraryEntry(id: String?, kind: CoWriterLibraryKind, title: String, text: String,
                                 tags: List<String>): CoWriterLibraryEntry {
        val payload = buildMap<String, Any> {
            put("type", kind.wire); put("title", title); put("text", text); put("tags", tags)
            id?.let { put("id", it) }
        }
        return entry(transport(mapOf("action" to "library_save", "entry" to payload))["entry"] as? Map<*, *>)
            ?: throw IllegalStateException("Invalid co-writer response")
    }

    suspend fun deleteLibraryEntry(id: String) {
        transport(mapOf("action" to "library_delete", "id" to id))
    }

    suspend fun clearLibrary() {
        transport(mapOf("action" to "library_clear"))
    }

    private fun entry(map: Map<*, *>?): CoWriterLibraryEntry? {
        val id = map?.get("id") as? String ?: return null
        val text = (map["text"] as? String)?.takeIf { it.isNotEmpty() } ?: return null
        return CoWriterLibraryEntry(id, CoWriterLibraryKind.fromWire(map["type"] as? String), map["title"] as? String ?: "",
            text, (map["tags"] as? List<*>)?.filterIsInstance<String>().orEmpty(), (map["updatedAt"] as? Number)?.toLong() ?: 0L)
    }

    suspend fun loadProfile(): CoWriterStyleProfile? = profile(transport(mapOf("action" to "profile"))["profile"])

    suspend fun clearProfile() {
        transport(mapOf("action" to "clear_profile"))
    }

    private fun profile(value: Any?): CoWriterStyleProfile? {
        val map = value as? Map<*, *> ?: return null
        val text = (map["text"] as? String)?.trim()?.takeIf { it.isNotEmpty() } ?: return null
        return CoWriterStyleProfile(text, map["updatedAt"] as? String)
    }

    companion object {
        // Transkription + Bildanalyse + Text brauchen länger als das 70-s-Standardlimit.
        private fun defaultTransport(): suspend (Map<String, Any>) -> Map<*, *> = { payload ->
            FirebaseFunctions.getInstance("us-central1").getHttpsCallable("songwritingCoWriter")
                .withTimeout(180, TimeUnit.SECONDS).call(payload).await().data as? Map<*, *>
                ?: throw IllegalStateException("Invalid co-writer response")
        }
    }
}
