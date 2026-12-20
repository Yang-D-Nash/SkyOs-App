package com.nash.skyos.data

import android.content.Context
import com.google.android.play.core.integrity.IntegrityManagerFactory
import com.google.android.play.core.integrity.StandardIntegrityManager.PrepareIntegrityTokenRequest
import com.google.android.play.core.integrity.StandardIntegrityManager.StandardIntegrityTokenRequest
import kotlinx.coroutines.tasks.await

internal class PlayStoreBuildEvidence(context: Context, private val projectNumber: Long) {
    private val manager = IntegrityManagerFactory.createStandard(context.applicationContext)

    suspend fun collect(requestHash: String): String {
        require(requestHash.matches(Regex("[A-Za-z0-9_-]{43}")) && projectNumber > 0)
        val provider = manager.prepareIntegrityToken(
            PrepareIntegrityTokenRequest.builder().setCloudProjectNumber(projectNumber).build(),
        ).await()
        return provider.request(
            StandardIntegrityTokenRequest.builder().setRequestHash(requestHash).build(),
        ).await().token()
    }
}
