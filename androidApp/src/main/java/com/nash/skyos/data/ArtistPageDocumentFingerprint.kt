package com.nash.skyos.data

import com.google.firebase.Timestamp
import com.google.firebase.firestore.Blob
import com.google.firebase.firestore.DocumentReference
import com.google.firebase.firestore.DocumentSnapshot
import com.google.firebase.firestore.GeoPoint

internal object ArtistPageDocumentFingerprint {
    fun token(data: Map<String, Any?>?): String? = runCatching {
        data?.mapValues { normalize(it.value) }?.let(ArtistPageRawFingerprint::token)
    }.getOrNull()
    fun expected(document: DocumentSnapshot) = ArtistPageExpectedDocument(document.id, document.exists(), token(document.data))
    fun version(document: DocumentSnapshot, displayedName: String): ArtistPageMutationVersion {
        val data = document.data.orEmpty()
        val created = data["createdAt"] as? Timestamp
        val validIdentity = ArtistCatalogIdentity.validPreserved(data["catalogArtistNames"])
        return ArtistPageMutationVersion(expected(document), displayedName, storedName = data["artistName"] as? String,
            storedSlug = data["slug"] as? String, createdAtSeconds = created?.seconds, createdAtNanoseconds = created?.nanoseconds,
            storedCatalogArtistNames = if (validIdentity) (data["catalogArtistNames"] as List<*>).filterIsInstance<String>() else null,
            catalogIdentityMalformed = data.containsKey("catalogArtistNames") && !validIdentity)
    }
    fun matches(current: Map<String, Any?>?, desired: Map<String, Any?>): Boolean {
        if (current == null) return false
        val fields = desired.filterKeys { it != "updatedAt" }
        if (!current.keys.containsAll(fields.keys)) return false
        val desiredToken = token(fields) ?: return false
        return token(current.filterKeys { it in fields }) == desiredToken
    }
    private fun normalize(value: Any?): Any? = when (value) {
        is Timestamp -> ArtistPageRawTimestamp(value.seconds, value.nanoseconds)
        is GeoPoint -> ArtistPageRawGeoPoint(value.latitude, value.longitude)
        is DocumentReference -> ArtistPageRawReference(value.path)
        is Blob -> value.toBytes()
        is Map<*, *> -> value.entries.associate { require(it.key is String); (it.key as String) to normalize(it.value) }
        is List<*> -> value.map(::normalize)
        else -> value
    }
}
