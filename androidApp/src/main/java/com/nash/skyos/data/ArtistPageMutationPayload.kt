package com.nash.skyos.data

import com.google.firebase.Timestamp
import com.google.firebase.firestore.FieldValue

internal object ArtistPageMutationPayload {
    fun make(page: ArtistPageUi, destinationID: String, version: ArtistPageMutationVersion): Map<String, Any?> {
        val name = page.artistName.trim()
        val unchangedName = name == version.baselineName.trim()
        if (version.catalogIdentityMalformed) throw ArtistPageMutationFailure(ArtistPageMutationFailure.Reason.InvalidCatalogIdentity)
        val catalogNames = try { ArtistCatalogIdentity.preserving(version.baselineName, version.storedCatalogArtistNames, name) }
        catch (error: ArtistCatalogIdentityFailure) { throw ArtistPageMutationFailure(
            if (error == ArtistCatalogIdentityFailure.Full) ArtistPageMutationFailure.Reason.CatalogHistoryFull
            else ArtistPageMutationFailure.Reason.InvalidCatalogIdentity) }
        val created = if (version.createdAtSeconds != null && version.createdAtNanoseconds != null)
            Timestamp(version.createdAtSeconds, version.createdAtNanoseconds)
        else Timestamp(Math.floorDiv(page.createdAtEpochMillis, 1000L), (Math.floorMod(page.createdAtEpochMillis, 1000L) * 1_000_000).toInt())
        return mapOf(
            "slug" to (version.storedSlug ?: destinationID.removePrefix(page.brand.rawValue + "-")),
            "brand" to page.brand.rawValue, "artistName" to if (unchangedName) version.storedName ?: name else name,
            "tagline" to clean(page.tagline), "bio" to clean(page.bio),
            "profileImageURL" to clean(page.profileImageURL), "heroImageURL" to clean(page.heroImageURL),
            "heroVideoURL" to clean(page.heroVideoURL), "instagramURL" to clean(page.instagramURL),
            "spotifyURL" to clean(page.spotifyURL), "youtubeURL" to clean(page.youtubeURL),
            "studioPriceList" to page.studioPriceList.mapNotNull { item ->
                val title = clean(item.title) ?: return@mapNotNull null
                val detail = clean(item.detail) ?: return@mapNotNull null
                val price = clean(item.price) ?: return@mapNotNull null
                mapOf("title" to title, "detail" to detail, "price" to price)
            },
            "editorUids" to page.editorUids.mapNotNull(::clean).distinct().sorted(),
            "createdAt" to created, "updatedAt" to FieldValue.serverTimestamp(),
        ) + if (catalogNames != null) mapOf("catalogArtistNames" to catalogNames) else emptyMap()
    }
    /** Same field list as `validArtistPagePayload` in firestore.rules. iOS: `ArtistPageMutationPayload.allowedKeys`. */
    val allowedKeys: Set<String> = setOf(
        "slug", "brand", "artistName", "catalogArtistNames", "tagline", "bio", "profileImageURL",
        "heroImageURL", "heroVideoURL", "instagramURL", "spotifyURL", "youtubeURL", "studioPriceList",
        "editorUids", "createdAt", "updatedAt",
    )
    /** A merge write keeps unknown legacy fields and `hasOnly` rejects the save, so delete them. */
    fun removingLegacyFields(payload: Map<String, Any?>, existing: Map<String, Any?>?): Map<String, Any?> =
        payload + (existing?.keys.orEmpty() - allowedKeys).associateWith { FieldValue.delete() }
    fun mirrorID(page: ArtistPageUi): String? {
        if (page.brand != ArtistPageBrand.Nicma) return null
        return when (page.mutationVersion?.source?.id ?: page.slug) {
            "nicma-nicma-music" -> "nicma-nicma-studio"
            "nicma-nicma-studio" -> "nicma-nicma-music"
            else -> null
        }
    }
    fun mirror(page: ArtistPageUi): Map<String, Any?> = mapOf("instagramURL" to clean(page.instagramURL),
        "spotifyURL" to clean(page.spotifyURL), "youtubeURL" to clean(page.youtubeURL), "updatedAt" to FieldValue.serverTimestamp())
    private fun clean(value: String?): String? = value?.trim()?.takeIf(String::isNotEmpty)
}
